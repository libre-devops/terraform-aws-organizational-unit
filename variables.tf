variable "organizational_units" {
  description = <<-EOT
    Organizational units (OUs) to create under parent_id, keyed by name. A name is 1 to 128
    characters and is unique under its parent.

    An OU holds accounts and other OUs, and a policy attached to it applies to everything below it.
    AWS allows five levels of OUs under the root. For a deeper level, call the module again with
    parent_id = module.<this call>.ids["<name>"].

    tags are added to the module's tags.
  EOT
  type = map(object({
    tags = optional(map(string), {})
  }))
  default  = {}
  nullable = false

  validation {
    condition     = alltrue([for name in keys(var.organizational_units) : length(name) >= 1 && length(name) <= 128])
    error_message = "An organizational unit's name must be 1 to 128 characters."
  }
}

variable "parent_id" {
  description = "Id of the parent of every OU in this call: the organisation's root (r-...) or another OU (ou-...)."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^(r-[0-9a-z]{4,32}|ou-[0-9a-z]{4,32}-[0-9a-z]{8,32})$", var.parent_id))
    error_message = "parent_id must be the id of a root (r-...) or of an organizational unit (ou-...), not an ARN or an account id."
  }
}

variable "tags" {
  description = "Tags to apply to every organizational unit."
  type        = map(string)
  default     = {}
  nullable    = false
}
