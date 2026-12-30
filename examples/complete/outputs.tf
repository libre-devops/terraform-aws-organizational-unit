output "environment_ids" {
  description = "Map of name to id for the units inside the first one."
  value       = module.ou_environments.ids
}

output "ids" {
  description = "Map of organizational unit name to id."
  value       = module.ou.ids
}

output "organizational_units" {
  description = "Map of organizational unit name to what was built."
  value       = module.ou.organizational_units
}
