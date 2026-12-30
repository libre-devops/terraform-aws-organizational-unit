variable "organizational_units" {
  description = <<-EOT
    Organizational units (OUs) to create under parent_id, keyed by path. A path is the names from
    the top down with a slash between them:

      "Workloads"                 an OU under parent_id
      "Workloads/Production"      an OU inside it

    Every OU is listed, parents included, so that each can have tags of its own: a path whose
    parent is missing is refused. A name is 1 to 128 characters, is unique under its parent and
    cannot hold a slash here. AWS allows five levels of OUs under the root, so a path has five
    names at most.

    An OU holds accounts and other OUs, and a policy attached to it applies to everything below it.

    tags are added to the module's tags.
  EOT
  type = map(object({
    tags = optional(map(string), {})
  }))
  default  = {}
  nullable = false

  validation {
    condition     = alltrue(flatten([for path in keys(var.organizational_units) : [for name in split("/", path) : length(name) >= 1 && length(name) <= 128]]))
    error_message = "Each name in a path must be 1 to 128 characters: no empty path, and no slash at the start, at the end or twice in a row."
  }

  validation {
    condition     = alltrue([for path in keys(var.organizational_units) : length(split("/", path)) <= 5])
    error_message = "A path has five names at most: AWS allows five levels of organizational units under the root."
  }

  validation {
    condition = alltrue([
      for path in keys(var.organizational_units) :
      length(split("/", path)) == 1 || contains(keys(var.organizational_units), join("/", slice(split("/", path), 0, length(split("/", path)) - 1)))
    ])
    error_message = "A path's parent is missing. List every organizational unit, parents included: \"Workloads/Production\" needs \"Workloads\" as well."
  }
}

variable "parent_id" {
  description = "Id of the parent of the top level of OUs: the organisation's root (r-...) or another OU (ou-...). Under another OU there is less room: the five levels count from the root."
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
