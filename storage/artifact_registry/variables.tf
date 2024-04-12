variable "project_id" {
  description = "The GCP project ID where Artifact Registry will be created."
}

variable "location" {
  description = "A list of specific zones where Artifact Registry will be created (e.g., ['us-central1-a', 'us-central1-b'])."
}

variable "repository_name" {
  description = "The name of the Artifact Registry repository."
}

variable "repository_format" {
  description = "The format of the repository (e.g., DOCKER, MAVEN)."
  }

variable "repository_mode" {
  description = "The mode of the repository (STANDARD, REMOTE, VIRTUAL)."
}

variable "repository_description" {
  description = "A description of the Artifact Registry repository."
}

variable "kms_key_name" {
  description = "The name of the KMS key to use for encryption."
  default     = null
}

variable "labels" {
  description = "A set of key/value label pairs to assign to the Artifact Registry repository."
  type        = map(string)
  default     = null
  validation {
    condition = contains(keys(var.labels), "costcenter")  && contains(keys(var.labels), "department") && contains(keys(var.labels), "projectcode") && contains(keys(var.labels), "projectname") && contains(keys(var.labels), "environment") && contains(keys(var.labels), "application") && contains(keys(var.labels), "application-role") && contains(keys(var.labels), "cloud-service-name") && contains(keys(var.labels), "data-classification") && contains(keys(var.labels), "data-owner") && contains(keys(var.labels), "deployment-date") && contains(keys(var.labels), "software-version") && contains(keys(var.labels), "product") && contains(keys(var.labels), "product_line")
    error_message = "Labels must include  'costcenter', 'department', 'projectname', 'projectcode', 'environment', 'application', 'application-role', 'cloud-service-name', 'data-classification', 'data-owner', 'deployment-date', 'software-version', 'product' and 'product_line' ."
  }
}

variable "immutable_tags" {
  description = "Whether to make tags immutable or not"
  type        = bool
  default     = false
}
