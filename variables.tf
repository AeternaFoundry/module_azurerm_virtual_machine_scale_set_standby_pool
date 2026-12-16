variable "virtual_machine_scale_set_standby_pools" {
  description = <<EOT
Map of virtual_machine_scale_set_standby_pools, attributes below
Required:
    - attached_virtual_machine_scale_set_id
    - location
    - name
    - resource_group_name
    - virtual_machine_state
    - elasticity_profile (block):
        - max_ready_capacity (required)
        - min_ready_capacity (required)
Optional:
    - tags
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    attached_virtual_machine_scale_set_id = string
    location                              = string
    name                                  = string
    resource_group_name                   = string
    virtual_machine_state                 = string
    tags                                  = optional(map(string))
    elasticity_profile = object({
      max_ready_capacity = number
      min_ready_capacity = number
    })
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.virtual_machine_scale_set_standby_pools : (
        can(regex("^[a-zA-Z0-9-]{3,24}$", v.name))
      )
    ])
    error_message = "name must be between 3 and 24 characters in length and may contain only letters, numbers and hyphens (-)."
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_machine_scale_set_standby_pools : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_machine_scale_set_standby_pools : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_machine_scale_set_standby_pools : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_machine_scale_set_standby_pools : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_machine_scale_set_standby_pools : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_machine_scale_set_standby_pools : (
        can(regex("^(/[^/]+/[^/]+)+$", v.attached_virtual_machine_scale_set_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_machine_scale_set_standby_pools : (
        v.elasticity_profile.max_ready_capacity >= 0 && v.elasticity_profile.max_ready_capacity <= 2000
      )
    ])
    error_message = "must be between 0 and 2000"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_machine_scale_set_standby_pools : (
        v.elasticity_profile.min_ready_capacity >= 0 && v.elasticity_profile.min_ready_capacity <= 2000
      )
    ])
    error_message = "must be between 0 and 2000"
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_machine_scale_set_standby_pools : (
        contains(["Deallocated", "Hibernated", "Running"], v.virtual_machine_state)
      )
    ])
    error_message = "must be one of: \"Deallocated\", \"Hibernated\", \"Running\""
  }
  validation {
    condition = alltrue([
      for k, v in var.virtual_machine_scale_set_standby_pools : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 3 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

