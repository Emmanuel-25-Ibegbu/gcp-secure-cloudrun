# Misconfiguration review

Baseline review date: 2026-12-18. Project: PROJECT_ID, region us-central1.

Secret values shown in the evidence are placeholders, and real secret values were never captured. The project ID and account email are replaced with PROJECT_ID and OWNER_EMAIL.

This review was run to answer an enterprise partner's security review. Each finding is tagged with the SOC 2 criteria it breaks, so the fix doubles as SOC 2 evidence. The full mapping is in [soc2-readiness.md](soc2-readiness.md).

Evidence was collected with scripts/security-audit.sh. Before files are in evidence/before. After files are in evidence/after.

| ID | Finding | SOC 2 | Risk | Evidence (before) | Fix | Evidence (after) |
|---|---|---|---|---|---|---|
| F1 | Default VPC allows SSH (tcp:22), RDP (tcp:3389) and ICMP from 0.0.0.0/0. Firewall logging is off on these rules. | CC6.6 | High | evidence/before/03-open-ingress-rules.txt, evidence/screenshots/before-firewall.png | Delete the default VPC. Use a custom VPC with deny-by-default firewall and firewall logs on. | evidence/after/01-networks.txt and 03-open-ingress-rules.txt (only secure-vpc and its deny rule remain), evidence/screenshots/after-firewall.png, after-vpc-networks.png. Old rules backed up in evidence/before/rule-*.json |
| F2 | Service account ci-deployer has roles/editor on the whole project. | CC6.1, CC6.3 | High | evidence/before/07-broad-roles.txt, evidence/screenshots/before-iam.png | Delete ci-deployer. Use one service account per job with only the roles it needs. | evidence/after/07-broad-roles.txt (only the project owner holds a broad role), evidence/screenshots/after-iam.png, after-service-accounts-no-keys.png |
| F3 | ci-deployer has a user-managed key that never expires (expiry 9999-12-31). The key was downloaded to a laptop. | CC6.1 | High | evidence/before/09-user-managed-keys.txt, evidence/screenshots/before-sa-key.png | Delete the key. Use keyless GitHub login through Workload Identity Federation. | evidence/after/09-user-managed-keys.txt (no keys on any account), evidence/after/org-policies.txt (new keys blocked), evidence/screenshots/after-service-accounts-no-keys.png, stepC-github-no-secrets.png |
| F4 | Cloud Run service core-api stores PSP_SECRET_KEY as a plain-text environment variable. Anyone with view access to the service can read it. | CC6.1, CC6.7 | High | evidence/before/10-cloudrun-env-sources.txt, evidence/screenshots/before-cloudrun-secret.png | Move the secret to Secret Manager and reference it from Cloud Run. | evidence/after/10-cloudrun-env-sources.txt (PSP_SECRET_KEY SECRET_MANAGER on secure-api, core-api deleted), evidence/screenshots/after-cloudrun-secret-manager.png, after-cloudrun-services.png, after-secret-permissions.png |
| F5 | The default compute service account has roles/editor. core-api runs as this account, so a break-in to the app gives Editor on the project. | CC6.1, CC6.3 | High | evidence/before/07-broad-roles.txt, evidence/before/10-cloudrun-env-sources.txt, evidence/screenshots/before-iam.png | Remove the Editor binding. Run the API as a dedicated runtime service account. | evidence/after/07-broad-roles.txt, evidence/after/10-cloudrun-env-sources.txt (runtime SA: api-runtime), evidence/screenshots/after-iam.png, after-cloudrun-runtime-sa.png |
| F6 | The _Default log bucket keeps logs 30 days. The partner's security review asks for 180. No VPC flow logs. Data Access audit logs are off. | CC7.2 | Medium | evidence/before/12-log-buckets.txt, evidence/screenshots/before-log-buckets.png | 180-day security log bucket with a sink, flow logs on the subnet, Data Access logs on for key services. | evidence/after/12-log-buckets.txt (security-logs-180d, 180 days), evidence/after/subnet-flow-logs.txt, evidence/screenshots/after-security-log-bucket-180d.png, stepA-log-sink.png, stepA-audit-logs-data-access.png |

Remediation completed on 2026-12-26. All six findings are closed. Each after file comes from the same audit script as the before file, so matching file numbers can be compared directly.

## Recommendations (not in scope, worth doing next)

| Item | Why | Effort |
|---|---|---|
| Turn on Artifact Registry vulnerability scanning | Flags known vulnerabilities in images. Costs about $0.26 per image, so it was left off for now | Low |
| Write the core SOC 2 policies (access, change, incident, backup) | Auditors test controls against written policy. The runbook and change log are a strong base | Medium |
| Re-run IAM Recommender after 90 days | It needs about 90 days of usage history before it can suggest role cuts | Low |
| Add a staging project | Test releases before production with the same Terraform and pipeline | Medium |
| Put Cloud Armor in front of secure-api | Adds rate limiting and web attack filtering for the public API. Needs a load balancer | Medium |
| Add alert documentation and severity | Each alert policy can carry a short runbook link and a severity, so on-call knows what to do first | Low |
