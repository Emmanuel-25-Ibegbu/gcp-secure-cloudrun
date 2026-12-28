# Change log

Every change: what was done, why, and how to undo it.

## 2026-11-13 18:25 | chore: repo layout, gitignore, changelog, helper scripts
- Files changed:
  - .gitattributes
  - .github/
  - .gitignore
  - .vscode/
  - docs/
  - scripts/
- Why: Track every change in Git with a change note from day one
- Undo: Delete the added files. No cloud change.

## 2026-11-14 12:31 | audit: baseline security review and before evidence
- Files changed:
  - docs/findings.md
- Why: Record the insecure starting state as proof for the bank review
- Undo: Phase 13 removes legacy-deployer, its key, legacy-api, and the default network. Delete evidence/before to remove the files.

## 2026-11-14 13:51 | feat(terraform): state backend, providers, enabled APIs
- Files changed:
  - terraform/
- Why: Infrastructure is code, reviewed and repeatable
- Undo: Run terraform destroy. Delete the state bucket with gcloud storage rm -r gs://PROJECT_ID-tfstate. APIs stay on by design.

## 2026-11-14 15:28 | feat(terraform): network, firewall, and org policies behind a switch (not applied yet)
- Files changed:
  - terraform/terraform.tfvars.example
  - terraform/variables.tf
  - --location=us-central1
  - --public-access-prevention
  - --uniform-bucket-level-access
  - terraform/firewall.tf
  - terraform/network.tf
  - terraform/org-policy.tf
- Why: Network isolation and guardrail code ready to apply once billing is set up
- Undo: git revert this commit. No cloud change.

## 2026-11-14 16:11 | feat(iam): service accounts, keyless GitHub login, outputs (not applied yet)
- Files changed:
  - terraform/iam.tf
  - terraform/outputs.tf
  - terraform/wif.tf
- Why: Least-privilege identities and keyless CI/CD code ready to apply once billing is set up
- Undo: git revert this commit. No cloud change.

## 2026-11-14 16:31 | feat: Artifact Registry, Secret Manager secret, versioned data bucket, not applied yet
- Files changed:
  - terraform/registry.tf
  - terraform/secrets.tf
  - terraform/storage.tf
- Why: Trusted image store, no plain-text secrets, recoverable data
- Undo: git revert this commit. No cloud change yet.

## 2026-11-15 15:39 | feat(app): Flask API with health, status, and gated fault routes
- Files changed:
  - app/
- Why: A small API to deploy and test the pipeline and alerts
- Undo: Revert this commit with git revert. No cloud change.

## 2026-11-15 16:05 | feat(cloudrun): secure-api service with Secret Manager env and VPC egress, not applied yet
- Files changed:
  - terraform/cloudrun.tf
- Why: Managed runtime with a dedicated identity and no plain-text secrets
- Undo: it revert this commit. No cloud change yet.

## 2026-11-15 16:09 | docs: remove doubled labels in change log
- Files changed:
  - docs/CHANGELOG.md
- Why: Change log entries had repeated labels
- Undo: git revert this commit

## 2026-11-15 16:40 | ci: add deploy pipeline (disabled until GCP is ready) and Terraform checks
- Files changed:
  - .github/workflows/deploy.yml.disabled
  - .github/workflows/terraform-checks.yml
- Why: Pipeline code ready before cloud access
- Undo: git revert this commit. No cloud change.

## 2026-11-15 18:54 | feat(logging): data access audit logs, 180-day security log bucket and sink, not applied yet
- Files changed:
  - terraform/logging.tf
- Why: Audit trail kept 180 days for the bank review
- Undo: git revert this commit. No cloud change yet.

## 2026-11-15 19:06 | feat(monitoring): uptime check and Slack alerts for downtime, errors, latency, not applied yet
- Files changed:
  - terraform/monitoring.tf
- Why: The team learns about problems before customers do
- Undo: git revert this commit. No cloud change yet.

## 2026-11-16 14:01 | docs: restore test template, test not run yet
- Files changed:
  - docs/restore-test.md
- Why: Ready to record steps, timing, and proof when the test runs
- Undo: git revert this commit. No cloud change.

