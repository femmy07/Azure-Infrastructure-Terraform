# Publish from Windows

Start with the extracted files in a fresh directory. Never publish a directory that contains actual subscription details, plans, credentials or state. Check the proposed file list before committing.

## GitHub Desktop

1. Sign in to GitHub Desktop. Choose File → New repository. Name it Azure-Infrastructure-Terraform. Choose a new local folder. Leave README, licence and Git ignore templates unselected.
2. Copy the extracted contents into that repository folder. Include .github/workflows/checks.yml, .gitignore and .terraform.lock.hcl. The README.md and main.tf files must be at the repository root.
3. Review Changes. Exclude .terraform, actual terraform.tfvars, state, keys and saved plans. Commit to main with the summary “Add Azure networking lab and optional workload resources”.
4. Choose Publish repository under femmy07. Clear Keep this code private only after checking the contents. Confirm the repository URL and open Actions → Terraform checks.
5. Wait for the full workflow to pass and inspect the results. If checks fail, correct the source and repeat. No Azure secrets are needed for these checks.

## Release

Use the GitHub release form with the tag v1.0.0-rc.1 on main. Mark it as a pre-release and use docs/RELEASE.md as the starting text. Update the validation statement with the actual workflow results. Publish v1.0.0 only after a controlled sandbox deployment, successful no-change plan and verified teardown. Test optional features before describing them as verified.

## Portfolio

Suggested description — Modular Terraform lab for Azure virtual networks, subnet isolation, optional Linux compute and Azure Storage with offline address tests.

Suggested topics — azure, terraform, azurerm, infrastructure-as-code, cloud-architecture, virtual-network, network-security-groups.

Pin the repository after the checks pass. Keep the Microsoft 365 toolkit as the first project. Add a profile link only after confirming the new repository is publicly accessible.
