# Evidence pack: secure-api on GCP

Each control maps to the files and screenshots that prove it, and to the SOC 2 Trust Services Criteria it supports. The full SOC 2 mapping is in [soc2-readiness.md](soc2-readiness.md). Paths are relative to the repo root. Every screenshot is explained in [evidence/README.md](../evidence/README.md).

Project: PROJECT_ID, region us-central1. Evidence collected 2026-12-18 to 2026-12-26.

| ID | Control | SOC 2 | How it is implemented | Proof |
|---|---|---|---|---|
| C01 | Infrastructure as code | CC8.1 | All resources in terraform/, state in a private, versioned GCS bucket. Every plan saved before apply | terraform/, evidence/plans/, evidence/screenshots/state-bucket.png |
| C02 | Network isolation | CC6.6 | Custom VPC secure-vpc with app-subnet. Cloud Run uses Direct VPC egress for private ranges. Default network deleted | evidence/after/01-networks.txt, evidence/screenshots/after-vpc-networks.png, stepB-cloudrun-vpc-egress.png |
| C03 | Deny-by-default firewall | CC6.6 | deny-all-ingress and deny-all-egress with logging. Old open rules backed up then deleted | evidence/after/02-firewall-rules.txt, 03-open-ingress-rules.txt, evidence/before/rule-*.json, evidence/screenshots/after-firewall.png |
| C04 | No public IPs on internal resources | CC6.6 | No VMs or reserved IPs. Org policy blocks external IPs on VMs. Cloud Run is the only public entry | evidence/after/04-vm-public-ips.txt, 05-reserved-addresses.txt, evidence/screenshots/phase5-org-policy-no-vm-ip.png |
| C05 | Least-privilege IAM | CC6.1, CC6.3 | One service account per job. api-runtime: log and metric writer, secret and bucket read only. gh-deployer: Cloud Run Developer, push to the secure-api registry, and act as api-runtime only. No service account has Owner or Editor | terraform/iam.tf, evidence/after/07-broad-roles.txt, evidence/screenshots/after-iam.png, after-cloudrun-runtime-sa.png |
| C06 | No service account keys | CC6.1 | The one key was deleted. No account has a key. Org policy blocks new keys | evidence/after/09-user-managed-keys.txt, evidence/after/org-policies.txt, evidence/screenshots/after-service-accounts-no-keys.png, phase5-org-policy-no-keys.png |
| C07 | Keyless CI/CD | CC6.1, CC8.1 | GitHub OIDC to Workload Identity Federation, limited to one repo and the main branch. GitHub stores no GCP secret | terraform/wif.tf, .github/workflows/deploy.yml, evidence/screenshots/stepC-keyless-auth-step.png, stepC-github-no-secrets.png, stepC-wif-rejected-wrong-repo.png, stepA-wif-provider-condition.png |
| C08 | Secrets management | CC6.1, CC6.7 | PSP_SECRET_KEY lives in Secret Manager (psp-secret-key). Only api-runtime can read it. The value is never in Terraform, Git or logs | terraform/secrets.tf, evidence/after/10-cloudrun-env-sources.txt, evidence/screenshots/after-cloudrun-secret-manager.png, after-secret-permissions.png |
| C09 | Audit logging | CC7.2 | Admin Activity always on. Data Access (admin read, data read, data write) on for Secret Manager, Storage, IAM and STS | terraform/logging.tf, evidence/screenshots/stepA-audit-logs-data-access.png, restore-audit-log.png, evidence/after/restore-audit-log.txt |
| C10 | Network logging | CC7.2 | VPC flow logs on app-subnet (5 second interval, 50 percent sampling, all metadata). Firewall rule logging on | evidence/after/subnet-flow-logs.txt, terraform/network.tf, terraform/firewall.tf, evidence/screenshots/stepA-log-sink.png |
| C11 | Log retention 180 days | CC7.2 | security-logs-180d bucket, 180 days. Sink routes audit, flow and firewall logs into it | evidence/after/12-log-buckets.txt, 13-log-sinks.txt, evidence/screenshots/after-security-log-bucket-180d.png, stepA-log-sink.png |
| C12 | Monitoring and alerting | CC7.2, CC7.3, A1.1 | Uptime check on /health every 60 seconds from 6 regions. Alerts for downtime, 5xx errors and p95 latency go to Slack. All three tested live | terraform/monitoring.tf, evidence/screenshots/stepB-uptime-check.png, stepB-alert-policies.png, alert-*-slack-open-closed.png, alert-*-incident-chart.png |
| C13 | Misconfiguration review | CC3.2, CC4.1, CC7.1 | Six findings found, fixed and re-audited with the same script | docs/findings.md, evidence/before/, evidence/after/, evidence/screenshots/before-*.png and after-*.png |
| C14 | Backup and restore | A1.2, A1.3 | Versioned bucket with 7-day soft delete. Deleted file restored in 39 seconds, 4 minutes 22 seconds end to end, fingerprints match | docs/restore-test.md, evidence/after/restore-*.txt, evidence/screenshots/stepA-data-bucket-config.png, restore-audit-log.png |
| C15 | Change management | CC8.1 | Every change in Git with a change note and undo step | Git history, docs/CHANGELOG.md, scripts/checkpoints.txt |
| C16 | Image integrity | CC6.8 | Images tagged with the commit SHA. Immutable tags, so a released tag cannot be replaced | terraform/registry.tf, evidence/after/artifact-images.txt, evidence/screenshots/stepA-registry-immutable.png, stepC-pipeline-green-deployment.png |
| C17 | Org-level guardrails | CC6.1, CC7.1 | Project moved into the Organization. Org policies block service account keys, key upload and VM public IPs. Default service accounts get no automatic Editor | terraform/org-policy.tf, evidence/after/org-policies.txt, evidence/before/org-policies-org-level.txt, evidence/screenshots/phase5-org-policy-*.png |

## Notes for reviewers

- secure-api allows unauthenticated calls (allUsers has run.invoker). This is on purpose: it is a public customer API. The console shows a warning for this.
- IAM Recommender was run (evidence/after/iam-recommender.txt) and returned nothing. It needs about 90 days of usage history, so it should be re-run after 90 days of normal traffic.
- This pack supports SOC 2 readiness for the cloud controls. It is not a SOC 2 report or certification.
- Secret values shown in the evidence are placeholders, and real secret values were never captured. The project ID and account email are replaced with PROJECT_ID and OWNER_EMAIL.
