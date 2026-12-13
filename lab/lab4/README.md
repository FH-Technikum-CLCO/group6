# Lab 4 - Security concept for the status page (Lab 3)

Scope: the Lab 3 status page (timer Azure Function -> `status.json` in a static website -> Application Insights / Log Analytics -> alert e-mail).
Subscription: "Azure for Students" in the directory of the group. Presentation: 17.12.2026.

## 1. Regulations and threats

**Regulations (what applies to a student status page):**

| Rule | Applies? | Why |
|---|---|---|
| GDPR | Yes, a little | The only personal data is the e-mail address of the alert receiver (action group) and the Azure account names. No visitor data is stored. Region should be in the EU; breach reporting would be 72 h. |
| NIS2 / NISG 2026 | No | Needs an "essential" or "important" entity. A student project is neither. Shown for the final project check. |
| Cyber Resilience Act | No | Applies to products with digital elements placed on the market. The status page is not sold or distributed. |
| US CLOUD Act | Note | Microsoft is a US company; data in EU regions can still be requested. Acceptable here, because the page only holds public status data. |
| ISO 27001 / SOC 2 | Inherited | Azure holds them; we do not. We only reuse the Azure controls. |

**Three most relevant OWASP Top 10:2025 risks for this system:**

| Risk | Where it appears | Mitigation |
|---|---|---|
| A02 Security Misconfiguration | Storage account: shared key enabled, public network access, blob anonymous access on (only needed for the static website) | Azure Policy (audit now, deny later), Checkov scan in every pull request, fix: `allow_nested_items_to_be_public = false` (static websites keep working, Microsoft docs) |
| A03 Software Supply Chain Failures | GitHub Actions pinned by tag, Python dependencies of the Function, Terraform providers | Pin actions to a commit SHA (done in `security-scan.yml`), `.terraform.lock.hcl` (already committed); Dependabot planned (needs `.github/dependabot.yml`) |
| A01 Broken Access Control | Who can deploy: pipeline identity and subscription Owners | OIDC without stored secrets, least privilege roles, destroy only manually with typed word, no HTTP trigger on the Function |

Strength already in place: A09 Logging and Alerting - every check is logged, and an alert rule sends an e-mail.

## 2. Azure Policy

Assigned on the subscription **by hand in the portal** (the pipeline identity cannot create assignments, probably Contributor only). `policies.tf` documents the same assignments as code and is not applied by the pipeline.
All five start with effect **Audit** (report, do not block). `Deny` would break our own deployment today.

| Policy (built-in, display name) | Why | What it shows for us |
|---|---|---|
| Secure transfer to storage accounts should be enabled | No plain HTTP to storage | expected compliant |
| Storage accounts should have the specified minimum TLS version (TLS 1.2) | No old TLS | expected compliant (`min_tls_version = TLS1_2`) |
| Storage accounts should prevent shared key access | Keys leak; identities can be revoked | expected NON-compliant (Function uses the key) |
| Storage account public access should be disallowed | Stops anonymous blob access | expected NON-compliant (we set it to true) |
| Function apps should only be accessible over HTTPS | No plain HTTP to the Function | expected compliant |

Click path (portal): Policy -> Authoring -> Assignments -> **Assign policy** -> Scope = subscription -> Policy definition (search the name above) -> Parameters tab: set Effect = Audit -> Review + create. Repeat five times. Compliance results appear after about 30 minutes (Policy -> Compliance); take a screenshot for the slide.
Optional: Defender for Cloud (free plan) and its "Microsoft cloud security benchmark" recommendations - check in the portal whether it is already active.

## 3. Scanning

`.github/workflows/security-scan.yml` runs **Checkov** on every pull request: Terraform (`lab/lab3`), GitHub Actions workflows and secrets in the files. Results go to the job summary (soft-fail: reports, does not block). Triage of every finding: see `FINDINGS.md`.
Result on the Lab 3 code at the time of writing (CI numbers can differ slightly, because the CI also scans the new workflow and all files in `lab/lab3`): Terraform 7 passed / 13 failed, workflows 238 passed / 2 failed, no secrets found.

## 4. Identity and network

**Who/what has access to what**

| Identity | Access | Check in portal (TO VERIFY) |
|---|---|---|
| GitHub Actions (OIDC, managed identity + federated credential, environment `azure`) | Deploys the resource group | Role on the subscription/resource group: Contributor is enough; Owner would be too much |
| Function App (storage key only, no managed identity) | Writes `status.json` to the storage account | Today via storage key (shared key); better: managed identity + role "Storage Blob Data Contributor" |
| Group members (Owners of the subscription) | Everything incl. policy and roles | Owner for 3 people is more than needed; Contributor + one Owner would do |
| Alert action group | Sends e-mail to one verified address | Address stored as repo variable, not in code |
| Visitors (anonymous) | Read-only: the status page | Intended |

**Public vs private**

| Part | Public or private | Note |
|---|---|---|
| Status page (static website endpoint) | Public | Intended: it is a public page |
| Storage account management and keys | Public endpoint, authenticated | No private endpoint (cost, student subscription); fix would be private endpoint + VNet |
| Function App | Public endpoint, but no HTTP trigger | Timer only: nothing to call from outside |
| Application Insights / Log Analytics | Public endpoint, authenticated | Access via Azure roles |
| Terraform state storage | Public endpoint, authenticated | Separate storage account, never destroyed |
