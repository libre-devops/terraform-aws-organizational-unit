# Plan-time tests for the module. The aws provider is mocked, so no credentials and no cloud calls
# are needed:
#   terraform init -backend=false && terraform test

mock_provider "aws" {}

variables {
  parent_id = "r-ab12"
  organizational_units = {
    "Workloads" = {}
  }
}

run "one_unit_under_the_parent" {
  command = plan

  assert {
    condition     = aws_organizations_organizational_unit.level_1["Workloads"].name == "Workloads" && aws_organizations_organizational_unit.level_1["Workloads"].parent_id == "r-ab12"
    error_message = "The unit's name should be the path and its parent should be parent_id."
  }

  assert {
    condition     = length(aws_organizations_organizational_unit.level_2) + length(aws_organizations_organizational_unit.level_3) + length(aws_organizations_organizational_unit.level_4) + length(aws_organizations_organizational_unit.level_5) == 0
    error_message = "A path of one name should build nothing below the top level."
  }

  assert {
    condition     = output.parent_id == "r-ab12"
    error_message = "The parent_id output should be the parent given."
  }
}

run "a_tree_five_levels_deep" {
  command = apply

  # The mocked provider makes up ids that its own check on parent_id refuses, so each level gets
  # an id in the real format. One id for a level is enough to show which level a parent comes from.
  override_resource {
    target = aws_organizations_organizational_unit.level_1
    values = { id = "ou-ab12-level001" }
  }

  override_resource {
    target = aws_organizations_organizational_unit.level_2
    values = { id = "ou-ab12-level002" }
  }

  override_resource {
    target = aws_organizations_organizational_unit.level_3
    values = { id = "ou-ab12-level003" }
  }

  override_resource {
    target = aws_organizations_organizational_unit.level_4
    values = { id = "ou-ab12-level004" }
  }

  override_resource {
    target = aws_organizations_organizational_unit.level_5
    values = { id = "ou-ab12-level005" }
  }

  variables {
    parent_id = "ou-ab12-cdefgh34"
    organizational_units = {
      "Workloads"                              = {}
      "Workloads/Production"                   = {}
      "Workloads/Non production"               = {}
      "Workloads/Production/Payments"          = {}
      "Workloads/Production/Payments/Cards"    = {}
      "Workloads/Production/Payments/Cards/EU" = {}
      "Security"                               = {}
    }
  }

  assert {
    condition     = toset(keys(aws_organizations_organizational_unit.level_1)) == toset(["Workloads", "Security"]) && alltrue([for unit in aws_organizations_organizational_unit.level_1 : unit.parent_id == "ou-ab12-cdefgh34"])
    error_message = "Paths of one name should be the top level, under parent_id."
  }

  assert {
    condition     = toset(keys(aws_organizations_organizational_unit.level_2)) == toset(["Workloads/Production", "Workloads/Non production"]) && alltrue([for unit in aws_organizations_organizational_unit.level_2 : unit.parent_id == "ou-ab12-level001"])
    error_message = "Paths of two names should be the second level, under a unit of the top level."
  }

  assert {
    condition     = aws_organizations_organizational_unit.level_2["Workloads/Non production"].name == "Non production" && local.units["Workloads/Non production"].parent == "Workloads"
    error_message = "A unit's name should be the last name of its path, and its parent the path before it."
  }

  assert {
    condition     = aws_organizations_organizational_unit.level_3["Workloads/Production/Payments"].parent_id == "ou-ab12-level002" && local.units["Workloads/Production/Payments"].parent == "Workloads/Production"
    error_message = "A third level unit should be under its second level parent."
  }

  assert {
    condition     = aws_organizations_organizational_unit.level_4["Workloads/Production/Payments/Cards"].parent_id == "ou-ab12-level003" && local.units["Workloads/Production/Payments/Cards"].parent == "Workloads/Production/Payments"
    error_message = "A fourth level unit should be under its third level parent."
  }

  assert {
    condition     = aws_organizations_organizational_unit.level_5["Workloads/Production/Payments/Cards/EU"].parent_id == "ou-ab12-level004" && aws_organizations_organizational_unit.level_5["Workloads/Production/Payments/Cards/EU"].name == "EU"
    error_message = "A fifth level unit should be under its fourth level parent."
  }

  assert {
    condition     = length(output.ids) == 7 && output.ids["Workloads/Production/Payments/Cards/EU"] == "ou-ab12-level005" && output.ids["Security"] == "ou-ab12-level001"
    error_message = "The ids output should hold every unit of every level, by path."
  }

  assert {
    condition     = toset(keys(output.arns)) == toset(keys(output.ids)) && toset(keys(output.organizational_units)) == toset(keys(output.ids))
    error_message = "Every output map should have the same paths."
  }

  assert {
    condition     = output.organizational_units["Workloads/Production"].name == "Production" && output.organizational_units["Workloads/Production"].parent_id == output.ids["Workloads"]
    error_message = "The organizational_units output should give each unit's name and parent id."
  }
}

