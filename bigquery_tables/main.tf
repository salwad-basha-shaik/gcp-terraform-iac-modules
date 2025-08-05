module "common" {
  source      = "../common/"
  platform    = var.platform
  environment = var.environment
  labels      = var.labels
}

locals {
  tables             = { for table in var.tables : table["table_id"] => table }
  views              = { for view in var.views : view["view_id"] => view }
  materialized_views = { for mat_view in var.materialized_views : mat_view["view_id"] => mat_view }
  external_tables    = { for external_table in var.external_tables : external_table["table_id"] => external_table }
  routines           = { for routine in var.routines : routine["routine_id"] => routine }
}

resource "google_bigquery_table" "table" {
  for_each                 = local.tables
  dataset_id               = google_bigquery_dataset.dataset.dataset_id
  friendly_name            = lookup(each.value, "table_name", each.key)
  table_id                 = each.key
  description              = lookup(each.value, "description", "")
  labels                   = merge(module.common.labels, lookup(each.value, "labels", {}))
  schema                   = each.value["schema"]
  clustering               = lookup(each.value, "clustering", [])
  expiration_time          = coalesce(each.value["expiration_time"], 0)
  project                  = module.common.project_id
  deletion_protection      = coalesce(each.value["deletion_protection"], var.deletion_protection)
  require_partition_filter = lookup(each.value, "require_partition_filter", false)

  dynamic "time_partitioning" {
    for_each = lookup(each.value, "time_partitioning", null) != null ? [each.value["time_partitioning"]] : []
    content {
      type          = time_partitioning.value["type"]
      expiration_ms = coalesce(time_partitioning.value["expiration_ms"], 0)
      field         = time_partitioning.value["field"]
    }
  }

  dynamic "range_partitioning" {
    for_each = try(each.value["range_partitioning"] != null, false) ? [each.value["range_partitioning"]] : []
    content {
      field = range_partitioning.value["field"]
      range {
        start    = range_partitioning.value["range"].start
        end      = range_partitioning.value["range"].end
        interval = range_partitioning.value["range"].interval
      }
    }
  }

  lifecycle {
    ignore_changes = [
      encryption_configuration
    ]
  }
}

resource "google_bigquery_table" "view" {
  for_each            = local.views
  dataset_id          = google_bigquery_dataset.dataset.dataset_id
  friendly_name       = lookup(each.value, "friendly_name", each.key)
  table_id            = each.key
  description         = lookup(each.value, "description", "")
  labels              = merge(module.common.labels, lookup(each.value, "labels", {}))
  project             = module.common.project_id
  deletion_protection = false

  view {
    query          = each.value["query"]
    use_legacy_sql = each.value["use_legacy_sql"]
  }

  lifecycle {
    ignore_changes = [
      encryption_configuration
    ]
  }
}

resource "google_bigquery_table" "materialized_view" {
  for_each                 = local.materialized_views
  dataset_id               = google_bigquery_dataset.dataset.dataset_id
  friendly_name            = lookup(each.value, "friendly_name", each.key)
  table_id                 = each.key
  description              = lookup(each.value, "description", "")
  labels                   = merge(module.common.labels, lookup(each.value, "labels", {}))
  clustering               = lookup(each.value, "clustering", [])
  expiration_time          = try(each.value["expiration_time"] != null, false) ? each.value["expiration_time"] : 0
  max_staleness            = lookup(each.value, "max_staleness", null)
  project                  = module.common.project_id
  deletion_protection      = false
  require_partition_filter = lookup(each.value, "require_partition_filter", false)

  dynamic "time_partitioning" {
    for_each = try(each.value["time_partitioning"] != null, false) ? [each.value["time_partitioning"]] : []
    content {
      type          = time_partitioning.value["type"]
      expiration_ms = try(time_partitioning.value["expiration_ms"] != null, false) ? time_partitioning.value["expiration_ms"] : 0
      field         = time_partitioning.value["field"]
    }
  }

  dynamic "range_partitioning" {
    for_each = try(each.value["range_partitioning"] != null, false) ? [each.value["range_partitioning"]] : []
    content {
      field = range_partitioning.value["field"]
      range {
        start    = range_partitioning.value["range"].start
        end      = range_partitioning.value["range"].end
        interval = range_partitioning.value["range"].interval
      }
    }
  }

  materialized_view {
    query               = each.value["query"]
    enable_refresh      = each.value["enable_refresh"]
    refresh_interval_ms = each.value["refresh_interval_ms"]
  }

  lifecycle {
    ignore_changes = [
      encryption_configuration
    ]
  }
}

