# Evidence

Proof for the controls in [docs/evidence-pack.md](../docs/evidence-pack.md) and the findings in [docs/findings.md](../docs/findings.md). The SOC 2 criteria each control supports are in [docs/soc2-readiness.md](../docs/soc2-readiness.md).

Project: PROJECT_ID, region us-central1. Secret values shown in the evidence are placeholders, and real secret values were never captured. The project ID and account email are replaced with PROJECT_ID and OWNER_EMAIL.

## Folders

| Folder | What it holds | How it was made |
|---|---|---|
| before/ | The insecure starting state, 14 text files | scripts/security-audit.sh on 2026-12-18, before any fix |
| after/ | The same checks after the secure build, plus extra proof files | scripts/security-audit.sh and gcloud, re-run in the remediation step |
| plans/ | Every Terraform plan before it was applied, plus outputs | scripts/tf.sh saves each plan here before asking to apply |
| screenshots/ | Console and GitHub screenshots, listed below | Taken by hand after each step |

Read before/ and after/ side by side. The same file number checks the same thing, so 03-open-ingress-rules.txt in both folders shows the firewall before and after.

## Screenshots

Click any file name to open the screenshot. The first word of each file name tells you which part of the project it belongs to:

| Starts with | Meaning |
|---|---|
| before- | The insecure setup, before any fix |
| setup- | Project setup, like the budget alert |
| state- and phase5- | The Terraform foundation, org policies and secure network |
| stepA-, stepB-, stepC- | The secure build, in the order it was built |
| after- | A finding from docs/findings.md after it was fixed. Compare it with the before- file for the same finding |

### Baseline and setup

| File | What it shows | Why it matters | Links to |
|---|---|---|---|
| [setup-budget-alert.png](screenshots/setup-budget-alert.png) | $7 monthly budget with alerts at 50, 90, 100 and 150 percent | Cost guardrail for the project | Setup |
| [before-firewall.png](screenshots/before-firewall.png) | default-allow-ssh (tcp:22), default-allow-rdp (tcp:3389) and default-allow-icmp open to 0.0.0.0/0 | Anyone on the internet could try to reach VMs on SSH and RDP | F1 |
| [before-iam.png](screenshots/before-iam.png) | ci-deployer and the default compute account both hold Editor on the project | One leaked identity could change almost anything | F2, F5 |
| [before-sa-key.png](screenshots/before-sa-key.png) | ci-deployer has an active user-managed key that never expires | A downloaded key works forever if it leaks | F3 |
| [before-cloudrun-secret.png](screenshots/before-cloudrun-secret.png) | core-api shows PSP_SECRET_KEY and its value in plain text | Anyone with view access to the service can read the secret | F4 |
| [before-log-buckets.png](screenshots/before-log-buckets.png) | Only _Default (30 days) and _Required (400 days, admin activity only) | No bucket keeps security logs for the 180 days the partner's security review asks for | F6 |

### Foundation and guardrails

| File | What it shows | Why it matters | Links to |
|---|---|---|---|
| [state-bucket.png](screenshots/state-bucket.png) | Terraform state bucket: not public, uniform access, versioning on | State stays private and old versions can be recovered | C01 |
| [phase5-subnet-flow-logs.png](screenshots/phase5-subnet-flow-logs.png) | app-subnet in secure-vpc with private Google access on | The app network is separate from the default network | C02, C10 |
| [phase5-firewall-deny.png](screenshots/phase5-firewall-deny.png) | deny-all-ingress and deny-all-egress on secure-vpc, priority 65000 | The new network blocks all traffic unless a rule allows it | C03, F1 |
| [phase5-org-policy-no-keys.png](screenshots/phase5-org-policy-no-keys.png) | iam.disableServiceAccountKeyCreation enforced on the project | Nobody can create a new service account key, so F3 cannot come back | C06, C17 |
| [phase5-org-policy-no-vm-ip.png](screenshots/phase5-org-policy-no-vm-ip.png) | compute.vmExternalIpAccess set to deny all | No VM in this project can get a public IP | C04, C17 |

### Step A: identities, keyless login, registry, secret, data, logging

