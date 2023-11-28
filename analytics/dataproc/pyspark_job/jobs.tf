# Reference the Dataproc Cluster name output from the Dataproc Cluster module
module "google_dataproc_cluster" {
  source = "../../../terraform/dataproccluster/pyspark_job/"  # Adjust the path accordingly
}

# Submit an example pyspark job to a dataproc cluster
resource "google_dataproc_job" "pyspark" {
  count        = length(var.pyspark_jobs)
  region       = var.region
  labels       = var.labels
  force_delete = true

  placement {
    cluster_name = module.google_dataproc_cluster.dataproc_cluster_name
  }

  pyspark_config {
    main_python_file_uri = var.pyspark_jobs[count.index].main_python_file_uri
    properties = {
      "spark.logConf" = "true"
    }
  }
}