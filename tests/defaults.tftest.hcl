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
    condition     = aws_organizations_organizational_unit.this["Workloads"].name == "Workloads" && aws_organizations_organizational_unit.this["Workloads"].parent_id == "r-ab12"
    error_message = "The unit's name should be the map key and its parent should be parent_id."
  }

  assert {
    condition     = output.parent_id == "r-ab12"
    error_message = "The parent_id output should be the parent given."
  }
}

run "several_units_under_another_unit" {
  command = plan

  variables {
    parent_id = "ou-ab12-cdefgh34"
    organizational_units = {
      "Production"     = {}
      "Non production" = {}
    }
  }

  assert {
    condition     = length(aws_organizations_organizational_unit.this) == 2 && alltrue([for unit in aws_organizations_organizational_unit.this : unit.parent_id == "ou-ab12-cdefgh34"])
    error_message = "Every unit of a call should be under the one parent, which may be another unit."
  }
}

run "tags_are_merged" {
  command = plan

  variables {
    tags = { Environment = "Tst", Owner = "platform" }
    organizational_units = {
      "Workloads" = { tags = { Owner = "workloads", Purpose = "Applications" } }
    }
  }

  assert {
    condition     = aws_organizations_organizational_unit.this["Workloads"].tags == tomap({ Environment = "Tst", Owner = "workloads", Purpose = "Applications" })
    error_message = "A unit's own tags should be merged over the module's tags."
  }
}

run "warns_without_units" {
  command = plan

  variables {
    organizational_units = {}
  }

  expect_failures = [check.has_organizational_units]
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

run "refuses_an_empty_name" {
  command = plan

  variables {
    organizational_units = { "" = {} }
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
