variable "project_list" {
  description = "List of projects and their details"
  type        = list(object({
    project      = string
    project_id   = string
    dataset_ids  = list(string)
    role         = string
    iam_members  = list(string)
  }))
}