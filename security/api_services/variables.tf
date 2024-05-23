variable "services_to_enable" {
  type = map(string)
}

variable "project_id" {
  description = "Project where the dataset and table are created"
  type        = string
}
