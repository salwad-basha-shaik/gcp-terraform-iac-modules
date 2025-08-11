variable "secret_id" {
  type = string
}

variable "project_id" {
  type = string
}

variable "labels" {
  type    = map(string)
  default = {}
}
variable "iam_bindings" {
  type = list(object({
    role    = string
    members = list(string)
  }))
  default = []
}
variable "rotation_period" {
  type    = string
  default = null
}
variable "next_rotation_time" {
  type    = string
  default = null
}
variable "pubsub_topics" {
  type    = list(string)
  default = []
}