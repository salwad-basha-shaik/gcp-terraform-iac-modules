variable "secret_id" {
  type = string
}
variable "project_id" {
  type = string
}
variable "labels" {
  type = map(string)
}
variable "replication" {
  type = any
}
variable "iam_bindings" {
  type = list(object({
    role    = string
    members = list(string)
  }))
}
variable "rotation" {
  type = object({
    rotation_period    = string
    next_rotation_time = string
  })
  default = null
}