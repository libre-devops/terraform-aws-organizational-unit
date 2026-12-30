<!--
  Keep the title and badges OUTSIDE the centered <div>: the Terraform Registry's markdown renderer
  does not parse markdown inside an HTML block, so a # heading or [![badge]] in the div renders as
  literal text on the registry. Only the logo (HTML) goes in the div.
-->
<div align="center">
  <a href="https://libredevops.org">
    <picture>
      <source media="(prefers-color-scheme: dark)" srcset="https://libredevops.org/assets/libre-devops-white.png">
      <img alt="Libre DevOps" src="https://libredevops.org/assets/libre-devops-black.png" width="300">
    </picture>
  </a>
</div>

# Terraform AWS Organizational Unit

AWS Organizations organizational units keyed by name, under the root or under another unit.

[![CI](https://github.com/libre-devops/terraform-aws-organizational-unit/actions/workflows/ci.yml/badge.svg)](https://github.com/libre-devops/terraform-aws-organizational-unit/actions/workflows/ci.yml)
[![Release](https://img.shields.io/github/v/release/libre-devops/terraform-aws-organizational-unit?sort=semver&label=release)](https://github.com/libre-devops/terraform-aws-organizational-unit/releases/latest)
[![Terraform Registry](https://img.shields.io/badge/registry-libre--devops-7B42BC?logo=terraform&logoColor=white)](https://registry.terraform.io/namespaces/libre-devops)
[![License](https://img.shields.io/github/license/libre-devops/terraform-aws-organizational-unit)](./LICENSE)

---

## Overview

An organizational unit (OU) groups the accounts of an organisation. An account sits in one OU or
in the root, and a policy attached to an OU applies to every account and OU below it, which is what
OUs are for.

One call makes the OUs of one parent. `parent_id` is the organisation's root or another OU, and the
key of the `organizational_units` map is the OU's name. To nest a level deeper, call the module again
with an id of the first call:

| Output | Use |
|--------|-----|
| `ids["<name>"]` | `parent_id` of the next level down, or the target of a policy |
| `arns`, `organizational_units`, `parent_id` | the OUs themselves |

AWS allows five levels of OUs under the root, and a name is unique under its parent. An OU with
accounts or other OUs in it cannot be deleted: move them out first. OUs cost nothing.

The account that runs this must be the organisation's management account.

## Azure equivalent

| Azure | AWS | Notes |
|-------|-----|-------|
| Azure management groups | AWS Organizations organizational units | Both nest under one root and pass policy down. Management groups go six levels deep below the root group, OUs five. |
| Azure subscription | AWS account | Not in this module. A subscription sits in one management group as an account sits in one OU. |
| Azure Policy assigned to a management group | Service control policy attached to an OU | Not in this module. See [terraform-aws-organizations-policy](https://github.com/libre-devops/terraform-aws-organizations-policy). |
| Microsoft Entra tenant (the root management group) | AWS Organizations organisation and its root | Not in this module. See [terraform-aws-organization](https://github.com/libre-devops/terraform-aws-organization). |

## Usage

```hcl
module "ou" {
  source  = "libre-devops/organizational-unit/aws"
  version = "~> 6.0"

  parent_id = module.organization.root_id
  tags      = module.tags.tags

  organizational_units = {
    "Workloads" = {}
    "Security"  = {}
  }
}

# A level deeper: the parent is an OU of the first call.
module "ou_workloads" {
  source  = "libre-devops/organizational-unit/aws"
  version = "~> 6.0"

  parent_id = module.ou.ids["Workloads"]
  tags      = module.tags.tags

  organizational_units = {
    "Production"     = {}
    "Non production" = {}
  }
}
```

In an organisation that exists already, the root's id comes from a data source:

```hcl
data "aws_organizations_organization" "current" {}

module "ou" {
  source  = "libre-devops/organizational-unit/aws"
  version = "~> 6.0"

  parent_id = data.aws_organizations_organization.current.roots[0].id

  organizational_units = {
    "Workloads" = {}
  }
}
```

## Examples

- [`examples/minimal`](./examples/minimal) - one OU under the root.
- [`examples/complete`](./examples/complete) - an OU under the root with two more inside it, and
  tags.

## Developing

Local work needs **PowerShell 7+** and **[`just`](https://github.com/casey/just)**, because the recipes
wrap the [LibreDevOpsHelpers](https://www.powershellgallery.com/packages/LibreDevOpsHelpers)
PowerShell module (the same engine the `libre-devops/terraform-aws` action runs in CI). Install
just with `brew install just`, or `uv tool add rust-just` then `uv run just <recipe>`.

Run `just` to list recipes: `just update-ldo-pwsh` (install or force-update LibreDevOpsHelpers from
PSGallery), `just validate`, `just scan` (Trivy only), `just pwsh-analyze` (PSScriptAnalyzer only),
`just schema-coverage` (every provider argument and block exposed; needs uv), `just plan`,
`just apply`, `just destroy`, `just e2e`, `just test`, and `just docs` (the plan/apply/destroy
recipes mirror the action; `just e2e` applies an example then always destroys it, defaulting to
`minimal`, so nothing is left running). Releasing is also `just`:
`just increment-release [patch|minor|major]` bumps, tags, and publishes a GitHub release, and the
Terraform Registry picks up the tag.

## Security scan exceptions

This module is scanned with [Trivy](https://github.com/aquasecurity/trivy); HIGH and CRITICAL
findings fail the build. Any waiver is a deliberate, reviewed decision, never a way to quiet a
finding that should be fixed. Waivers live in [`.trivyignore.yaml`](./.trivyignore.yaml) (the
machine-applied source of truth, passed to Trivy with `--ignorefile`) and are mirrored in the table
below so the reason is auditable.

| Trivy ID | Resource | Finding | Justification |
|----------|----------|---------|---------------|
| _None_   |          |         |               |

To add an exception: add an entry to `.trivyignore.yaml` (`id`, optional `paths` to scope it, and a
`statement` recording why), then add a matching row here. Both the file and this table are reviewed
in the pull request.

## Reference

The Requirements, Providers, Inputs, Outputs, and Resources below are generated by `terraform-docs`.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.17.0, < 2.0.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 6.0.0, < 7.0.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_aws"></a> [aws](#provider\_aws) | >= 6.0.0, < 7.0.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [aws_organizations_organizational_unit.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/organizations_organizational_unit) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_organizational_units"></a> [organizational\_units](#input\_organizational\_units) | Organizational units (OUs) to create under parent\_id, keyed by name. A name is 1 to 128<br/>characters and is unique under its parent.<br/><br/>An OU holds accounts and other OUs, and a policy attached to it applies to everything below it.<br/>AWS allows five levels of OUs under the root. For a deeper level, call the module again with<br/>parent\_id = module.<this call>.ids["<name>"].<br/><br/>tags are added to the module's tags. | <pre>map(object({<br/>    tags = optional(map(string), {})<br/>  }))</pre> | `{}` | no |
| <a name="input_parent_id"></a> [parent\_id](#input\_parent\_id) | Id of the parent of every OU in this call: the organisation's root (r-...) or another OU (ou-...). | `string` | n/a | yes |
| <a name="input_tags"></a> [tags](#input\_tags) | Tags to apply to every organizational unit. | `map(string)` | `{}` | no |

## Outputs

| Name | Description |
| ---- | ----------- |
| <a name="output_arns"></a> [arns](#output\_arns) | Map of organizational unit name to its ARN. |
| <a name="output_ids"></a> [ids](#output\_ids) | Map of organizational unit name to its id. Pass one as parent\_id to nest a level deeper, or as a target to attach a policy. |
| <a name="output_organizational_units"></a> [organizational\_units](#output\_organizational\_units) | Map of organizational unit name to what was built. The accounts in a unit are left out: they carry names and email addresses. |
| <a name="output_parent_id"></a> [parent\_id](#output\_parent\_id) | Id of the parent the organizational units are under. |
<!-- END_TF_DOCS -->