| File | What it shows | Why it matters | Links to |
|---|---|---|---|
| [stepA-service-accounts.png](screenshots/stepA-service-accounts.png) | api-runtime and gh-deployer with no keys, next to ci-deployer which still has one | One account per job, and the new accounts are keyless | C05, C06 |
| [stepA-gh-deployer-no-keys.png](screenshots/stepA-gh-deployer-no-keys.png) | gh-deployer Keys tab: no rows | The deploy account has no key to steal | C06, C07 |
| [stepA-wif-provider-condition.png](screenshots/stepA-wif-provider-condition.png) | WIF provider rule: only repo Emmanuel-25-Ibegbu/gcp-secure-cloudrun on refs/heads/main | GitHub can log in only from this repo and branch | C07 |
| [stepA-registry-immutable.png](screenshots/stepA-registry-immutable.png) | Artifact Registry repo secure-api, Docker, immutable tags True | A released image tag cannot be replaced | C16 |
| [stepA-secret-permissions.png](screenshots/stepA-secret-permissions.png) | api-runtime is the only direct Secret Accessor on psp-secret-key. Editor grants still inherited at this point | Only the app can read the secret. The inherited Editor grants are removed in Step D | C08, F2, F5 |
| [stepA-data-bucket-config.png](screenshots/stepA-data-bucket-config.png) | PROJECT_ID-app-data: uniform access, not public, soft delete 7 days, versioning on | Deleted or overwritten files can be recovered | C14 |
| [stepA-audit-logs-data-access.png](screenshots/stepA-audit-logs-data-access.png) | Admin read, Data read and Data write on for Storage, IAM, Secret Manager and STS | Every read of a secret, file or login token is recorded | C09 |
| [after-security-log-bucket-180d.png](screenshots/after-security-log-bucket-180d.png) | security-logs-180d with 180 days retention | Security logs are kept as long as the partner's security review asks for | C11, F6 |
| [stepA-log-sink.png](screenshots/stepA-log-sink.png) | Sink security-logs-to-180d sends audit, VPC flow and firewall logs to that bucket, with data already flowing | The right logs actually reach the 180-day bucket | C10, C11, F6 |

### Step B: Cloud Run and alerts

| File | What it shows | Why it matters | Links to |
|---|---|---|---|
| [after-cloudrun-secret-manager.png](screenshots/after-cloudrun-secret-manager.png) | secure-api reads PSP_SECRET_KEY from Secret Manager (psp-secret-key, latest), no value visible | The secret is no longer stored in plain text | C08, F4 |
| [after-cloudrun-runtime-sa.png](screenshots/after-cloudrun-runtime-sa.png) | secure-api runs as Cloud Run runtime for secure-api (api-runtime) | The app no longer runs as an Editor account | C05, F5 |
| [stepB-cloudrun-vpc-egress.png](screenshots/stepB-cloudrun-vpc-egress.png) | Direct VPC egress to secure-vpc and app-subnet, private ranges only | Private traffic goes through the controlled network | C02 |
| [stepB-uptime-check.png](screenshots/stepB-uptime-check.png) | secure-api /health at 100 percent uptime from 6 regions, HTTPS with SSL validation | The service is checked every 60 seconds from outside | C12 |
| [stepB-alert-policies.png](screenshots/stepB-alert-policies.png) | 3 alert policies on: service down, 5xx errors, high latency | The team hears about problems before customers do | C12 |
| [stepB-alert-slack-channel.png](screenshots/stepB-alert-slack-channel.png) | Alert policy notification channel: Slack | Alerts reach people, not just a console | C12 |
| [stepB-slack-test-alert.png](screenshots/stepB-slack-test-alert.png) | Test notification from Google Cloud Monitoring in #secure-api-alerts-gcp | The Slack connection works end to end | C12 |

### Step C: keyless pipeline

| File | What it shows | Why it matters | Links to |
|---|---|---|---|
| [stepC-github-variables.png](screenshots/stepC-github-variables.png) | 4 repository variables: project, region, WIF provider, deployer account | The pipeline needs only IDs, not keys | C07 |
| [stepC-github-no-secrets.png](screenshots/stepC-github-no-secrets.png) | This repository has no secrets | No GCP key is stored in GitHub | C06, C07 |
| [stepC-wif-rejected-wrong-repo.png](screenshots/stepC-wif-rejected-wrong-repo.png) | First run failed: token rejected by the attribute condition (repo name typo in config) | The WIF rule refuses any repo that does not match exactly | C07 |
| [stepC-keyless-auth-step.png](screenshots/stepC-keyless-auth-step.png) | Authenticate to Google Cloud (keyless) passed, then build, push, deploy and smoke test | GitHub deployed with a short-lived token, no key file | C07 |
| [stepC-pipeline-green-deployment.png](screenshots/stepC-pipeline-green-deployment.png) | Successful run with the deployment record: commit f08c4bc, image tagged with the same commit, service URL | Every release traces back to its exact code | C07, C15, C16 |
| [stepC-cloudrun-own-image.png](screenshots/stepC-cloudrun-own-image.png) | Revision 00002 takes 100 percent of traffic and runs the image from Artifact Registry | The real app replaced the placeholder image | C07, C16 |

