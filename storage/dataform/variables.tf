variable "gh_secret_id" {
  type        = string
  description = "Secret ID to connect GitHub"
  default     = "gh_auth_secret_id"
}
#
#variable "secret_region" {
#  description = "(Required) Region of secret manager."
#  type        = string
#}

variable "project_id" {
  description = "(Required) The ID of the project where the secret store will be created."
  type        = string
}

#variable "secret_data" {
#  type        = string
#  description = "Secret data to connect GitHub"
#}

variable "dataform_repository_name" {
  type        = string
  description = "The dataform_repository_name to be created"
}

variable "remote_git_repository_url" {
  type        = string
  description = "remote_git_repository_url to be connected with dataform repo"
}

variable "remote_git_repository_branch" {
  type        = string
  description = "Gitrepo Default branch"
}




variable "release_config_name" {
  type        = string
  description = "Dataform release config name"
}

variable "dataform_repository_branch" {
  type        = string
  description = "Dataform release config branch"
}

variable "default_database" {
  type        = string
  description = "default_database of release config"
}

variable "default_schema" {
  type        = string
  description = "default_schema of release config"
}

variable "assertion_schema" {
  type        = string
  description = "assertion_schema of release config"
}

variable "workflow_name" {
  type        = string
  description = "workflow_name of config"
}


