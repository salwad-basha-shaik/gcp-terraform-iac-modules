variable "services_to_enable" {
  type = map(string)
  default = {
    service1 = "service1.googleapis.com"
    service2 = "service2.googleapis.com"
    # Add more services as needed
  }
}