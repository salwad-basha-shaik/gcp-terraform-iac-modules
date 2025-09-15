variable "capacity_commitment_id" {
  description = "Capacity commitment id"
  type = string
}

variable "project_id" {
  description = "GCP Project ID"
  type        = string
  validation {
    condition     = length(var.project_id) > 0
    error_message = "Project ID cannot be empty."
  }
}

variable "location" {
  description = "Location of the BigQuery reservation"
  type        = string

  validation {
    condition     = contains(["US", "EU", "asia-northeast1", "us-central1"], var.location)
    error_message = "Location must be one of the supported regions: US, EU, asia-northeast1, us-central1."
  }
}

variable "commitment_plan" {
  description = "Slot commitment plan (e.g., MONTHLY, ANNUAL, THREE_YEAR, FLEX_FLAT_RATE)"
  type        = string

  validation {
    condition     = contains(["FLEX", "MONTHLY", "ANNUAL", "THREE_YEAR", "FLEX_FLAT_RATE"], var.commitment_plan)
    error_message = "Commitment plan must be one of: FLEX, MONTHLY, ANNUAL, THREE_YEAR, FLEX_FLAT_RATE."
  }
}

variable "slot_commitment_count" {
  description = "Number of slots to commit"
  type        = number

  validation {
    condition     = var.slot_commitment_count > 0
    error_message = "Slot commitment count must be greater than 0."
  }
}

variable "edition" {
  description = "BigQuery reservation edition (e.g., STANDARD, ENTERPRISE, ENTERPRISE_PLUS)"
  type        = string

  validation {
    condition     = contains(["STANDARD", "ENTERPRISE"], var.edition)
    error_message = "Edition must be either STANDARD or ENTERPRISE or ENTERPRISE_PLUS."
  }
}

variable "edition" {
  description = "BigQuery reservation edition (e.g., STANDARD, ENTERPRISE, ENTERPRISE_PLUS)"
  type        = string

  validation {
    condition     = contains(["STANDARD", "ENTERPRISE"], var.edition)
    error_message = "Edition must be either STANDARD or ENTERPRISE or ENTERPRISE_PLUS."
  } 
}

variable "renewal_plan" {
  description = "Renewal Plan e.g. None, Annual, 3 Year"
  type = string
}