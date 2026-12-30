locals {
  region = lookup(var.regions, var.loc, "eu-west-2")

  ou_name = "ou-${var.short}-${terraform.workspace}-001"
}

data "aws_organizations_organization" "current" {}

module "tags" {
  source  = "libre-devops/tags/aws"
  version = "~> 6.0"

  environment = "prd"
  cost_centre = "1888/67"
  owner       = "platform@example.com"

  deployed_branch = var.deployed_branch
  deployed_repo   = var.deployed_repo

  additional_tags = {
    Application = "terraform-aws-organizational-unit"
    ManagedBy   = "Terraform"
  }
}

# Complete call: one unit under the organisation's root with two more inside it, in one call. Every
# unit is listed by its path, and gets the module's tags plus its own.
module "ou" {
  source = "../../"

  parent_id = data.aws_organizations_organization.current.roots[0].id
  tags      = module.tags.tags

  organizational_units = {
    (local.ou_name)                   = { tags = { Purpose = "Workloads" } }
    "${local.ou_name}/Production"     = { tags = { Environment = "Prd" } }
    "${local.ou_name}/Non production" = { tags = { Environment = "Dev" } }
  }
}
