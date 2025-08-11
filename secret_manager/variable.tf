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

variable "rotation" {
  type = object({
    rotation_period    = string
    next_rotation_time = string
  })
  default = null
}

variable "pubsub_topics" {
  type    = list(string)
  default = []
}

variable "expiration" {
  type = object({
    expire_time = string
  })
  default = null
}

variable "delayed_destroy" {
  type = object({
    duration = string
  })
  default = null
}

# For tags/annotations, you can pass them as labels if needed