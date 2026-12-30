# Organizational units keyed by path, under one parent: the organisation's root or another OU.
# "Workloads" is a unit under the parent and "Workloads/Production" is a unit inside it.

locals {
  # Each path split into the unit's own name, its parent's path and how deep it sits.
  units = {
    for path, unit in var.organizational_units : path => {
      name   = element(split("/", path), length(split("/", path)) - 1)
      parent = join("/", slice(split("/", path), 0, length(split("/", path)) - 1))
      depth  = length(split("/", path))
      tags   = unit.tags
    }
  }

  # A resource cannot refer to itself, so each level of the tree is a resource block of its own.
  # AWS allows five levels under the root, which is why there are five.
  levels = {
    for depth in range(1, 6) : depth => { for path, unit in local.units : path => unit if unit.depth == depth }
  }

  built = merge(
    aws_organizations_organizational_unit.level_1,
    aws_organizations_organizational_unit.level_2,
    aws_organizations_organizational_unit.level_3,
    aws_organizations_organizational_unit.level_4,
    aws_organizations_organizational_unit.level_5,
  )
}

resource "aws_organizations_organizational_unit" "level_1" {
  for_each = local.levels[1]

  name      = each.value.name
  parent_id = var.parent_id
  tags      = merge(var.tags, each.value.tags)
}

resource "aws_organizations_organizational_unit" "level_2" {
  for_each = local.levels[2]

  name      = each.value.name
  parent_id = aws_organizations_organizational_unit.level_1[each.value.parent].id
  tags      = merge(var.tags, each.value.tags)
}

resource "aws_organizations_organizational_unit" "level_3" {
  for_each = local.levels[3]

  name      = each.value.name
  parent_id = aws_organizations_organizational_unit.level_2[each.value.parent].id
  tags      = merge(var.tags, each.value.tags)
}

resource "aws_organizations_organizational_unit" "level_4" {
  for_each = local.levels[4]

  name      = each.value.name
  parent_id = aws_organizations_organizational_unit.level_3[each.value.parent].id
  tags      = merge(var.tags, each.value.tags)
}

resource "aws_organizations_organizational_unit" "level_5" {
  for_each = local.levels[5]

  name      = each.value.name
  parent_id = aws_organizations_organizational_unit.level_4[each.value.parent].id
  tags      = merge(var.tags, each.value.tags)
}
