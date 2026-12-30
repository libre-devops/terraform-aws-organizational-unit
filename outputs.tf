output "arns" {
  description = "Map of organizational unit name to its ARN."
  value       = { for k, v in aws_organizations_organizational_unit.this : k => v.arn }
}

output "ids" {
  description = "Map of organizational unit name to its id. Pass one as parent_id to nest a level deeper, or as a target to attach a policy."
  value       = { for k, v in aws_organizations_organizational_unit.this : k => v.id }
}

output "organizational_units" {
  description = "Map of organizational unit name to what was built. The accounts in a unit are left out: they carry names and email addresses."
  value = {
    for k, v in aws_organizations_organizational_unit.this : k => {
      arn       = v.arn
      id        = v.id
      name      = v.name
      parent_id = v.parent_id
      tags      = v.tags_all
    }
  }
}

output "parent_id" {
  description = "Id of the parent the organizational units are under."
  value       = var.parent_id
}
