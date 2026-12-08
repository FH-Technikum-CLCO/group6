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

TODO (fill in before the presentation): which tool, how it was connected to the repo,
which prompts, which PRs were created or reviewed with it.
