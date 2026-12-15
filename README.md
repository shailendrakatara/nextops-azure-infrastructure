# NextOps Azure Infrastructure

Terraform configuration for the NextOps development, QA, and production environments.

## Modules

- `azurerm_resource_group` creates resource groups.
- `azurerm_virtual_network` creates virtual networks.
- `azurerm_subnet` creates subnets.
- `azurerm_linux_virtual_machine` looks up the subnet, then creates a Linux VM, NIC, static public IP, and NSG. The NSG allows SSH (TCP 22) only from the configured source CIDR.

Each environment calls these shared modules from its own folder:

- `enviroments/dev`
- `enviroments/qa`
- `enviroments/prod`

Environment-specific names and values are in that folder's `terraform.tfvars`.

## Prerequisites

- Terraform and Azure CLI installed.
- Azure CLI authenticated with access to create the resources.
- The Azure Storage account and container for the selected backend already exist, and your identity can access them.

```powershell
az login
az account set --subscription "<subscription-id>"
```

Each environment has its own AzureRM backend and state:

| Environment | Container | State key |
| --- | --- | --- |
| dev | `dev-container` | `dev.terraform.tfstate` |
| qa | `qa-container` | `qa.terraform.tfstate` |
| prod | `prod-container` | `prod.terraform.tfstate` |

The backend resource group is `rg-devops` and the storage account is `storageshailendra`.

## Run an environment

Run Terraform from the environment folder you want to deploy. For example:

```powershell
Set-Location C:\Devops_Insaider\A\vm_code\enviroments\dev
terraform init
terraform plan
terraform apply
terraform output public_ip_addresses
```

Use `enviroments\qa` or `enviroments\prod` instead of `enviroments\dev` for those environments. Review the plan before applying.

## Azure DevOps pipeline

`azure-pipelines.yml` is manual-only. Run it in Azure DevOps and choose `dev`, `qa`, or `prod`. It formats and validates the selected configuration, runs tfsec and TFLint, creates a saved plan, then applies that plan in a deployment stage.

Before running it:

- Install the **Terraform** Azure DevOps extension that provides `TerraformInstaller@1`.
- Create an Azure Resource Manager service connection and replace `REPLACE_WITH_AZURE_SERVICE_CONNECTION` in the YAML with its name. Grant its identity access to deploy resources and Azure Blob data permissions on the state storage account.
- Upload `dev.tfvars`, `qa.tfvars`, and `prod.tfvars` as Azure DevOps Secure Files. Each file must contain the corresponding environment's Terraform variable values. The pipeline copies the selected secure file to `terraform.tfvars` only on the agent.
- Create Azure DevOps environments named `terraform-dev`, `terraform-qa`, and `terraform-prod`. Configure the desired approvals/checks on those environments, especially production.
- Restrict access to pipeline artifacts: the saved Terraform plan can contain sensitive values.

## Configuration notes

- Replace the `admin_password` placeholder in QA and production `terraform.tfvars` before deployment. Use a strong password.
- Protect `terraform.tfvars` and the remote state: both can contain sensitive VM credentials. Do not commit real passwords.
- Set `ssh_source_address_prefix` to your public IP in CIDR form (for example, `x.x.x.x/32`) so SSH is not open to everyone.
- The current environment configuration passes one VM password using `one(values(...))`, so configure one VM per environment.