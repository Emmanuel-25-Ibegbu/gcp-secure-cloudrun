# Secure Cloud Run on GCP: audit-ready rebuild

![Architecture diagram](docs/images/architecture.gif)

[Mermaid version](docs/architecture.md)

## What this project is

A secure rebuild of a customer-facing fintech API on Google Cloud, built in Terraform to meet the controls a partner bank security review asks for. It starts from an insecure setup, finds and fixes six misconfigurations, and leaves an evidence trail for every control.

What this shows:
- Turning a manually built, risky cloud setup into reviewed, repeatable infrastructure as code
- Removing long-lived credentials end to end: no service account keys, keyless CI/CD, secrets in Secret Manager
- Audit readiness: 180-day security logs, Data Access audit logs, flow logs, and before and after proof for each finding
- Operating it: live-tested alerts, a timed restore, a runbook, and Git history with an undo step for every change

## Results at a glance

| Area | Result |
|---|---|
| Misconfiguration review | 6 findings (F1 to F6) found, fixed and re-audited with the same script |
| Service account keys | 0. The one key was deleted and new keys are blocked by org policy |
| CI/CD | Keyless GitHub Actions deploy through Workload Identity Federation. GitHub stores no GCP secret |
| Secrets | Stored in Secret Manager, readable only by the app's runtime account |
| Logging | Data Access audit logs on, VPC flow logs on, security logs kept 180 days |
| Alerts | Downtime, 5xx errors and latency alerts to Slack. All 3 fired and resolved in live tests |
| Restore test | Deleted file restored in 39 seconds (4 minutes 22 seconds end to end), fingerprints match |
| Controls | 17 controls (C01 to C17), each mapped to its proof in docs/evidence-pack.md |

## GCP services used

- Cloud Run for the API
- VPC with Direct VPC egress, subnet flow logs, and deny-by-default firewall rules
- IAM with one service account per job and no service account keys
- Workload Identity Federation for keyless GitHub Actions login
- Artifact Registry with immutable image tags
- Secret Manager for all secrets
- Cloud Storage with versioning and soft delete
- Cloud Logging and Cloud Audit Logs with a 180-day log bucket
- Cloud Monitoring with an uptime check and Slack alerts
- Organization policies as guardrails
- Terraform for all infrastructure and GitHub Actions for CI/CD

## How it was built

1. Built an insecure baseline and ran the audit script to capture the "before" state.
2. Wrote the foundation in Terraform: remote state, providers, enabled APIs.
3. Moved the project into a GCP Organization, added org policies, the custom VPC, flow logs, and deny-by-default firewall.
4. Added per-job service accounts, Workload Identity Federation, Artifact Registry, Secret Manager, a versioned data bucket, Data Access audit logs and the 180-day log bucket.
5. Deployed the API to Cloud Run with the secret from Secret Manager, then added the uptime check and Slack alerts.
6. Built the keyless GitHub Actions pipeline and deployed the real app.
7. Tested each alert live, fixed the findings and ran the audit script again for the "after" state.
8. Ran and timed a restore test.
9. Wrote the evidence pack, evidence index, diagram, and runbook.

Every step was committed to Git with a change log entry and undo steps. Problems hit along the way, and their fixes, are in the Troubleshooting section of docs/runbook.md.

## Where to look

- Findings and fixes with before and after proof: [docs/findings.md](docs/findings.md)
- Every control mapped to its proof: [docs/evidence-pack.md](docs/evidence-pack.md)
- What every screenshot and evidence file shows: [evidence/README.md](evidence/README.md)
- Restore steps and timing: [docs/restore-test.md](docs/restore-test.md)
- Raw audit output: evidence/before and evidence/after

## Layout

- app/ API code and Dockerfile
- terraform/ infrastructure
- .github/workflows/ CI/CD
- scripts/ Terraform helper, save-to-GitHub script, security audit script
- docs/ evidence pack, findings, runbook, restore test, change log, weekly update
- evidence/ before and after outputs, plans, screenshots

## Quick start

1. Run `gcloud auth login` and `gcloud auth application-default login`
2. Create the state bucket: `gcloud storage buckets create gs://PROJECT_ID-tfstate --location=REGION --uniform-bucket-level-access --public-access-prevention`, then turn on versioning with `gcloud storage buckets update gs://PROJECT_ID-tfstate --versioning`. Put the bucket name in terraform/providers.tf
3. Run `cp terraform/terraform.tfvars.example terraform/terraform.tfvars` and fill it in
4. Run `cd terraform && terraform init && terraform apply`
5. Add the secret value outside Terraform: `gcloud secrets versions add psp-secret-key --data-file=-`
6. Set the four GitHub Actions variables from `terraform output`
7. Push to main to deploy

## Docs

- [docs/evidence-pack.md](docs/evidence-pack.md)
- [docs/findings.md](docs/findings.md)
- [docs/architecture.md](docs/architecture.md)
- [docs/runbook.md](docs/runbook.md)
- [docs/restore-test.md](docs/restore-test.md)
- [docs/CHANGELOG.md](docs/CHANGELOG.md)
- [docs/week-01.md](docs/week-01.md)
