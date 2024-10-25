// modules/bq_iam_rolebinding_dataset/variables.tf

variable "dataset_access" {
  description = "List of dataset access configurations including project, dataset_id, roles, and service accounts."
  type = list(object({
    project         = string
    dataset_id     = string
    roles           = list(string)
    service_account = string
  }))
}
