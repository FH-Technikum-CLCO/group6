# Lab 2: Storage account with Terraform

Deploys a resource group, a storage account and a private blob container in Azure.
State is stored remotely in an Azure Storage account (container for the state).

## Names are personal

Every team member has their own Azure subscription and their own state storage.
No personal names are stored in this repository:

- Locally: copy `backend.hcl.example` to `backend.hcl` and fill in your values.
  `backend.hcl` is ignored by Git.
- In the pipeline: six repository variables (Settings > Secrets and variables > Actions > **Variables**):

| Variable | Value |
|---|---|
| `AZURE_CLIENT_ID` | Client ID of the managed identity |
| `AZURE_TENANT_ID` | Tenant ID |
| `AZURE_SUBSCRIPTION_ID` | Subscription ID |
| `TFSTATE_RESOURCE_GROUP` | Resource group of the state storage |
| `TFSTATE_STORAGE_ACCOUNT` | Name of the state storage account |
| `TFSTATE_CONTAINER` | Name of the state container |

## Prerequisites (both systems)

- Azure CLI, Terraform >= 1.9
- `az login` done
- Your own user has the role **Storage Blob Data Contributor** on the state storage account
  (Owner and Contributor are not enough to read the state)
- The pipeline identity has **Contributor** on the subscription and
  **Storage Blob Data Contributor** on the state storage account

### Install

| | Terraform | Azure CLI |
|---|---|---|
| Windows (PowerShell) | `winget install Hashicorp.Terraform` | `winget install Microsoft.AzureCLI` |
| Linux / macOS | see https://developer.hashicorp.com/terraform/install | see https://learn.microsoft.com/cli/azure/install-azure-cli |

Open a new terminal after installing.

## Run locally

### Windows (PowerShell)

```powershell
az login
cd labs\lab2
$env:ARM_SUBSCRIPTION_ID = (az account show --query id -o tsv)
Copy-Item backend.hcl.example backend.hcl
notepad backend.hcl
terraform init -backend-config=backend.hcl
terraform plan
terraform apply
```

### Linux / macOS (bash)

```bash
az login
cd labs/lab2
export ARM_SUBSCRIPTION_ID=$(az account show --query id -o tsv)
cp backend.hcl.example backend.hcl
nano backend.hcl
terraform init -backend-config=backend.hcl
terraform plan
terraform apply
```

Clean up afterwards: `terraform destroy`

## Pipeline

`.github/workflows/lab2-terraform.yml`: Lint (fmt, validate, TFLint), Plan on every pull request,
Apply after the merge to `main`, Destroy only by hand (Actions > Run workflow, type `destroy`).
Jobs that talk to Azure use the GitHub environment `azure` (GitHub creates it on the first run).
The federated credential of the managed identity must therefore use Entity **Environment** with the name `azure`.
