# Secure Cloud Run on GCP: SOC 2 ready rebuild

![Architecture diagram](docs/images/architecture.gif)

[Mermaid version](docs/architecture.md)

## What this project is

A customer-facing fintech API on Google Cloud Run, reviewed and rebuilt in Terraform so the company could prove its cloud is secure to an enterprise partner.

The company had a partnership with a bank on the table. Before the bank would connect, it asked the question every growing fintech gets: can you prove your cloud is secure? Not promise. Prove, with evidence its security team could open and check, in the shape a SOC 2 review expects.

At the start, the honest answer was no. SSH and RDP were open to the internet. The deploy account had Editor on the whole project, with a downloaded key that never expired. The payment secret sat in plain text where anyone with view access could read it.

This repo is the answer now. Six misconfigurations were found, fixed and re-audited, and every control is mapped to SOC 2 Trust Services Criteria with proof an auditor can open.

What this shows:
- Turning a manually built, risky cloud setup into reviewed, repeatable infrastructure as code
- Removing long-lived credentials end to end: no service account keys, keyless CI/CD, secrets in Secret Manager
- SOC 2 readiness: 17 cloud controls mapped to the Trust Services Criteria, each with before and after proof
- Operating it: live-tested alerts, a timed restore, a runbook, and Git history with an undo step for every change

## What changed for the business

The company went from "we think we are secure" to a folder of proof. When the bank's security team asks how access is controlled, where secrets live, how long logs are kept or how fast data comes back, each answer points to a file, a screenshot or a live test. The security questionnaire stops being a blocker and becomes a document the team hands over with confidence, and the same evidence is the starting point for a SOC 2 audit.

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
| SOC 2 readiness | Every control mapped to SOC 2 Trust Services Criteria (Security and Availability) in docs/soc2-readiness.md |

## SOC 2 readiness

| SOC 2 criteria | Controls in this project |
|---|---|
| CC6.1 Logical access | Least-privilege IAM, no service account keys, keyless CI/CD, Secret Manager, org policies |
| CC6.2, CC6.3 Granting and removing access | Roles granted only in Terraform, risky accounts, keys and Editor grants removed |
| CC6.6 Boundary protection | Custom VPC, deny-by-default firewall, no public VM addresses |
| CC6.8 Unauthorized software | Immutable images tagged by commit, deploys only from main |
| CC7.1, CC7.2 Detection and monitoring | Audit script before and after, audit and flow logs, 180-day retention |
| CC7.3, CC7.4 Incident response | Three alerts tested live in Slack, response runbook |
| CC8.1 Change management | Terraform with saved plans, Git history with an undo step per change |
| A1.1 to A1.3 Availability and recovery | Uptime checks from 6 regions, versioned storage, restore tested at 39 seconds |

The full mapping with proof for each row is in [docs/soc2-readiness.md](docs/soc2-readiness.md).

This project covers the cloud side of SOC 2, the technical controls and their evidence. A SOC 2 report also needs written policies, people processes and an auditor watching over time. It makes the company ready for a SOC 2 audit. It is not a SOC 2 report or certification.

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

1. Ran the audit script on the insecure starting setup to capture the "before" state.
2. Wrote the foundation in Terraform: remote state, providers, enabled APIs.
3. Moved the project into a GCP Organization, added org policies, the custom VPC, flow logs, and deny-by-default firewall.
4. Added per-job service accounts, Workload Identity Federation, Artifact Registry, Secret Manager, a versioned data bucket, Data Access audit logs and the 180-day log bucket.
5. Deployed the API to Cloud Run with the secret from Secret Manager, then added the uptime check and Slack alerts.
6. Built the keyless GitHub Actions pipeline and deployed the real app.
7. Tested each alert live, fixed the findings and ran the audit script again for the "after" state.
8. Ran and timed a restore test.
9. Wrote the evidence pack, evidence index, SOC 2 mapping, diagram, and runbook.

Every step was committed to Git with a change log entry and undo steps. Problems hit along the way, and their fixes, are in the Troubleshooting section of docs/runbook.md.

## Where to look

- SOC 2 criteria mapped to controls and proof: [docs/soc2-readiness.md](docs/soc2-readiness.md)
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
- docs/ SOC 2 mapping, evidence pack, findings, runbook, restore test, change log, weekly update
- evidence/ before and after outputs, plans, screenshots

## Quick start

1. Run `gcloud auth login` and `gcloud auth application-default login`
2. Create the state bucket: `gcloud storage buckets create gs://PROJECT_ID-tfstate --location=REGION --uniform-bucket-level-access --public-access-prevention`, then turn on versioning with `gcloud storage buckets update gs://PROJECT_ID-tfstate --versioning`. Copy terraform/backend.hcl.example to terraform/backend.hcl and put the bucket name in it. backend.hcl stays out of Git
3. Run `cp terraform/terraform.tfvars.example terraform/terraform.tfvars` and fill it in
4. Run `cd terraform && terraform init -backend-config=backend.hcl && terraform apply`
5. Add the secret value outside Terraform: `gcloud secrets versions add psp-secret-key --data-file=-`
6. Set the four GitHub Actions variables from `terraform output`
7. Push to main to deploy

## Docs

- [docs/soc2-readiness.md](docs/soc2-readiness.md)
- [docs/evidence-pack.md](docs/evidence-pack.md)
- [docs/findings.md](docs/findings.md)
- [docs/architecture.md](docs/architecture.md)
- [docs/runbook.md](docs/runbook.md)
- [docs/restore-test.md](docs/restore-test.md)
- [docs/CHANGELOG.md](docs/CHANGELOG.md)
- [docs/week-01.md](docs/week-01.md)
