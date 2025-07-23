variable "labels" {
  description = "Labels to validate"
  type        = map(string)
}

variable "labels_yaml_path" {
  description = "Relative path to the common labels.yaml"
  type        = string
  default     = "../common/labels.yaml"
}

variable "project_name" {
  description = "Project name to validate"
  type        = string
  default     = ""
}

variable "required_project_prefix" {
  description = "Required prefix for project name"
  type        = string
  default     = "helix"
}