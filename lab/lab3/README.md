# Lab 3 – Status page (Group 6)

A timer-triggered Azure Function checks a few URLs every minute and writes the
result to `status.json` in the static website. The status page reads that file
and shows every service as green or red.

```
Timer (1 min) -> Azure Function -> checks 3 URLs
                      |-> writes status.json -> Storage static website -> status page (browser)
                      |-> logs "CHECK name=.. status=.." -> Application Insights -> Log Analytics
                                                                          |-> saved query (history)
                                                                          |-> alert rule -> e-mail
```

| Part | Azure service | Terraform |
|---|---|---|
| Status page + `status.json` | Storage account, static website | `main.tf` |
| Checker | Azure Functions (Flex Consumption) | `main.tf`, code in `function/` |
| Logs | Application Insights, Log Analytics | `main.tf` |
| History (extension) | Log Analytics saved query | `history.tf` |
| Alert (extension) | Azure Monitor alert rule + action group | `alert.tf` |

State: remote, Azure Storage (`group6-lab3.tfstate`). Deployment: GitHub Actions
(`.github/workflows/lab3-terraform.yml`), login via OIDC.

## Demo: make the page turn red

Portal > storage account > Storage browser > Blob containers > `$web` > delete `demo.html`.
After the next check (max. 1 minute) the status page shows `Demo-Target` as DOWN.
Re-run the pipeline (or upload `demo.html` again) to turn it green.

## How we used AI

**Tool:** Claude Code in the Claude desktop app (Code tab). The session was started with the repository folder `group6` selected, on the branch `feature/base`. Claude Code can only read and change files inside that folder.

**Setup (to repeat it):**
1. Clone the repository and create a branch (`git checkout -b feature/base`).
2. Open the Code tab in the Claude desktop app and select the repository folder (not a parent folder).
3. Install and log in the GitHub CLI (`gh auth login`) so that branches and pull requests can be created from the terminal.

**What the AI did:**
- Wrote the first version of the Terraform code, the function, the status page and the workflow (in a Claude chat).
- Claude Code reviewed `lab/lab3` and the workflow. Prompt: "Read lab/lab3 and .github/workflows/lab3-terraform.yml, check for errors and fix them. Do not change the architecture." Result: it added the resource provider `Microsoft.App` (needed for Flex Consumption) and the missing `backend.hcl.example`.
- The two extension files (`history.tf`, `alert.tf`) were also written with Claude. Each person added them on their own branches and opened pull requests. We fixed the formatting errors that the pipeline found.
- Claude Code reviewed the merged pull requests #2 and #3 and posted a comment on each (`gh pr comment`).

**Limits:** GitHub Copilot was not used because nobody in the group has GitHub Education. The AI could not run Terraform against Azure, so the pipeline (lint, plan, apply) was the real test.
