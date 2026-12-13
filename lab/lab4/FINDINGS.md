# Checkov findings (Lab 3 code) and decision

Tool: Checkov 3.4.15. Command: see `.github/workflows/security-scan.yml`.
Decision: **Fix** = we want to change it. **Accept** = we know it and keep it, with a reason.

| ID | Finding | Decision | Reason / fix |
|---|---|---|---|
| CKV_AZURE_59, CKV_AZURE_190, CKV2_AZURE_47 | Storage allows public / anonymous blob access | Fix (proposal) | Per Microsoft docs the static website endpoint keeps working with `allow_nested_items_to_be_public = false`. Test in a PR before the final destroy. |
| CKV2_AZURE_40 | Shared key authorization enabled | Accept (for now) | The Function connects with the storage key. Fix: managed identity + role, more work. |
| CKV2_AZURE_33 | No private endpoint | Accept | Needs VNet and paid features; the page is public by design. |
| CKV2_AZURE_1 | No customer-managed key | Accept | Only public status data. |
| CKV_AZURE_206 | LRS, no geo replication | Accept | Cost; data is recreated every minute. |
| CKV_AZURE_33, CKV2_AZURE_21 | No storage logging (queue, blob read) | Accept | Cost and noise for a demo. Activity log and Application Insights exist. |
| CKV2_AZURE_38 | No soft delete | Accept | Data is recreated every minute. |
| CKV2_AZURE_41 | No SAS expiration policy | Accept | No SAS tokens are used. |
| CKV_AZURE_225, CKV_AZURE_212 | Service plan not zone redundant, one instance | Accept | Cost; a status page demo needs no failover. |
| CKV_GHA_7 | workflow_dispatch has an input (`destroy`) | Accept | The input is the safety check: destroy only if the word is typed. |
| (no ID, manual finding) | Actions pinned by tag in lab2/lab3 workflows | Fix (proposal) | Pin to commit SHA like `security-scan.yml`. Changing `lab3-terraform.yml` triggers an Apply (paths `lab/lab3/**` are not touched, but check the trigger first). |
| Secrets framework | No secrets found | OK | Checked with a fake key: the scanner detects it. |