## 2026-11-16 15:16 | docs: evidence pack, architecture, runbook, README, weekly update template
- Files changed:
  - README.md
  - docs/architecture.md
  - docs/evidence-pack.md
  - docs/runbook.md
  - docs/week-01.md
- Why: Hand over everything the team and auditors need
- Undo: Revert this commit with git revert. No cloud change.

## 2026-11-16 15:20 | docs: evidence pack, architecture, runbook, README, weekly update template
- Files changed:
  - docs/evidence-pack.md
- Why: Hand over everything the team and auditors need
- Undo: Revert this commit with git revert. No cloud change.

## 2026-11-17 14:33 | docs: align Mermaid diagram with draw.io diagram
- Files changed:
  - docs/architecture.md
- Why: Both diagrams must show the same flows for the review
- Undo: git revert this commit. No cloud change.

## 2026-11-18 11:24 | docs: add draw.io architecture diagram and update Mermaid flowchart
- Files changed:
  - docs/images/
- Why: Show the full request, deploy, data and logging flows in one diagram that matches the Terraform design.
- Undo: git revert this commit. Docs only, no cloud change.

## 2026-11-18 12:00 | docs: show architecture diagram at the top of the README
- Files changed:
  - README.md
- Why: Auditors see the full architecture the moment they open the repo.
- Undo: git revert this commit. Docs only, no cloud change.

## 2026-11-18 13:09 | ci: terraform-docs bot regenerates the table in terraform/README.md
- Files changed:
  - docs/CHANGELOG.md
- Why: Keeps the Terraform inputs and outputs table in sync with the code.
- Undo: Delete the terraform-docs step in the workflow file, or set git-push to false.

## 2026-12-18 23:24 | audit: baseline security review and before evidence
- Files changed:
  - docs/findings.md
  - docs/runbook.md
  - scripts/checkpoints.txt
  - scripts/security-audit.sh
  - evidence/
- Why: Record the insecure starting state as proof for the review
- Undo: Phase 13 removes ci-deployer, its key, core-api, the Editor grant on the default compute account, and the default network. Delete evidence/before and the before screenshots to remove the files.

## 2026-12-19 17:37 | feat(terraform): state backend, providers, enabled APIs
- Files changed:
  - scripts/checkpoints.txt
  - terraform/cloudrun.tf
  - terraform/firewall.tf
  - terraform/iam.tf
  - terraform/logging.tf
  - terraform/monitoring.tf
  - terraform/network.tf
  - terraform/org-policy.tf
  - terraform/outputs.tf
  - terraform/registry.tf
  - terraform/secrets.tf
  - terraform/storage.tf
  - terraform/wif.tf
  - evidence/plans/
  - evidence/screenshots/state-bucket.png
  - terraform/staged/
- Why: Infrastructure is code, reviewed and repeatable
- Undo: Run terraform destroy. Delete the state bucket with gcloud storage rm -r gs://PROJECT_ID-tfstate. APIs stay on by design.

## 2026-12-20 01:44 | feat(network): org guardrails, custom VPC, subnet with flow logs, deny-by-default firewall
- Files changed:
  - docs/runbook.md
  - scripts/checkpoints.txt
  - terraform/apis.tf
  - terraform/staged/firewall.tf
  - terraform/staged/network.tf
  - terraform/staged/org-policy.tf
  - evidence/after/
  - evidence/before/org-policies-org-level.txt
  - evidence/plans/05-network-verify-outputs.txt
  - evidence/plans/05-network-verify.txt
  - evidence/plans/05-network.txt
  - evidence/screenshots/phase5-firewall-deny.png
  - evidence/screenshots/phase5-org-policy-no-keys.png
  - evidence/screenshots/phase5-org-policy-no-vm-ip.png
  - evidence/screenshots/phase5-subnet-flow-logs.png
  - terraform/firewall.tf
  - terraform/network.tf
  - terraform/org-policy.tf
- Why: Org policies block new SA keys and VM public IPs, network isolation and traffic evidence for the review
- Undo: Remove org-policy.tf, network.tf and firewall.tf, then run ./scripts/tf.sh 05-network-undo. The project move into the org is not undone by Terraform. Moving it back out needs the console and a billing re-check.

