# Organizational units keyed by name, all under one parent: the organisation's root or another OU.
# Call the module again with one of its ids as parent_id to nest a level deeper.
resource "aws_organizations_organizational_unit" "this" {
  for_each = var.organizational_units

  name      = each.key
  parent_id = var.parent_id
  tags      = merge(var.tags, each.value.tags)
}
