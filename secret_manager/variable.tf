variable "secret_id" {
  type = string
}

variable "project_id" {
  type = string
}

variable "labels" {
  type = map(string)
  default = {}
}

variable "replication" {
  type = any
}

variable "iam_bindings" {
  type = list(object({
    role    = string
    members = list(string)
  }))
  default = []
}