## 2026-12-21 16:55 | feat: per-job service accounts, keyless GitHub login (WIF), registry, PSP secret, data bucket, 180-day security logging
- Files changed:
  - app/main.py
  - docs/runbook.md
  - scripts/checkpoints.txt
  - terraform/staged/cloudrun.tf
  - terraform/staged/iam.tf
  - terraform/staged/logging.tf
  - terraform/staged/outputs.tf
  - terraform/staged/registry.tf
  - terraform/staged/secrets.tf
  - terraform/staged/storage.tf
  - terraform/staged/wif.tf
  - evidence/plans/06-stepA-retry-outputs.txt
  - evidence/plans/06-stepA-retry.txt
  - evidence/plans/06-stepA.txt
  - evidence/screenshots/after-security-log-bucket-180d.png
  - evidence/screenshots/stepA-audit-logs-data-access.png
  - evidence/screenshots/stepA-data-bucket-config.png
  - evidence/screenshots/stepA-gh-deployer-no-keys.png
  - evidence/screenshots/stepA-log-sink.png
  - evidence/screenshots/stepA-registry-immutable.png
  - evidence/screenshots/stepA-secret-permissions.png
  - evidence/screenshots/stepA-service-accounts.png
  - evidence/screenshots/stepA-wif-provider-condition.png
  - terraform/iam.tf
  - terraform/logging.tf
  - terraform/outputs.tf
  - terraform/registry.tf
  - terraform/secrets.tf
  - terraform/storage.tf
  - terraform/wif.tf
- Why: Least privilege, no SA keys, keyless CI/CD, no plain-text secrets, recoverable data, and a 180-day audit trail for the review
- Undo: Move iam.tf, wif.tf, registry.tf, secrets.tf, storage.tf, logging.tf and outputs.tf back to terraform/staged, then run ./scripts/tf.sh 06-stepA-undo. A deleted WIF pool ID stays reserved 30 days. A deleted log bucket can be restored for 7 days.

## 2026-12-21 23:27 | feat: secure-api on Cloud Run with Secret Manager env, dedicated runtime SA and VPC egress, plus uptime check and Slack alerts
- Files changed:
  - scripts/checkpoints.txt
  - terraform/staged/cloudrun.tf
  - terraform/staged/monitoring.tf
  - evidence/after/00-run-info.txt
  - evidence/after/01-networks.txt
  - evidence/after/02-firewall-rules.txt
  - evidence/after/03-open-ingress-rules.txt
  - evidence/after/04-vm-public-ips.txt
  - evidence/after/05-reserved-addresses.txt
  - evidence/after/06-iam-policy.json
  - evidence/after/07-broad-roles.txt
  - evidence/after/08-service-accounts.txt
  - evidence/after/09-user-managed-keys.txt
  - evidence/after/10-cloudrun-env-sources.txt
  - evidence/after/11-buckets.txt
  - evidence/after/12-log-buckets.txt
  - evidence/after/13-log-sinks.txt
  - evidence/plans/07-stepB-outputs.txt
  - evidence/plans/07-stepB.txt
  - evidence/screenshots/after-cloudrun-runtime-sa.png
  - evidence/screenshots/after-cloudrun-secret-manager.png
  - evidence/screenshots/stepB-alert-policies.png
  - evidence/screenshots/stepB-alert-slack-channel.png
  - evidence/screenshots/stepB-cloudrun-vpc-egress.png
  - evidence/screenshots/stepB-slack-test-alert.png
  - evidence/screenshots/stepB-uptime-check.png
  - terraform/cloudrun.tf
  - terraform/monitoring.tf
- Why: Managed runtime with no plain-text secrets and the team learns about problems before customers do
- Undo: Move cloudrun.tf and monitoring.tf back to terraform/staged, then run ./scripts/tf.sh 07-stepB-undo. Remove the Slack channel in Monitoring notification channels. Disable the secret version with gcloud secrets versions disable 1 --secret psp-secret-key.

## 2026-12-21 23:59 | ci: keyless GitHub Actions pipeline builds, pushes and deploys the Flask API to Cloud Run
- Files changed:
  - --location=us-central1
  - --public-access-prevention
  - --uniform-bucket-level-access
  - .github/workflows/deploy.yml.disabled
  - scripts/checkpoints.txt
  - .github/workflows/deploy.yml
  - "evidence/screenshots/Screenshot 2026-12-21 234456.png"
