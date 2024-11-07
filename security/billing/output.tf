output "notification_channel_ids" {
  value = [for key, channel in google_monitoring_notification_channel.notification_channel : channel.id]
}
