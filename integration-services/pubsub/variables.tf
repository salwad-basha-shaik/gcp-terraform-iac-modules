variable "project_id" {
  type        = string
  description = "The project ID to manage the Pub/Sub resources."
}

variable "topic" {
  type        = string
  description = "The Pub/Sub topic name."
}

variable "create_topic" {
  type        = bool
  description = "Specify true if you want to create a topic."
  default     = true
}

variable "create_subscriptions" {
  type        = bool
  description = "Specify true if you want to create subscriptions."
  default     = true
}
variable "topic_labels" {
  type        = map(string)
  description = "A map of labels to assign to the Pub/Sub topic."
  default     = {}
}

variable "push_subscriptions" {
  type = list(object({
    name                       = string
    ack_deadline_seconds       = number
    push_endpoint              = string
    x-goog-version             = string
    oidc_service_account_email = string
    audience                   = string
    expiration_policy          = string
    dead_letter_topic          = string
    max_delivery_attempts      = number
    maximum_backoff            = string
    minimum_backoff            = string
    filter                     = string
    labels                     = map(string)    
    }))
  description = "The list of the push subscriptions."
  default     = []
}

variable "pull_subscriptions" {
  type = list(object({
    name                       = string
    ack_deadline_seconds       = number
    max_delivery_attempts      = number
    maximum_backoff            = string
    minimum_backoff            = string
    filter                     = string
    labels                     = map(string)
    enable_message_ordering    = string
    service_account            = string
    enable_exactly_once_delivery = string         
    }))
  description = "The list of the pull subscriptions."
  default     = []
}

variable "bigquery_subscriptions" {
  type        = list(map(string))
  description = "The list of the Bigquery push subscriptions."
  default     = []
}

variable "cloud_storage_subscriptions" {
  type        = list(map(string))
  description = "The list of the Cloud Storage push subscriptions."
  default     = []
}

variable "subscription_labels" {
  type        = map(string)
  description = "A map of labels to assign to every Pub/Sub subscription."
  default     = {}
}

variable "topic_message_retention_duration" {
  type        = string
  description = "The minimum duration in seconds to retain a message after it is published to the topic."
  default     = null
}

variable "message_storage_policy" {
  type        = map(any)
  description = "A map of storage policies. Default - inherit from organization's Resource Location Restriction policy."
  default     = {}
}

variable "topic_kms_key_name" {
  type        = string
  description = "The resource name of the Cloud KMS CryptoKey to be used to protect access to messages published on this topic."
  default     = null
}

variable "grant_token_creator" {
  type        = bool
  description = "Specify true if you want to add token creator role to the default Pub/Sub SA."
  default     = true
}

variable "schema" {
  type = object({
    name       = string
    type       = string
    definition = string
    encoding   = string
  })
  description = "Schema for the topic."
  default     = null
}

variable "labels" {
  description = "Instance network tags for firewall rule targets."
  type        = map(string)
  validation {
    condition = contains(keys(var.labels), "costcenter")  && contains(keys(var.labels), "department") && contains(keys(var.labels), "projectcode") && contains(keys(var.labels), "projectname") && contains(keys(var.labels), "environment") && contains(keys(var.labels), "application") && contains(keys(var.labels), "application-role") && contains(keys(var.labels), "cloud-service-name") && contains(keys(var.labels), "data-classification") && contains(keys(var.labels), "data-owner") && contains(keys(var.labels), "deployment-date") && contains(keys(var.labels), "software-version")
    error_message = "Labels must include  'costcenter', 'department', 'projectname', 'projectcode', 'environment', 'application', 'application-role', 'cloud-service-name', 'data-classification', 'data-owner', 'deployment-date'and 'software-version' ."
  }
}