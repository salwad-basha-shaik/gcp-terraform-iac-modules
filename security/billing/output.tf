output "notification_channel_names" {
  value = [for channel in google_monitoring_notification_channel.notification_channel : channel.display_name]
}