resource "google_bigquery_table" "external_table" {
  for_each            = local.external_tables
  dataset_id          = google_bigquery_dataset.dataset.dataset_id
  friendly_name       = lookup(each.value, "friendly_name", each.key)
  table_id            = each.key
  description         = lookup(each.value, "description", "")
  labels              = merge(module.common.labels, lookup(each.value, "labels", {}))
  expiration_time     = try(each.value["expiration_time"] != null, false) ? each.value["expiration_time"] : 0
  max_staleness       = lookup(each.value, "max_staleness", null)
  project             = module.common.project_id
  deletion_protection = coalesce(lookup(each.value, "deletion_protection", null), var.deletion_protection)

  external_data_configuration {
    autodetect            = each.value["autodetect"]
    compression           = each.value["compression"]
    ignore_unknown_values = each.value["ignore_unknown_values"]
    max_bad_records       = each.value["max_bad_records"]
    schema                = each.value["schema"]
    source_format         = each.value["source_format"]
    source_uris           = each.value["source_uris"]

    dynamic "csv_options" {
      for_each = lookup(each.value, "csv_options", null) != null ? [each.value["csv_options"]] : []
      content {
        quote                 = csv_options.value["quote"]
        allow_jagged_rows     = csv_options.value["allow_jagged_rows"]
        allow_quoted_newlines = csv_options.value["allow_quoted_newlines"]
        encoding              = csv_options.value["encoding"]
        field_delimiter       = csv_options.value["field_delimiter"]
        skip_leading_rows     = csv_options.value["skip_leading_rows"]
      }
    }

    dynamic "google_sheets_options" {
      for_each = lookup(each.value, "google_sheets_options", null) != null ? [each.value["google_sheets_options"]] : []
      content {
        range             = google_sheets_options.value["range"]
        skip_leading_rows = google_sheets_options.value["skip_leading_rows"]
      }
    }

    dynamic "hive_partitioning_options" {
      for_each = lookup(each.value, "hive_partitioning_options", null) != null ? [each.value["hive_partitioning_options"]] : []
      content {
        mode              = hive_partitioning_options.value["mode"]
        source_uri_prefix = hive_partitioning_options.value["source_uri_prefix"]
      }
    }
  }

  lifecycle {
    ignore_changes = [
      encryption_configuration
    ]
  }
}

resource "google_bigquery_routine" "routine" {
  for_each        = local.routines
  dataset_id      = google_bigquery_dataset.dataset.dataset_id
  routine_id      = each.key
  description     = each.value["description"]
  routine_type    = each.value["routine_type"]
  language        = each.value["language"]
  definition_body = each.value["definition_body"]
  project         = module.common.project_id

  dynamic "arguments" {
    for_each = try(each.value["arguments"] != null, false) ? each.value["arguments"] : []
    content {
      name          = arguments.value["name"]
      data_type     = arguments.value["data_type"]
      mode          = arguments.value["mode"]
      argument_kind = arguments.value["argument_kind"]
    }
  }

  return_type = each.value["return_type"]
}

resource "google_bigquery_table_iam_binding" "table_iam_binding" {
  for_each = {
    for binding in var.iam_bindings : "${binding.table_id}|${binding.role}" => binding
  }
  table_id   = each.value.table_id
  dataset_id = google_bigquery_dataset.dataset.dataset_id
  role       = each.value.role
  members    = each.value.members
}
