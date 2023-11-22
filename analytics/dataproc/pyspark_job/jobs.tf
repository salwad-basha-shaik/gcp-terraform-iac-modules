# Submit an example pyspark job to a dataproc cluster
resource "google_dataproc_job" "pyspark" {
  count        = length(var.pyspark_jobs)
  region       = var.region
  force_delete = true
  placement {
    cluster_name = google_dataproc_cluster.mycluster.name
  }

  pyspark_config {
    main_python_file_uri = var.pyspark_jobs[count.index].main_python_file_uri
    properties = {
      "spark.logConf" = "true"
    }
  }
}