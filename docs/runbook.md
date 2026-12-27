# Runbook: secure-api

## Deploy
Merge or push to main. GitHub Actions builds, pushes, and deploys. Manual run: Actions > Build and deploy secure-api > Run workflow.

## Roll back a bad release
```bash
gcloud run revisions list --service secure-api --region us-central1
gcloud run services update-traffic secure-api --region us-central1 --to-revisions REVISION_NAME=100
```
Back to normal: push a fix, or run update-traffic with --to-latest.

## Rotate the PSP secret key
read -rs asks for the new value without showing it or saving it in shell history:
```bash
read -rs NEW_VALUE
printf "%s" "$NEW_VALUE" | gcloud secrets versions add psp-secret-key --data-file=-
unset NEW_VALUE
```
Run the deploy workflow so a new revision picks up the new version, because running instances keep the value they started with. Check /api/v1/status, then disable the old version. Wait until the app is confirmed working, so you can switch back if the new value is wrong:
```bash
gcloud secrets versions list psp-secret-key
gcloud secrets versions disable OLD_VERSION --secret psp-secret-key
```

## Respond to an alert
1. Open the Slack alert link to see the chart.
2. Logs Explorer: resource.type="cloud_run_revision" AND resource.labels.service_name="secure-api" AND severity>=ERROR
3. If a new release caused it, roll back.
4. Write what happened in docs/CHANGELOG.md.

## Restore a deleted file
See docs/restore-test.md.

## Change infrastructure
Edit terraform/ in VS Code, then in Git Bash run ./scripts/tf.sh with a short step name, then ./scripts/checkpoint.sh and answer the 3 questions.

## Give a teammate access
Grant roles to named people or Google groups. Never create a service-account key. Never grant Owner or Editor to a service account.

## Troubleshooting: gcloud in Git Bash on Windows
Three problems came up when running scripts/security-audit.sh on Windows. Each one is fixed in the script.

1. Error: 'C:\Users\...\Google\Cloud' is not recognized. Cause: calling gcloud.cmd when the SDK folder name has a space (Cloud SDK) and an argument also has spaces. Windows strips the wrong quotes. Fix: call plain gcloud and set CLOUDSDK_PYTHON in ~/.bashrc to the Python bundled with the SDK.
2. Error: Invalid list filter expression. Cause: gcloud turns the filter into an API query, and the API rejects it for list fields like sourceRanges. Fix: write the field as sourceRanges.list() so gcloud filters on the local machine.
3. Error: INVALID_ARGUMENT: Unknown error in a loop. Cause: gcloud output on Windows ends each line with a hidden \r, so the next command gets a bad value. Check with cat -A and look for ^M. Fix: pipe gcloud output through tr -d "\r".
4. Error: wsarecv ... failed to respond during terraform apply. Cause: the internet connection dropped while Terraform waited for GCP. The resources were created but never saved in state. Check what exists with gcloud, add each one with terraform import, then run a plan and confirm "No changes". If the error says "no such host", nothing was sent to GCP, so a plain rerun is enough.
