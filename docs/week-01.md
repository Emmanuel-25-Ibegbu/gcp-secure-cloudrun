# Week 1 update (2026-12-18 to 2026-12-26)

Done
- Reviewed the starting setup and recorded 6 findings with before proof (docs/findings.md).
- Rebuilt the platform in Terraform: custom VPC with deny-by-default firewall and flow logs, per-job service accounts, Secret Manager, versioned data bucket, Artifact Registry, Cloud Run.
- Moved the project into the Organization and turned on org policies that block service account keys and VM public IPs.
- Replaced the downloaded deploy key with keyless GitHub Actions login through Workload Identity Federation.
- Turned on Data Access audit logs and a 180-day security log bucket.
- Added an uptime check and Slack alerts for downtime, errors and latency. All three tested live.
- Fixed all 6 findings and re-ran the audit for after proof.
- Restore test passed: deleted file recovered in 39 seconds, 4 minutes 22 seconds end to end.

Next week
- Hand over the evidence pack and walk the team through the runbook.
- Optional: vulnerability scanning and a staging project (see Recommendations in docs/findings.md).

Blockers or decisions needed from you
- Confirm whether the public API should stay open to all callers, or sit behind a load balancer with Cloud Armor.

Changes made this week (details and undo steps in docs/CHANGELOG.md)
- Terraform foundation, network and org guardrails
- Identities, keyless login, registry, secret, data bucket and logging
- Cloud Run service and Slack alerts
- Keyless deploy pipeline
- Remediation of findings F1 to F6
