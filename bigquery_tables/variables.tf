variable "platform" {
  description = "Name of the platform to which the project belongs. Used in project naming."
  type        = string
  validation {
    condition     = can(regex("^[a-zA-Z0-9-]+$", var.platform))
    error_message = "Platform name must contain only letters, numbers, and hyphens."
  }
}

variable "environment" {
  description = "Environment for the project (e.g., dev, sit, uat, prod). Used in project naming."
  type        = string
  validation {
    condition     = contains(["dev", "sit", "uat", "prod"], var.environment)
    error_message = "Environment must be one of: dev, sit, uat, prod."
  }
}

variable "labels" {
  description = "Labels must only contain lowercase alphabets, numbers and hyphens. Must include all mandatory labels."
  type        = map(string)
  default     = {}
}

variable "deletion_protection" {
  description = "Whether or not to allow deletion of tables and external tables defined by this module. Can be overriden by table-level deletion_protection configuration."
  type        = bool
  default     = false
}

variable "tables" {
  description = "A list of objects which include table_id, table_name, schema, clustering, time_partitioning, range_partitioning, expiration_time and labels."
  default     = []
  type = list(object({
    table_id                 = string,
    description              = optional(string),
    table_name               = optional(string),
    friendly_name            = optional(string),
    schema                   = string,
    clustering               = optional(list(string), []),
    require_partition_filter = optional(bool),
    time_partitioning = optional(object({
      expiration_ms = string,
      field         = string,
      type          = string,
    }), null),
    range_partitioning = optional(object({
      field = string,
      range = object({
        start    = string,
        end      = string,
        interval = string,
      }),
    }), null),
    expiration_time     = optional(string, null),
    deletion_protection = optional(bool),
    labels              = optional(map(string), {}),
  }))
}

variable "views" {
  description = "A list of objects which include view_id and view query"
  default     = []
  type = list(object({
    view_id        = string,
    description    = optional(string),
    query          = string,
    use_legacy_sql = bool,
    friendly_name  = optional(string),
    labels         = optional(map(string), {}),
  }))
}

variable "materialized_views" {
  description = "A list of objects which includes view_id, view_query, clustering, time_partitioning, range_partitioning, expiration_time and labels"
  default     = []
  type = list(object({
    view_id             = string,
    description         = optional(string),
    query               = string,
    enable_refresh      = bool,
    refresh_interval_ms = string,
    clustering          = optional(list(string), []),
    time_partitioning = optional(object({
      expiration_ms            = string,
      field                    = string,
      type                     = string,
      require_partition_filter = bool,
    }), null),
    range_partitioning = optional(object({
      field = string,
      range = object({
        start    = string,
        end      = string,
        interval = string,
      }),
    }), null),
    expiration_time = optional(string, null),
    max_staleness   = optional(string),
    friendly_name   = optional(string),
    labels          = optional(map(string), {}),
  }))
}

variable "external_tables" {
  description = "A list of objects which include table_id, expiration_time, external_data_configuration, and labels."
  default     = []
  type = list(object({
    table_id              = string,
    description           = optional(string),
    friendly_name         = optional(string),
    autodetect            = bool,
    compression           = string,
    ignore_unknown_values = bool,
    max_bad_records       = number,
    schema                = string,
    source_format         = string,
    source_uris           = list(string),
    csv_options = optional(object({
      quote                 = string,
      allow_jagged_rows     = bool,
      allow_quoted_newlines = bool,
      encoding              = string,
      field_delimiter       = string,
      skip_leading_rows     = number,
    }), null),
    google_sheets_options = optional(object({
      range             = string,
      skip_leading_rows = number,
    }), null),
    hive_partitioning_options = optional(object({
      mode              = string,
      source_uri_prefix = string,
    }), null),
    expiration_time     = optional(string, null),
    max_staleness       = optional(string),
    deletion_protection = optional(bool),
    labels              = optional(map(string), {}),
  }))
}

variable "routines" {
  description = "A list of objects which include routine_id, routine_type, routine_language, definition_body, return_type, routine_description and arguments."
  default     = []
  type = list(object({
    routine_id      = string,
    routine_type    = string,
    language        = string,
    definition_body = string,
    return_type     = string,
    description     = string,
    arguments = optional(list(object({
      name          = string,
      data_type     = string,
      argument_kind = string,
      mode          = string,
    })), []),
  }))
}

variable "iam_bindings" {
  type = list(object({
    table_id = string
    role     = string
    members  = list(string)
  }))
}
