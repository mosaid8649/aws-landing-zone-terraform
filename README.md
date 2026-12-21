# aws-landing-zone-terraform
# aws-landing-zone-terraform

A multi-account AWS foundation built with Terraform and deployed through GitHub Actions.
Dev and prod live in separate AWS accounts inside one AWS Organization. Every change is
reviewed as a pull request, applied to dev automatically, and applied to prod only after
someone approves it.

<img width="1575" height="470" alt="Screenshot 2026-12-21 at 13 39 32" src="https://github.com/user-attachments/assets/dc41ea33-158e-41e4-923d-ed9982d372ed" />



## How it works

```
open a PR ──► terraform plan + Trivy security scan (PR is blocked on HIGH/CRITICAL findings)
merge to main ──► apply to DEV (automatic)
                     └──► manual approval ("prod" environment) ──► apply to PROD
```



## Reusable networking module

The network is defined once in `terraform/modules/vpc` and called by each environment
with its own values, so any workload can be dropped onto the same foundation.

```hcl
module "vpc" {
  source = "../modules/vpc"
  name   = "prod-vpc"
  cidr   = "10.1.0.0/16"
  cidr1  = "10.1.0.0/24"
  cidr2  = "10.1.2.0/24"
}
```

The module creates a VPC, two subnets in separate availability zones, an internet
gateway and a route table. Dev and prod use non-overlapping address ranges so they can
be connected later.

**Adding an environment:** create a folder under `terraform/`, call the module with new
values, give it its own state bucket and its own deploy role. Nothing in the existing
environments changes.

## Security

- **No stored credentials.** GitHub Actions signs in to AWS with OIDC and receives
  short-lived credentials. There are no access keys, passwords or secrets in the repo
  or in GitHub.
- **Locked-down trust.** Each role trusts only this repository (pinned by ID) and a
  specific trigger: pull requests for plan, `main` for dev apply, and the approved
  `prod` environment for prod apply.
- **Separate roles by job.** Plan runs read-only. Apply roles are only reachable from
  `main`.
- **Approval gate.** Prod deploys wait for a named reviewer, and the environment only
  accepts runs from `main`.
- **Security scanning.** Trivy scans the Terraform on every pull request. HIGH and
  CRITICAL findings fail the PR; lower findings are reported. Accepted exceptions are
  documented in `.trivyignore`.
- **Safe state handling.** State is stored remotely in a versioned S3 bucket per
  account, with locking. Local state files are git-ignored.
- **Pinned dependencies.** The AWS credentials action is pinned to a commit SHA.

## Repo layout

```
terraform/            dev environment
terraform/modules/    reusable modules (vpc)
terraform/prod/       prod environment
.github/workflows/    plan.yml (PRs) and apply.yml (main, with prod approval)
```

## Known limitations and next steps

- Add a prod plan on pull requests, with its own read-only role, so reviewers see the
  prod diff before approving.
- Replace the service-wide managed policies (S3, VPC) with resource-scoped ones.
- Skip the pipeline for docs-only changes with a path filter.
- Add a destroy workflow and a monitoring layer.
