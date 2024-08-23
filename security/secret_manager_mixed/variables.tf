variable "project_id" {
  description = "(Required) The ID of the project where the secret store will be created."
  type        = string
}

variable "region" {
  description = "(Required) Region of secret manager."
  type        = string
  default     = ""

}


variable "secret_id" {
  description = "(Required) The secret ID."
}

variable "description" {
  description = "(Optional) Description of the secret store."
  type        = string
  default     = null
}

variable "secret_manager_iam" {
  description = "IAM members in {ROLE => [MEMBERS]} format."
  type = map
  default     = null

}

variable "labels" {
  description = "A set of key/value label pairs to assign to the project."
  type        = map(string)
  default     = null
  validation {
    condition = contains(keys(var.labels), "costcenter")  && contains(keys(var.labels), "department") && contains(keys(var.labels), "projectcode") && contains(keys(var.labels), "projectname") && contains(keys(var.labels), "environment") && contains(keys(var.labels), "application") && contains(keys(var.labels), "application-role") && contains(keys(var.labels), "cloud-service-name") && contains(keys(var.labels), "data-classification") && contains(keys(var.labels), "data-owner") && contains(keys(var.labels), "deployment-date") && contains(keys(var.labels), "software-version")
    error_message = "Labels must include  'costcenter', 'department', 'projectname', 'projectcode', 'environment', 'application', 'application-role', 'cloud-service-name', 'data-classification', 'data-owner', 'deployment-date'and 'software-version' ."
  }
}


variable "create_secret_data" {
  description = "Controls if Secret Data is needed or not"
  type        = bool
  default     = false
}

variable "secret_data" {
  description = "Secret Values"
  type        = string
  default     = ""
}