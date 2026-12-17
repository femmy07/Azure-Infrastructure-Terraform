# Azure Infrastructure Terraform

**Barry Akintade · Infrastructure architecture lab · v1.0.0-rc.1**

This lab separates management and workload traffic in Azure. It starts with a network and makes compute and storage explicit choices. The design lets a reviewer inspect the address plan and run tests before giving Terraform access to a subscription.

![Default address plan and optional resources](docs/architecture.png)

## Design decisions

| Component | Default | Rationale and limit |
| --- | --- | --- |
| Resource group | zelab-lab-rg in UK South | Dedicated lab boundary. Never place unrelated resources here. |
| Virtual network | 10.42.0.0/16 | One input yields adjacent /24 subnets. Check for overlap with existing networks before connecting them. |
| Management subnet | 10.42.0.0/24 | Empty. Its NSG denies inbound traffic. No jump host or VPN is deployed. |
| Workload subnet | 10.42.1.0/24 | Allows TCP 22 only from management and denies other inbound traffic. Default outbound access is off on both subnets. No NAT or outbound firewall is included. |
| Optional VM | Off | Ubuntu 24.04, Standard_B2s, standard LRS OS disk, private NIC and SSH key only. The image uses latest. Pin a tested image version for reproducible builds. |
| Optional storage | Off | Standard LRS, TLS 1.2 minimum, public network and shared key access disabled. No private endpoint, DNS integration or data role is provided. |

The network is deliberately isolated. The SSH rule permits a future management host to initiate a connection. It does not provide a route from your laptop. Plan an approved management and patching path before operating a VM. Storage is an isolation example and has no data path from the VM.

## Offline checks

Use Terraform 1.11.4 for parity with the supplied workflow. Run from the repository root in PowerShell. The following checks need no Azure credentials.

```powershell
terraform fmt -check -recursive
terraform -chdir=modules/addressing validate
terraform -chdir=modules/addressing test
./tests/Check-Inputs.ps1
```

The next checks download the pinned AzureRM 4.73.0 provider and use a mock for plan tests. They do not apply changes.

```powershell
terraform init -backend=false -lockfile=readonly
terraform validate
terraform test
```

Check the GitHub Actions run before deployment. The local build environment could not start the provider socket. The provider-based checks and live deployment remain unverified. See [release notes](docs/RELEASE.md).

## Sandbox deployment

Use a fresh working copy and a dedicated, authorised Azure subscription. Install Azure CLI and Terraform. Confirm Microsoft.Network is registered, plus Microsoft.Compute and Microsoft.Storage for the relevant options. Provider registration is disabled in this project. Use an identity authorised to create and remove the lab resources. Check region, quota, policy and cost before planning.

```powershell
az login
az account list --output table
$sub = Read-Host 'Sandbox subscription GUID'
az account set --subscription $sub
az account show --query '{Name:name,Id:id,Tenant:tenantId}' --output table
(Get-Content terraform.tfvars.example -Raw).Replace('REPLACE-WITH-YOUR-SANDBOX-SUBSCRIPTION-GUID',$sub) | Set-Content terraform.tfvars
terraform init
terraform validate
terraform plan -out=review.tfplan
terraform show review.tfplan
```

Stop on any error. Inspect the subscription, resource group, CIDRs and NSG rules. A fresh default plan should propose 11 resources, including two subnet associations and three rules. Expect no VM, public IP or storage account. Stop if unrelated deletions or replacements appear. Apply only after reviewing the saved plan.

```powershell
terraform apply review.tfplan
terraform output
terraform plan -detailed-exitcode
```

After a successful deployment, a repeat plan should return exit code 0. A return of 2 indicates changes and 1 indicates an error. Review effective network settings in Azure. Confirm both subnet associations and lack of public IPs. Record sanitised evidence only.

### Optional resources

Set storage_enabled to true to add an isolated storage account. The name uses the prefix and a subscription hash. Choose a unique prefix before first deployment. To add the VM, set vm_enabled to true and supply a valid OpenSSH RSA public key of at least 2048 bits in ssh_public_key. Input validation checks format only. Never supply private key material. Re-plan and review each change. Turning a flag off after deployment proposes deletion. Back up any data first.

## Cost and teardown

No fixed cost is promised. VM runtime, disks, stored data and traffic can incur charges. Review the [Azure pricing calculator](https://azure.microsoft.com/pricing/calculator/) and set a budget alert. Stopping a VM does not remove its disk. Keep state and plan files private and out of Git. This lab uses local state. Use a protected remote backend with locking for team work.

In the same directory and subscription, confirm there is no data to preserve and no unrelated resource in the group. Review the destroy plan before the final command.

```powershell
terraform plan -destroy -out=remove.tfplan
terraform show remove.tfplan
# Only after verifying every proposed deletion
terraform apply remove.tfplan
terraform state list
az group exists --name zelab-lab-rg
```

Adjust the group name if the prefix changed. Expect an empty state list and false for group existence. Confirm removal in Azure before disposing of local state.

## References

[Terraform mock providers](https://developer.hashicorp.com/terraform/language/tests/mocking) · [Azure outbound access](https://learn.microsoft.com/azure/virtual-network/ip-services/default-outbound-access) · [Storage network controls](https://learn.microsoft.com/azure/storage/common/storage-network-security-set-default-access)