run "tags_are_merged_at_every_level" {
  command = plan

  variables {
    tags = { Environment = "Tst", Owner = "platform" }
    organizational_units = {
      "Workloads"            = { tags = { Owner = "workloads", Purpose = "Applications" } }
      "Workloads/Production" = { tags = { Environment = "Prd" } }
    }
  }

  assert {
    condition     = aws_organizations_organizational_unit.level_1["Workloads"].tags == tomap({ Environment = "Tst", Owner = "workloads", Purpose = "Applications" })
    error_message = "A unit's own tags should be merged over the module's tags."
  }

  assert {
    condition     = aws_organizations_organizational_unit.level_2["Workloads/Production"].tags == tomap({ Environment = "Prd", Owner = "platform" })
    error_message = "A unit below the top level should get the module's tags and its own, not its parent's."
  }
}

run "warns_without_units" {
  command = plan

  variables {
    organizational_units = {}
  }

  expect_failures = [check.has_organizational_units]
}

run "refuses_a_path_whose_parent_is_missing" {
  command = plan

  variables {
    organizational_units = {
      "Workloads/Production" = {}
    }
  }

  expect_failures = [var.organizational_units]
}

run "refuses_a_path_whose_grandparent_is_missing" {
  command = plan

  variables {
    organizational_units = {
      "Workloads/Production"          = {}
      "Workloads/Production/Payments" = {}
    }
  }

  expect_failures = [var.organizational_units]
}

run "refuses_six_levels" {
  command = plan

  variables {
    organizational_units = {
      "A"           = {}
      "A/B"         = {}
      "A/B/C"       = {}
      "A/B/C/D"     = {}
      "A/B/C/D/E"   = {}
      "A/B/C/D/E/F" = {}
    }
  }

  expect_failures = [var.organizational_units]
}

run "refuses_a_name_that_is_too_long" {
  command = plan

  variables {
    organizational_units = {
      "${join("", [for i in range(13) : "0123456789"])}" = {}
    }
  }

  expect_failures = [var.organizational_units]
}

run "refuses_an_empty_path" {
  command = plan

  variables {
    organizational_units = { "" = {} }
  }

  expect_failures = [var.organizational_units]
}

run "refuses_a_slash_at_the_end" {
  command = plan

  variables {
    organizational_units = {
      "Workloads"  = {}
      "Workloads/" = {}
    }
  }

  expect_failures = [var.organizational_units]
}

run "refuses_an_account_id_as_parent" {
  command = plan

  variables {
    parent_id = "111122223333"
  }

  expect_failures = [var.parent_id]
}

run "refuses_an_arn_as_parent" {
  command = plan

  variables {
    parent_id = "arn:aws:organizations::111122223333:root/o-ab12cd34ef/r-ab12"
  }

  expect_failures = [var.parent_id]
}
