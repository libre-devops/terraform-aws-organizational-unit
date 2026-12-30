output "ids" {
  description = "Map of organizational unit path to id."
  value       = module.ou.ids
}

output "organizational_units" {
  description = "Map of organizational unit path to what was built."
  value       = module.ou.organizational_units
}