- Why: Repeatable deployments with no stored keys, every release tied to a commit SHA
- Undo: Rename .github/workflows/deploy.yml back to deploy.yml.disabled. Roll back a bad release with gcloud run services update-traffic secure-api --to-revisions REVISION=100.

## 2026-12-25 19:51 | docs: keyless pipeline proof (green Actions run, no GCP keys in GitHub, image list) and WIF repo name fix
- Files changed:
  - "evidence/screenshots/Screenshot 2026-12-21 234456.png"
  - scripts/checkpoints.txt
  - evidence/after/artifact-images.txt
  - evidence/plans/08-stepC-wif-fix-outputs.txt
  - evidence/plans/08-stepC-wif-fix.txt
  - evidence/screenshots/stepC-cloudrun-own-image.png
  - evidence/screenshots/stepC-github-no-secrets.png
  - evidence/screenshots/stepC-github-variables.png
  - evidence/screenshots/stepC-keyless-auth-step.png
  - evidence/screenshots/stepC-pipeline-green-deployment.png
  - evidence/screenshots/stepC-wif-rejected-wrong-repo.png
- Why: Show the auditor that CI/CD deploys with no stored keys and that the WIF rule rejects a wrong repo
- Undo: Delete the evidence files. To undo the WIF fix, set github_repo back in terraform.tfvars and run ./scripts/tf.sh. No other cloud change.

## 2026-12-25 20:01 | docs: evidence index explaining every screenshot and evidence folder
- Files changed:
  - scripts/checkpoints.txt
  - evidence/README.md
- Why: An auditor can see what each file proves and which control or finding it supports
- Undo: Delete evidence/README.md. No cloud change.

## 2026-12-25 20:13 | docs: evidence index explaining every screenshot and evidence folder
- Files changed:
  - evidence/README.md
- Why: An auditor can see what each file proves and which control or finding it supports
- Undo: Delete evidence/README.md. No cloud change.

## 2026-12-26 10:13 | test: uptime, 5xx and latency alerts fired in Slack and resolved, with incident charts
- Files changed:
  - evidence/README.md
  - scripts/checkpoints.txt
  - evidence/screenshots/alert-5xx-incident-chart.png
  - evidence/screenshots/alert-5xx-slack-open-closed.png
  - evidence/screenshots/alert-downtime-incident-chart.png
  - evidence/screenshots/alert-downtime-slack-open-closed.png
  - evidence/screenshots/alert-latency-incident-chart.png
  - evidence/screenshots/alert-latency-slack-open-closed.png
- Why: Prove each alert reaches the team and clears by itself
- Undo: Delete the alert screenshots. The fault test flag was already removed from Cloud Run and ingress is back to all.

## 2026-12-26 11:01 | fix(security): remediate findings F1 to F6 with after evidence
- Files changed:
  - docs/findings.md
  - evidence/README.md
  - evidence/after/00-run-info.txt
  - evidence/after/01-networks.txt
  - evidence/after/02-firewall-rules.txt
  - evidence/after/03-open-ingress-rules.txt
  - evidence/after/06-iam-policy.json
  - evidence/after/07-broad-roles.txt
  - evidence/after/08-service-accounts.txt
  - evidence/after/09-user-managed-keys.txt
  - evidence/after/10-cloudrun-env-sources.txt
  - evidence/after/iam-recommender.txt
  - evidence/before/rule-default-allow-icmp.json
  - evidence/before/rule-default-allow-internal.json
  - evidence/before/rule-default-allow-rdp.json
  - evidence/before/rule-default-allow-ssh.json
  - evidence/screenshots/after-cloudrun-services.png
  - evidence/screenshots/after-firewall.png
  - evidence/screenshots/after-iam.png
  - evidence/screenshots/after-secret-permissions.png
  - evidence/screenshots/after-service-accounts-no-keys.png
  - evidence/screenshots/after-vpc-networks.png
