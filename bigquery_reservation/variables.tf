variable "bq_assignees" {
  description = "List of assignees for BigQuery assignment"
  type        = list(string)

  validation {
    condition     = length(var.bq_assignees) > 0
    error_message = "At least one assignee must be provided."
  }
}

variable "reservation_id" {
  description = "ID of the BigQuery reservation"
  type        = string
  validation {
    condition     = length(var.reservation_id) > 0
    error_message = "Reservation ID cannot be empty."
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

variable "project_id" {
  description = "GCP Project ID"
  type        = string
  validation {
    condition     = length(var.project_id) > 0
    error_message = "Project ID cannot be empty."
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

variable "slot_capacity" {
  description = "Slot capacity for the reservation"
  type        = number

  validation {
    condition     = var.slot_capacity >= 10
    error_message = "Slot capacity must be at least 100."
  }
}

variable "max_slots" {
  description = "Maximum number of slots allowed for autoscaling in BigQuery reservation"
  type        = number

  validation {
    condition     = var.max_slots >= 50 
    error_message = "max_slots must be greater than 50 "
  }
}

variable "ignore_idle_slots" {
  description = "Whether to ignore idle slots in the BigQuery reservation"
  type        = bool
  default     = true

  validation {
    condition     = var.ignore_idle_slots == true || var.ignore_idle_slots == false
    error_message = "ignore_idle_slots must be either true or false."
  }
}

variable "concurrency" {
  description = "Concurrency level for BigQuery reservation. Set to 0 to disable concurrency control."
  type        = number
  default     = 0
}


variable "job_type" {
  description = "Job type for the BigQuery assignment (e.g. QUERY)"
  type        = string

  validation {
    condition     = contains(["QUERY", "PIPELINE", "ML_EXTERNAL"], var.job_type)
    error_message = "Job type must be one of: QUERY, PIPELINE, ML_EXTERNAL."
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

variable "capacity_commitment_id" {
  description = "capacity_commitment_id"
  type = string
}

variable "renewal_plan" {
  description = "Renewal Plan e.g. None, Annual, 3 Year"
  type = string
}