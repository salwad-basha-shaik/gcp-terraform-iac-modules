variable "project_id" {
  description = "The GCP project ID"
<<<<<<< HEAD
  type        = number
=======
  type        = string
>>>>>>> 53fcfe288be7932e74ce9fd0c96ae9bb34d4afdc
}

variable "bindings" {
  description = "IAM bindings in the format [{role = ..., members = [...]}, ...]"
  type = list(object({
    role    = string
    members = list(string)
  }))
}