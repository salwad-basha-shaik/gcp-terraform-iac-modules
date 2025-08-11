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

variable "replication" {
  type = any
  default = {}
}

variable "iam_bindings" {
  type = list(object({
    role    = string
    members = list(string)
  }))
  default = []
}

variable "rotation" {
  type = object({
    rotation_period    = string
    next_rotation_time = string
  })
  default = null
}