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
  description = "Instance network tags for firewall rule targets."
  type        = map(string)
}

variable "immutable_tags" {
  description = "Whether to make tags immutable or not"
  type        = bool
  default     = false
}
