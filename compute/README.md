# GCP Compute Engine - Single VM (Flat Terraform Configuration)

This Terraform configuration provisions a single Google Compute Engine (GCE) virtual machine instance with customizable settings like machine type, boot disk, networking, labels, and tags — all in a flat structure (no module).

---

## 📦 Features

- Provisions one GCE virtual machine
- Configurable boot disk (image, size, type)
- Custom network/subnetwork support
- External IP assignment
- Labels and tags supported for organization and firewall rules

---

## 🚀 Usage

```hcl
terraform init
terraform plan -var-file="terraform.tfvars"
terraform apply -var-file="terraform.tfvars"
```

---

## 📥 Input Variables

| Name                | Type           | Description                           | Required |
| ------------------- | -------------- | ------------------------------------- | -------- |
| `project_id`        | `string`       | GCP Project ID                        | ✅       |
| `region`            | `string`       | Region (e.g. `asia-southeast1`)       | ✅       |
| `zone`              | `string`       | Zone (e.g. `asia-southeast1-b`)       | ✅       |
| `instance_type`     | `string`       | Machine type (e.g. `e2-medium`)       | ✅       |
| `boot_image`        | `string`       | Image (e.g. `debian-cloud/debian-11`) | ✅       |
| `boot_disk_size_gb` | `number`       | Size of boot disk in GB               | ✅       |
| `boot_disk_type`    | `string`       | Disk type (e.g. `pd-balanced`)        | ✅       |
| `network`           | `string`       | Network name (e.g. `default`)         | ✅       |
| `subnetwork`        | `string`       | Subnetwork name                       | ✅       |
| `application`       | `string`       | Application name (used in naming)     | ✅       |
| `environment`       | `string`       | Environment tag (e.g. `dev`, `prod`)  | ✅       |
| `labels`            | `map(string)`  | Labels to apply to the VM             | ❌       |
| `tags`              | `list(string)` | Network tags for firewall rules       | ❌       |

---

## 📤 Outputs

| Name            | Description                         |
| --------------- | ----------------------------------- |
| `instance_name` | Name of the VM instance             |
| `instance_ip`   | External (NAT) IP address of the VM |

```hcl
output "instance_name" {
  value       = google_compute_instance.vm_instance.name
  description = "Name of the VM instance"
}

output "instance_ip" {
  value       = google_compute_instance.vm_instance.network_interface[0].access_config[0].nat_ip
  description = "External IP of the VM"
}
```

---

## 🛠 Requirements

- Terraform ≥ 1.0
- Google Provider ≥ 4.0

---

## ✅ Example `terraform.tfvars`

```hcl
project_id         = "your-gcp-project-id"
region             = "asia-southeast1"
zone               = "asia-southeast1-b"
instance_type      = "e2-medium"
boot_image         = "debian-cloud/debian-11"
boot_disk_size_gb  = 30
boot_disk_type     = "pd-balanced"
network            = "default"
subnetwork         = "default"
application        = "web"
environment        = "dev"

labels = {
  team        = "infra"
  environment = "dev"
}

tags = ["http-server", "https-server"]
```

---

## 📚 License

MIT — feel free to copy, use, and adapt this setup.
