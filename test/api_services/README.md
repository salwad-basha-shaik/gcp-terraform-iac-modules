# API Services Module Test Configuration

This directory contains test configurations for the API Services module to validate functionality and demonstrate usage patterns.

## Test Structure

This test configuration includes:

1. **Basic Module Testing** - Tests core functionality with standard API services
2. **Extended Module Testing** - Tests additional services (analytics, security, monitoring, AI/ML)
3. **Configuration Validation** - Tests input validation and error handling
4. **Output Testing** - Validates all module outputs

## Quick Start

1. **Set up authentication:**

   ```bash
   gcloud auth application-default login
   ```

2. **Create terraform.tfvars:**

   ```bash
   cp terraform.tfvars.example terraform.tfvars
   # Edit terraform.tfvars with your project ID
   ```

3. **Initialize and plan:**

   ```bash
   terraform init
   terraform plan
   ```

4. **Apply configuration:**
   ```bash
   terraform apply
   ```

## Test Scenarios

### Scenario 1: Basic API Enablement

Tests enabling core GCP services required for most projects:

- Compute Engine
- Cloud Storage
- BigQuery
- Cloud SQL
- Cloud Functions
- Cloud Run
- IAM
- DNS

### Scenario 2: Extended Service Enablement

Tests enabling additional specialized services:

- Analytics (Dataflow, Dataproc, Pub/Sub)
- Security (Secret Manager, Cloud KMS)
- Monitoring (Logging, Monitoring)
- AI/ML (AI Platform, Notebooks)

## Expected Outputs

After successful execution, you should see:

- List of enabled service IDs
- List of enabled service names
- Service enablement summary
- Total count of enabled services

## Validation Tests

### Input Validation Tests

The configuration tests the following validations:

- Project ID format validation
- Service name format validation (must end with .googleapis.com)
- Timeout value validation

### Error Scenarios

To test error handling, try:

1. Invalid project ID format
2. Invalid service name format
3. Non-existent service names

## Cleanup

To remove all enabled services:

```bash
terraform destroy
```

**Note:** Be careful with `disable_on_destroy = true` as it will disable services that other resources might depend on.

## Common Issues and Solutions

### Issue: Permission Denied

**Solution:** Ensure you have the following IAM roles:

- `roles/serviceusage.serviceUsageAdmin`
- `roles/browser` (for the project)

### Issue: Quota Exceeded

**Solution:** Some APIs have quotas. Check Cloud Console for quota limits.

### Issue: Service Already Enabled

**Solution:** This is normal - Terraform will detect and manage existing services.

## Best Practices Demonstrated

1. **Modular Design** - Using the module twice to show reusability
2. **Variable Validation** - Input validation for better error messages
3. **Comprehensive Outputs** - Multiple output formats for different use cases
4. **Timeout Configuration** - Proper timeout settings for API operations
5. **Documentation** - Clear variable descriptions and usage examples
