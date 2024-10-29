variable "project_dataset_list" {
  type = list(object({
    project       = string
    project_id    = string
    dataset_ids   = list(string)
    role          = string
    iam_members   = list(string)
  }))
}