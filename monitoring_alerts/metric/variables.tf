
variable "project" {
  description = "The ID of the project in which the resource belongs. If it is not provided, the provider project is used."
  type        = string
  default     = null
}

variable "name" {
  description = "The identifier of this resource."
  type        = string
}

variable "filter" {
  description = "An advanced logs filter (https://cloud.google.com/logging/docs/view/advanced-filters) which is used to match log entries."
  type        = string
}

variable "description" {
  description = "A description of this metric, which is used in documentation. The maximum length of the description is 8000 characters."
  type        = string
  default     = null
}

variable "metric_descriptor" {
  description = "Map containing the metric descriptor associated with the logs-based metric."
  type        = any
  default     = {}
}

