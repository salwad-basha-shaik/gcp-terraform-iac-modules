variable "labels" {
  description = "Labels to validate"
  type        = map(string)
}

variable "labels_yaml_path" {
  description = "Relative path to the common labels.yaml"
  type        = string
  default     = "../../common/labels.yaml"
}