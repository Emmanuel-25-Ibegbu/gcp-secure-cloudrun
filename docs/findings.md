# Misconfiguration review

Baseline review date: 2026-12-18. Project: secure-api-lab-30797, region us-central1.

Scope note: this is a portfolio rebuild of a real job brief. The insecure baseline was built by hand in a lab project to match the setup the brief describes. All secret values are random and work nowhere.

Evidence was collected with scripts/security-audit.sh. Before files are in evidence/before. After files go in evidence/after in Phase 13.

| ID | Finding | Risk | Evidence (before) | Fix | Evidence (after) |
|---|---|---|---|---|---|
| F1 | Default VPC allows SSH (tcp:22), RDP (tcp:3389) and ICMP from 0.0.0.0/0. Firewall logging is off on these rules. | High | evidence/before/03-open-ingress-rules.txt, evidence/screenshots/before-firewall.png | Delete the default VPC. Use a custom VPC with deny-by-default firewall and firewall logs on. | evidence/after/03-open-ingress-rules.txt |
| F2 | Service account ci-deployer has roles/editor on the whole project. | High | evidence/before/07-broad-roles.txt, evidence/screenshots/before-iam.png | Delete ci-deployer. Use one service account per job with only the roles it needs. | evidence/after/07-broad-roles.txt |
| F3 | ci-deployer has a user-managed key that never expires (expiry 9999-12-31). The key was downloaded to a laptop. | High | evidence/before/09-user-managed-keys.txt, evidence/screenshots/before-sa-key.png | Delete the key. Use keyless GitHub login through Workload Identity Federation. | evidence/after/09-user-managed-keys.txt |
| F4 | Cloud Run service core-api stores PSP_SECRET_KEY as a plain-text environment variable. Anyone with view access to the service can read it. | High | evidence/before/10-cloudrun-env-sources.txt, evidence/screenshots/before-cloudrun-secret.png | Move the secret to Secret Manager and reference it from Cloud Run. | evidence/after/10-cloudrun-env-sources.txt |
| F5 | The default compute service account has roles/editor. core-api runs as this account, so a break-in to the app gives Editor on the project. | High | evidence/before/07-broad-roles.txt, evidence/before/10-cloudrun-env-sources.txt, evidence/screenshots/before-iam.png | Remove the Editor binding. Run the API as a dedicated runtime service account. | evidence/after/07-broad-roles.txt |
| F6 | The _Default log bucket keeps logs 30 days. The brief requires 180. No VPC flow logs. Data Access audit logs are off. | Medium | evidence/before/12-log-buckets.txt, evidence/screenshots/before-log-buckets.png | 180-day security log bucket with a sink, flow logs on the subnet, Data Access logs on for key services. | evidence/after/12-log-buckets.txt |

Fill the "Evidence (after)" column and add the after screenshots in Phase 13.
