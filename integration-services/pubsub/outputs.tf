output "topic" {
  value       = length(google_pubsub_topic.topic) > 0 ? google_pubsub_topic.topic[0].name : ""
  description = "The name of the Pub/Sub topic"
}

output "subscription_names" {
  value = concat(
    values({ for k, v in google_pubsub_subscription.push_subscriptions : k => v.name }),
    values({ for k, v in google_pubsub_subscription.pull_subscriptions : k => v.name }),
  )

  description = "The name list of Pub/Sub subscriptions"
}