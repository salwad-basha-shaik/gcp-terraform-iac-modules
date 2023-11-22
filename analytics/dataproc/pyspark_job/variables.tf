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