# check blocks run after every plan and apply and emit a warning (without blocking) when an
# invariant is violated. They are the place to enforce module-wide consistency.

# The module does nothing without at least one organizational unit.
check "has_organizational_units" {
  assert {
    condition     = length(var.organizational_units) > 0
    error_message = "No organizational_units were supplied, so this module creates nothing."
  }
}
