# Cloud Function Module Test

This directory contains test configurations for the Cloud Function module to validate different deployment scenarios and configurations.

## Test Scenarios

### 1. HTTP Function with Cloud Storage Source (`http_function_storage`)

- **Purpose**: Test basic HTTP-triggered Cloud Function deployment
- **Source**: Cloud Storage bucket and object
- **Features**:
  - HTTP trigger with public access
  - Basic service configuration
  - IAM invoker permissions
  - Environment variables

### 2. Event-driven Function with Pub/Sub Trigger (`event_function_pubsub`)

- **Purpose**: Test event-driven Cloud Function with Pub/Sub integration
- **Source**: Cloud Storage bucket and object
- **Features**:
  - Pub/Sub event trigger
  - Service account configuration
  - Retry policy configuration
  - Developer IAM permissions

### 3. Function with Cloud Source Repository (`function_repo_source`)

- **Purpose**: Test deployment from Cloud Source Repository
- **Source**: Cloud Source Repository with branch and directory specification
- **Features**:
  - Repository-based source deployment
  - VPC connector integration
  - Internal-only ingress settings
  - Build environment variables

### 4. Function with Secret Manager Integration (`function_with_secrets`)

- **Purpose**: Test Secret Manager integration for sensitive data
- **Source**: Cloud Storage bucket and object
- **Features**:
  - Secret environment variables
  - Secret volumes mounting
  - Comprehensive IAM configuration
  - Service account with secret access

## Prerequisites

Before running these tests, ensure you have:

1. **GCP Project**: A GCP project with the following APIs enabled:

   - Cloud Functions API
   - Cloud Build API
   - Cloud Storage API (for storage source)
   - Cloud Source Repositories API (for repo source)
   - Secret Manager API (for secrets test)
   - Pub/Sub API (for event trigger test)

2. **Service Account**: A service account with appropriate permissions:

   ```bash
   # Create service account
   gcloud iam service-accounts create cloud-function-test-sa \
     --display-name="Cloud Function Test Service Account"

   # Grant necessary roles
   gcloud projects add-iam-policy-binding YOUR_PROJECT_ID \
     --member="serviceAccount:cloud-function-test-sa@YOUR_PROJECT_ID.iam.gserviceaccount.com" \
     --role="roles/cloudsql.client"
   ```

3. **Cloud Storage Bucket**: Bucket containing your function source code:

   ```bash
   # Create bucket
   gsutil mb gs://your-source-bucket

   # Upload function source
   gsutil cp function-source.zip gs://your-source-bucket/
   ```

4. **Pub/Sub Topic** (for event trigger test):
   ```bash
   gcloud pubsub topics create your-topic
   ```

## Usage

1. **Copy and customize variables**:

   ```bash
   cp terraform.tfvars.example terraform.tfvars
   # Edit terraform.tfvars with your specific values
   ```

2. **Initialize Terraform**:

   ```bash
   terraform init
   ```

3. **Plan the deployment**:

   ```bash
   terraform plan
   ```

4. **Apply the configuration**:

   ```bash
   terraform apply
   ```

5. **Test the functions**:

   ```bash
   # Test HTTP functions
   curl "$(terraform output -raw http_function_storage_uri)"

   # Test Pub/Sub trigger
   gcloud pubsub topics publish your-topic --message="test message"
   ```

6. **Clean up**:
   ```bash
   terraform destroy
   ```

## Validation

After deployment, verify:

1. **Function Deployment**: All functions are created and active
2. **IAM Permissions**: Members can invoke/develop functions as configured
3. **Event Triggers**: Pub/Sub messages trigger the event function
4. **Secret Access**: Functions with secrets can access Secret Manager
5. **Networking**: VPC connector functions can access internal resources
6. **Logging**: Function execution logs appear in Cloud Logging

## Troubleshooting

### Common Issues

1. **Permission Denied**:

   - Verify service account has necessary IAM roles
   - Check Cloud Functions API is enabled

2. **Source Not Found**:

   - Ensure source bucket/object exists and is accessible
   - Verify repository and branch names are correct

3. **Secret Access Failed**:

   - Confirm service account has Secret Manager accessor role
   - Verify secret exists and versions are correct

4. **VPC Connector Issues**:
   - Ensure VPC connector exists in the specified region
   - Verify connector has appropriate subnet access

### Debugging

Enable detailed logging:

```bash
export TF_LOG=DEBUG
terraform apply
```

Check function logs:

```bash
gcloud functions logs read FUNCTION_NAME --region=REGION
```

## File Structure

```
test/cloud_function/
├── README.md                    # This file
├── main.tf                      # Test module configurations
├── variables.tf                 # Test input variables
├── outputs.tf                   # Test outputs
└── terraform.tfvars.example     # Example variable values
```
