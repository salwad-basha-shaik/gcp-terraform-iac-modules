// Additional Variables for PySpark Jobs
variable "pyspark_jobs" {
  type = list(object({
    main_python_file_uri = string
  }))
}

variable "region" {
  description = "Google Cloud Region"
  type        = string
}

variable "cluster_name" {
  description = "Dataproc Cluster Name"
  type        = string
}

variable "labels" {
  description = "A set of key/value label pairs to assign to the project."
  type        = object({
    costcenter   = string
    department   = string
    projectname  = string
    projectcode  = string
    environment  = string
    application  = string
    application-role = string
    cloud-service-name = string
    data-classification = string
    data-owner  = string
    deployment-date = string
    software-version = string
    owner = string
  })
  validation {
    condition = contains(keys(var.labels), "costcenter")  && contains(keys(var.labels), "department") && contains(keys(var.labels), "projectcode") && contains(keys(var.labels), "projectname") && contains(keys(var.labels), "environment") && contains(keys(var.labels), "application") && contains(keys(var.labels), "application-role") && contains(keys(var.labels), "cloud-service-name") && contains(keys(var.labels), "data-classification") && contains(keys(var.labels), "data-owner") && contains(keys(var.labels), "deployment-date") && contains(keys(var.labels), "software-version") && contains(keys(var.labels), "owner")
    error_message = "Labels must include  'costcenter', 'department', 'projectname', 'projectcode', 'environment', 'application', 'application-role', 'cloud-service-name', 'data-classification', 'data-owner', 'deployment-date'and 'software-version' ."
  }
}