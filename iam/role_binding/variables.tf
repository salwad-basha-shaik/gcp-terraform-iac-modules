variable "role_binding" {
  description = "List of role bindings"
  type        = map(object({
    role_name = string
    members   = list(string)
  }))
}

#variable "project_id" {
#  description = "Google Cloud project ID"
#}
