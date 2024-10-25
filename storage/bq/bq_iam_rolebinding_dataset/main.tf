# In your module (e.g., bq_iam_rolebinding_dataset/main.tf)

locals {
  # Flatten IAM bindings and add unique index for uniqueness
  dataset_iam_bindings = flatten([
    for dataset_id in var.dataset_ids : [
      for idx, iam_member in var.iam_members : {
        dataset_id = dataset_id
        role       = iam_member.role
        member     = iam_member.member
        unique_key = "${dataset_id}-${iam_member.role}-${iam_member.member}-${idx}" # Unique key
      }
    ]
  ])
}

# Resource to create IAM bindings
resource "google_bigquery_dataset_iam_member" "bigquery_dataset_iam_additive" {
  for_each = {
    for binding in local.dataset_iam_bindings : binding.unique_key => binding
  }

  # Assuming var.project is a single value (project ID)
  project    = var.project  # Ensure this is correctly set to a single project ID
  dataset_id = each.value.dataset_id
  role       = each.value.role
  member     = each.value.member
}

# Variable Definitions
variable "project" {
  description = "Project to add the IAM policies/bindings"
  type        = string  # Ensure this is a single project ID
}

variable "iam_members" {
  description = "The list of IAM members to grant permissions on the BQ Datasets."
  type = list(object({
    role   = string
    member = string
  }))
  default = []
}

variable "dataset_ids" {
  description = "Unique ID for the dataset being provisioned."
  type        = list(string)
}

# Optional Outputs for verification
output "iam_bindings" {
  value = google_bigquery_dataset_iam_member.bigquery_dataset_iam_additive
}