### Step D: alert tests

Each alert was set off on purpose with the app's test-only fault routes, which are off by default and switched on only for the test.

| File | What it shows | Why it matters | Links to |
|---|---|---|---|
| [alert-5xx-slack-open-closed.png](screenshots/alert-5xx-slack-open-closed.png) | Slack: secure-api 5xx errors opened at 8:47 PM (33 errors per minute against a threshold of 1), then closed at 8:53 PM when errors returned to 0 | The error alert reaches the team and clears by itself when the problem stops | C12 |
| [alert-5xx-incident-chart.png](screenshots/alert-5xx-incident-chart.png) | Incident page: errors rise to about 34 per minute, the alert fires, then drops back under the threshold. Duration 5 minutes 56 seconds | Shows the alert followed the real error rate, not a manual trigger | C12 |
| [alert-latency-slack-open-closed.png](screenshots/alert-latency-slack-open-closed.png) | Slack: secure-api high latency opened at 10:21 PM (p95 3,025.786 ms against a threshold of 1,000 ms), then closed at 10:25 PM back at 9.5 ms | The slow-response alert reaches the team and clears when speed returns to normal | C12 |
| [alert-latency-incident-chart.png](screenshots/alert-latency-incident-chart.png) | Incident page: p95 latency jumps from near 0 to about 3 seconds, above the 1-second threshold line, then drops back | Shows the alert followed real response times | C12 |
| [alert-downtime-slack-open-closed.png](screenshots/alert-downtime-slack-open-closed.png) | Slack: secure-api is down opened at 9:23 AM when the uptime check started failing, then closed at 9:29 AM when it returned to normal | The outage alert reaches the team and clears when the service is back | C12 |
| [alert-downtime-incident-chart.png](screenshots/alert-downtime-incident-chart.png) | Incident page: failing checks rise from 0 to 6, meaning all 6 checker regions could not reach the API, then fall back to 0. Duration 6 minutes 1 second | Shows the outage was seen from every region, not one flaky checker | C12 |

### Step D: remediation, the after state

These match the before- screenshots. The firewall rules were backed up to before/rule-*.json before deletion.

| File | What it shows | Why it matters | Links to |
|---|---|---|---|
| [after-firewall.png](screenshots/after-firewall.png) | Only deny-all-ingress and deny-all-egress on secure-vpc. The open default SSH, RDP and ICMP rules are gone | Nothing on the internet can reach the network unless a rule allows it | F1, C03 |
| [after-vpc-networks.png](screenshots/after-vpc-networks.png) | Only secure-vpc, custom mode, 1 subnet, 2 firewall rules. The default network is deleted | The auto-created network with open rules no longer exists | F1, C02 |
| [after-iam.png](screenshots/after-iam.png) | api-runtime has Logs Writer and Monitoring Metric Writer, gh-deployer has Cloud Run Developer, the project owner keeps Owner. No service account has Editor | Each identity has only what its job needs | F2, F5, C05 |
| [after-service-accounts-no-keys.png](screenshots/after-service-accounts-no-keys.png) | ci-deployer is gone. api-runtime, gh-deployer and the default compute account all show No keys | No long-lived key exists in the project | F2, F3, C06 |
| [after-secret-permissions.png](screenshots/after-secret-permissions.png) | psp-secret-key: only api-runtime (Secret Accessor) and the project owner. The inherited Editor entries are gone | Compare with stepA-secret-permissions.png. Only the app can read the secret | F2, F4, F5, C08 |
| [after-cloudrun-services.png](screenshots/after-cloudrun-services.png) | Only secure-api is running. core-api with the plain-text secret is deleted | The service that exposed the secret no longer exists | F4 |

IAM Recommender was enabled and run (after/iam-recommender.txt). It returned no recommendations, because it needs about 90 days of usage history. It should be re-run after 90 days of normal traffic.

### Step E: restore test

Full write-up with timing in [docs/restore-test.md](../docs/restore-test.md).

| File | What it shows | Why it matters | Links to |
|---|---|---|---|
| [restore-audit-log.png](screenshots/restore-audit-log.png) | Logs Explorer, filtered to ledger-test.csv: upload (create, 12:26), delete (12:27), restore (create, 12:31) and the verifying downloads (get), all by the operator account. The red rows are lookups that found no file, before the upload and just before the restore | Every step of the recovery is recorded in Cloud Audit Logs with who and when | C09, C14 |

Text proof for the same test is in after/restore-timing.txt, after/restore-hash-original.txt, after/restore-hash-restored.txt and after/restore-audit-log.txt.