- Why: Close the misconfigurations found in the baseline review
- Undo: Recreate firewall rules from evidence/before/rule-*.json. Restore service accounts within 30 days with gcloud iam service-accounts undelete. Deleted keys stay deleted by design.

## 2026-12-26 13:56 | test: restore test with timing, hashes, and audit log proof
- Files changed:
  - docs/restore-test.md
  - evidence/README.md
  - evidence/after/restore-audit-log.txt
  - evidence/after/restore-hash-original.txt
  - evidence/after/restore-hash-restored.txt
  - evidence/after/restore-timing.txt
  - evidence/screenshots/restore-audit-log.png
- Why: Prove deleted data can be recovered and how fast
- Undo: Delete the test file from the bucket. No other change.

## 2026-12-26 14:14 | docs: final evidence pack, README results and expertise summary, recommendations, weekly update, action versions on Node 24
- Files changed:
  - .github/workflows/deploy.yml
  - .github/workflows/terraform-checks.yml
  - .github/workflows/terraform-docs.yml
  - README.md
  - docs/evidence-pack.md
  - docs/findings.md
  - docs/week-01.md
  - evidence/README.md
  - scripts/checkpoints.txt
- Why: Hand over everything a reviewer needs, and keep the pipeline on supported action versions
- Undo: Revert this commit with git revert. No cloud change.

## 2026-12-28 00:18 | docs: SOC 2 readiness mapping, enterprise partner story in README, SOC 2 criteria on every control and finding
- Files changed:
  - README.md
  - docs/evidence-pack.md
  - docs/findings.md
  - evidence/README.md
  - scripts/checkpoints.txt
  - docs/soc2-readiness.md
- Why: Show the partner's security team and a future SOC 2 auditor which criteria each control meets, with proof
- Undo: Revert this commit with git revert. No cloud change.

## 2026-12-28 00:34 | docs: SOC 2 readiness mapping, enterprise partner story in README, SOC 2 criteria on every control and finding, safer secret rotation command
- Files changed:
  - docs/runbook.md
  - scripts/checkpoints.txt
- Why: Show the partner's security team and a future SOC 2 auditor which criteria each control meets, with proof
- Undo: Revert this commit with git revert. No cloud change.

## 2026-12-28 20:30 | docs: redact project ID and owner email from docs and evidence, move state bucket name to a local backend file, clearer wording on test data
- Files changed:
  - .gitignore
  - README.md
  - docs/CHANGELOG.md
  - docs/evidence-pack.md
  - docs/findings.md
  - docs/restore-test.md
  - evidence/README.md
  - evidence/after/00-run-info.txt
  - evidence/after/06-iam-policy.json
  - evidence/after/07-broad-roles.txt
  - evidence/after/08-service-accounts.txt
  - evidence/after/09-user-managed-keys.txt
  - evidence/after/10-cloudrun-env-sources.txt
  - evidence/after/11-buckets.txt
  - evidence/after/13-log-sinks.txt
  - evidence/after/artifact-images.txt
  - evidence/after/restore-audit-log.txt
  - evidence/after/restore-timing.txt
  - evidence/before/00-run-info.txt
  - evidence/before/06-iam-policy.json
  - evidence/before/07-broad-roles.txt
  - evidence/before/08-service-accounts.txt
  - evidence/before/09-user-managed-keys.txt
  - evidence/before/13-log-sinks.txt
  - evidence/before/rule-default-allow-icmp.json
  - evidence/before/rule-default-allow-internal.json
  - evidence/before/rule-default-allow-rdp.json
  - evidence/before/rule-default-allow-ssh.json
  - evidence/plans/04-foundation.txt
  - evidence/plans/05-network.txt
  - evidence/plans/06-stepA-retry-outputs.txt
  - evidence/plans/06-stepA.txt
  - evidence/plans/07-stepB-outputs.txt
  - evidence/plans/07-stepB.txt
  - evidence/plans/08-stepC-wif-fix-outputs.txt
  - evidence/plans/08-stepC-wif-fix.txt
  - scripts/checkpoints.txt
  - terraform/providers.tf
  - terraform/backend.hcl.example
- Why: Keep account details out of the public repo while the proof stays the same
- Undo: Revert this commit with git revert. Then put the bucket name back in terraform/providers.tf and run terraform init again.
