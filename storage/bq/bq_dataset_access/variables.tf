variable "project" {
  description = "Project to add the IAM policies/bindings"
  type        = string
}

variable "dataset_id" {
  description = "Unique ID for the dataset being provisioned."
  type        = string
}

# Format: list(objects)
# domain: A domain to grant access to.
# group_by_email: An email address of a Google Group to grant access to.
# user_by_email:  An email address of a user to grant access to.
# special_group: A special group to grant access to.

variable "access" {
  description = "Map of access configurations for BigQuery dataset"
  type = map(object({
    role           = string
    domain         = optional(string)
    group_by_email = optional(string)
    user_by_email  = optional(string)
    special_group  = optional(string)
  }))
}
}
