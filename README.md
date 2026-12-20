# Reusable Azure AKS Terraform

A single Terraform root configuration supports `dev`, `qa`, `stage` and `prod` in one Azure subscription. Each environment has a separate resource group, `.tfvars` file and remote state key.

## GitHub Actions deployment flow

### Pull requests

- Open a PR from a feature branch to `main`.
- GitHub Actions runs `terraform fmt -check`, TFLint, Trivy configuration scanning, `terraform validate` and a Dev `terraform plan`.
- Configure branch protection for `main` to require **2 approving reviews** and the `PR checks and Dev plan` status check before merge.
- GitHub does not natively enforce that reviewer #2 must approve only after checks complete. It enforces the two approvals and passing checks before merge; either reviewer may approve before or after the checks finish.

### After merge to main

- A push to `main` automatically runs formatting, TFLint, Trivy, validation and a Terraform plan for **Dev**.
- The apply job then waits for approval from the protected GitHub Environment named `dev`.
- After approval, it applies the exact saved plan artifact from that workflow run.
- To deploy QA, Stage or Prod, use **Actions → Terraform AKS → Run workflow** on the `main` branch and select the environment. The matching environment approval is required before apply.

Do not approve an apply if the plan is stale or the workflow commit is not the one you intended to deploy. If a new commit is pushed, run a new plan.

## GitHub repository and environment configuration

Create these GitHub Environments:

- `dev-plan`, `qa-plan`, `stage-plan`, `prod-plan`: no required reviewers; used by plan jobs.
- `dev`, `qa`, `stage`, `prod`: configure required reviewers; used as the apply approval gates.

Add the following **Environment variables** to each environment. The `*-plan` environments use the plan identity; the deployment environments use the apply identity:

- `AZURE_PLAN_CLIENT_ID` — client/application ID of the plan service principal.
- `AZURE_APPLY_CLIENT_ID` — client/application ID of the apply service principal.
- `AZURE_TENANT_ID` — Entra tenant ID.
- `AZURE_SUBSCRIPTION_ID` — the one subscription ID shared by all four environments.

For stronger separation, set `AZURE_PLAN_CLIENT_ID` to a read-only plan identity and `AZURE_APPLY_CLIENT_ID` to a deployment identity. Grant the plan identity Reader on the relevant resource groups plus `Storage Blob Data Contributor` on the Terraform state container (state locking requires blob data access). Grant the apply identity the resource permissions needed to deploy the infrastructure and `Storage Blob Data Contributor` on the state container. Review whether any additional role-assignment permissions are required by resources you add later; avoid Owner unless justified.

## Azure OIDC federated credentials

Create federated identity credentials for the GitHub repository. Use the exact owner/repository and GitHub Environment subjects below. Attach the `*-plan` subjects to the plan identity and the environment subjects to the apply identity:

- `repo:OWNER/REPO:environment:dev-plan`
- `repo:OWNER/REPO:environment:qa-plan`
- `repo:OWNER/REPO:environment:stage-plan`
- `repo:OWNER/REPO:environment:prod-plan`
- `repo:OWNER/REPO:environment:dev`
- `repo:OWNER/REPO:environment:qa`
- `repo:OWNER/REPO:environment:stage`
- `repo:OWNER/REPO:environment:prod`

Replace `OWNER/REPO` with the exact GitHub repository path. No client secret is required. Protect the `main` branch and restrict who can change workflow files and environment protection rules.

## Branch protection for `main`

In GitHub repository Settings → Rules → Rulesets (or Branches → branch protection rules), configure:

- Require a pull request before merging.
- Require **2** approving reviews.
- Dismiss stale approvals when new commits are pushed.
- Require approval of the most recent reviewable push, if appropriate for your team.
- Require status checks to pass before merging; select `PR checks and Dev plan` after it has completed once.
- Block force pushes and branch deletion.
- Do not allow routine admin bypasses if your governance policy requires the same controls for administrators.

GitHub's native branch protection does not guarantee a temporal sequence of first approval → checks → second approval. It guarantees that the required approvals and checks exist before merge. A custom GitHub App or external approval system is needed to enforce the exact temporal sequence.

## Terraform state backend

Update all `backend/*.hcl` values with the real shared state resource group, storage account and container. The current `sttfstateexample` value is a placeholder. Keep a unique key per environment:

- `aks/dev.terraform.tfstate`
- `aks/qa.terraform.tfstate`
- `aks/stage.terraform.tfstate`
- `aks/prod.terraform.tfstate`

Create the storage account and container before the first Terraform run. Enable storage security controls, soft delete/versioning and appropriate access restrictions. The backend uses Entra ID authentication (`use_azuread_auth = true`).

## Environment configuration

`environments/dev.tfvars` and `environments/qa.tfvars` came from the supplied repository. Stage and Prod files are starter templates based on QA with distinct example CIDR ranges. **Do not deploy Stage or Prod until the example CIDRs, region, VM sizes, zone availability, Kubernetes version and node counts have been reviewed and replaced/confirmed for your Azure network and quota.** All environments obtain the subscription ID from the GitHub Environment variable `AZURE_SUBSCRIPTION_ID` through the Azure OIDC login environment; no subscription ID is hardcoded in `.tfvars`.

Ensure VNet, service and pod CIDRs do not overlap with on-premises, peered VNets or other connected networks. Confirm AKS Kubernetes version, VM SKU and availability zones are supported in the chosen region. The current AKS configuration uses zones `1`, `2`, `3` for both pools; validate that these are available for the selected region and VM SKU.

## What the workflow does

- PR: static checks + Dev plan using the plan identity.
- Push to `main`: static checks + plan for Dev, then a protected Environment approval, then apply of the saved plan.
- Manual dispatch from `main`: same checks/plan/approval/apply flow for the selected environment.
- The plan and apply jobs use different OIDC identities. No long-lived Azure client secret is stored in GitHub.

## Important production hardening

- The current AKS API server configuration leaves `authorized_ip_ranges` empty in the supplied Dev/QA files. Confirm the behavior and set an approved allowlist or use a private AKS API endpoint for production.
- Review AKS subnet permissions for the cluster managed identity. Custom VNet deployments generally require the AKS identity to have Network Contributor on the node subnet; add a narrowly scoped role assignment if needed and account for its bootstrap ordering.
- Review node pool sizing, zones, autoscaling limits, quotas, maintenance windows, Kubernetes upgrades, backup/restore and disaster recovery.
- Keep state and plan artifacts protected. Terraform plans and state can contain sensitive values; never publish them as public artifacts.
- `prevent_destroy` is a useful guardrail but does not replace plan review and state backups.

## Local commands

```bash
terraform init -backend-config=backend/dev.hcl
terraform fmt -recursive
terraform validate
terraform plan -var-file=environments/dev.tfvars
```

Do not run `apply` until the plan has been reviewed and approved.
