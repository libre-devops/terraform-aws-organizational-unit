locals {
  region = lookup(var.regions, var.loc, "eu-west-2")
}

data "aws_organizations_organization" "current" {}

# Minimal call: one organizational unit under the organisation's root. The environment comes from
# the Terraform workspace (terraform.workspace), not a variable.
module "ou" {
  source = "../../"

  parent_id = data.aws_organizations_organization.current.roots[0].id

  organizational_units = {
    "ou-${var.short}-${terraform.workspace}-min" = {}
  }
}
