output "arns" {
  description = "Map of organizational unit path to its ARN."
  value       = { for path, unit in local.built : path => unit.arn }
}

output "ids" {
  description = "Map of organizational unit path to its id: the target of a policy, or the parent of an account."
  value       = { for path, unit in local.built : path => unit.id }
}

output "organizational_units" {
  description = "Map of organizational unit path to what was built. The accounts in a unit are left out: they carry names and email addresses."
  value = {
    for path, unit in local.built : path => {
      arn       = unit.arn
      id        = unit.id
      name      = unit.name
      parent_id = unit.parent_id
      tags      = unit.tags_all
    }
  }
}

output "parent_id" {
  description = "Id of the parent the top level of organizational units is under."
  value       = var.parent_id
}
