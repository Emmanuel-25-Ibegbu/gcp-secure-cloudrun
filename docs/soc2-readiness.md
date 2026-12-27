# SOC 2 readiness: cloud controls mapped to the Trust Services Criteria

## Why this exists

The company had an enterprise partnership with a bank on the table. Before the bank would connect, it asked the question every growing fintech gets: can you prove your cloud is secure? Not promise. Prove, with evidence its security team could open and check, in the shape a SOC 2 review expects.

At the start, the honest answer was no. This document is the answer now. Each SOC 2 criterion below points to the controls that meet it and to the files and screenshots that prove it.

## What SOC 2 is

SOC 2 is the security standard most enterprise customers and partners ask a fintech to show. An independent auditor checks a company's controls against the AICPA Trust Services Criteria. Security (the Common Criteria, CC) is always in scope. Availability (A) is added when uptime and recovery matter to customers, which they do for a payment API.

## Control mapping

Control IDs (C01 to C17) are defined in [evidence-pack.md](evidence-pack.md). Finding IDs (F1 to F6) are in [findings.md](findings.md).

| SOC 2 criteria | What the auditor looks for | Controls | Proof |
|---|---|---|---|
| CC6.1 Logical access | Access to systems and data is limited to what each person or system needs | C05 least-privilege IAM, C06 no service account keys, C07 keyless CI/CD, C08 Secret Manager, C17 org policies | terraform/iam.tf, terraform/wif.tf, terraform/secrets.tf, evidence/after/07-broad-roles.txt, 09-user-managed-keys.txt, org-policies.txt |
| CC6.2, CC6.3 Granting and removing access | Access is granted on purpose and removed when no longer needed | C05, C15. All roles are granted in Terraform and reviewed in a saved plan. ci-deployer, its key and two Editor grants were removed (F2, F3, F5) | terraform/iam.tf, evidence/plans/, evidence/before/07-broad-roles.txt against evidence/after/07-broad-roles.txt |
| CC6.6 Boundary protection | The system is protected from threats outside it | C02 network isolation, C03 deny-by-default firewall, C04 no public VM addresses. Open SSH, RDP and ICMP rules removed (F1) | evidence/after/01-networks.txt, 02-firewall-rules.txt, 03-open-ingress-rules.txt, evidence/screenshots/after-firewall.png |
| CC6.7 Protecting data in transit | Data moving in and out is protected | Cloud Run serves HTTPS only. Secrets are fetched by the runtime account from Secret Manager, never passed as plain text (F4) | evidence/after/10-cloudrun-env-sources.txt, evidence/screenshots/after-cloudrun-secret-manager.png |
| CC6.8 Unauthorized software | Only approved software reaches production | C16 images tagged with the commit SHA, immutable tags, deploys only from the main branch of one repo | terraform/registry.tf, evidence/after/artifact-images.txt, evidence/screenshots/stepA-registry-immutable.png |
| CC7.1 Detecting weak settings | The team finds misconfigurations and drift | C13 audit script run before and after, C17 org policies, terraform plan showing no drift | scripts/security-audit.sh, evidence/before/, evidence/after/, evidence/plans/ |
| CC7.2 Monitoring for unusual activity | Systems are watched and security events are logged and kept | C09 audit logs, C10 flow and firewall logs, C11 180-day retention, C12 alerts (F6) | terraform/logging.tf, terraform/monitoring.tf, evidence/after/12-log-buckets.txt, 13-log-sinks.txt, subnet-flow-logs.txt |
| CC7.3, CC7.4 Responding to incidents | Alerts are evaluated, acted on and closed | C12. All three alerts fired in live tests, reached Slack and closed by themselves. Response steps are in the runbook | evidence/screenshots/alert-*-slack-open-closed.png, alert-*-incident-chart.png, docs/runbook.md |
| CC8.1 Change management | Changes are planned, reviewed, tested and recorded | C01 Terraform with saved plans, C07 pipeline, C15 Git history and change log with an undo step for every change | terraform/, evidence/plans/, docs/CHANGELOG.md, scripts/checkpoints.txt |
| CC3.2, CC4.1 Risk and control checks | Risks are identified, rated and the controls are checked | C13. Six findings rated by risk, fixed and re-checked with the same script | docs/findings.md |
| A1.2 Recovery infrastructure | Backups exist for data that matters | C14 versioned bucket with 7-day soft delete, versioned Terraform state bucket | evidence/screenshots/stepA-data-bucket-config.png, state-bucket.png |
| A1.3 Recovery testing | Recovery is tested, not assumed | C14 restore test. Deleted file restored and verified in 39 seconds, 4 minutes 22 seconds end to end, fingerprints match | docs/restore-test.md, evidence/after/restore-*.txt |
| A1.1 Capacity and availability | Availability is watched so problems are found before customers report them | C12 uptime check from 6 regions every 60 seconds, latency and 5xx alerts | evidence/screenshots/stepB-uptime-check.png, stepB-alert-policies.png |

## What this means for the business

The company went from "we think we are secure" to a folder of proof. When the bank's security team asks how access is controlled, where secrets live, how long logs are kept or how fast data comes back, each answer points to a file, a screenshot or a live test. The security questionnaire stops being a blocker and becomes a document the team hands over with confidence. The same evidence is the starting point for a SOC 2 audit.

## Scope

SOC 2 covers people and process as well as technology: written policies, staff onboarding and offboarding, security training, vendor reviews, and, for a Type II report, an auditor watching controls work over several months. This project covers the cloud side: the technical controls and their evidence, which is usually the hardest part to prove.

It makes the company ready for a SOC 2 audit. It is not a SOC 2 report or certification. Only a licensed CPA firm can issue one.

## Next steps toward a SOC 2 report

| Step | Why | Effort |
|---|---|---|
| Write the core policies (access control, change management, incident response, backup) | Auditors test controls against written policy. The runbook and change log are a strong base | Medium |
| Turn on Artifact Registry vulnerability scanning | Supports CC7.1 with ongoing scans of every image | Low |
| Schedule quarterly access reviews | Supports CC6.2 and CC6.3 with a recorded review of who holds which role | Low |
| Keep evidence collecting over time | A Type II report needs proof that controls kept working, not a single snapshot. Re-run the audit script monthly and keep the output | Low |
| Choose a SOC 2 auditor and agree the scope | Security plus Availability fits a payment API | Medium |
