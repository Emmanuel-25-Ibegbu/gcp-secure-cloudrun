# Restore test

Date: 2026-12-26
Operator: Emmanuel Ibegbu
Bucket: secure-api-lab-30797-app-data (versioning on, soft delete 7 days, lifecycle keeps 5 old versions)
Test file: ledgers/ledger-test.csv, a small fake ledger with made-up transactions

## Goal

Prove that a file deleted by mistake can be recovered, show the exact steps, and measure how long recovery takes.

## Steps

1. Created ledger-test.csv and saved its SHA-256 fingerprint: a1853a2ab6b2ab25d6c668623d128ea45db0ebc3f1ad37d9ef961f2c9bd8e8d4
2. Uploaded it to gs://secure-api-lab-30797-app-data/ledgers/ledger-test.csv.
3. T0: deleted the file with gcloud storage rm. A normal listing then returned "One or more URLs matched no objects", so the file looked gone.
4. Listed all versions with gcloud storage ls -a and found the hidden noncurrent version, generation 1798284379399016.
5. T1: copied that generation back to the live name with gcloud storage cp.
6. T2: downloaded the restored file and checked its fingerprint. Match: yes, identical to step 1.

Every timestamp was written by the script with date -u, not typed by hand.

## Timing

| Step | Time (UTC) |
|---|---|
| T0 delete | 2026-12-26T11:27:24Z |
| T1 restore start | 2026-12-26T11:31:07Z |
| T2 restore verified | 2026-12-26T11:31:46Z |
| Restore and verify (T1 to T2) | 39 seconds |
| Total time to recover (T0 to T2) | 4 minutes 22 seconds (262 seconds) |

The 3 minutes 43 seconds between T0 and T1 is operator time: noticing the file was gone, confirming it, and finding the old version. The technical restore itself took 39 seconds. A runbook and practice shorten the operator part.

## Commands used

```bash
BUCKET="${PROJECT_ID}-app-data"
gcloud storage ls -a "gs://${BUCKET}/ledgers/"
GEN=$(gcloud storage ls -a "gs://${BUCKET}/ledgers/ledger-test.csv" | tail -1 | tr -d '\r')
gcloud storage cp "$GEN" "gs://${BUCKET}/ledgers/ledger-test.csv"
sha256sum ledger-restored.csv
```

## Evidence

- evidence/after/restore-timing.txt: the three timestamps and the generation restored
- evidence/after/restore-hash-original.txt and restore-hash-restored.txt: matching fingerprints
- evidence/after/restore-audit-log.txt: Cloud Audit Logs entries for the delete and the restore
- evidence/screenshots/restore-audit-log.png: the same entries in Logs Explorer

## Limits

- The lifecycle rule keeps the 5 newest old versions of each file. Older ones are deleted.
- When an old version is deleted, soft delete keeps it recoverable for 7 more days.
- This test restored one small file by hand. A large or many-file restore would need a script and would take longer.
