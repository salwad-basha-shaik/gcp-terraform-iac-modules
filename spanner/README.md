# Google Cloud Spanner Terraform Module

This Terraform module creates a Google Cloud Spanner instance and databases.

## Features

- Creates a Spanner instance with configurable settings
- Supports multiple databases within the instance
- **Database role creation and management via DDL**
- **Role-based access control with IAM principal grants**
- Optional autoscaling configuration
- Configurable encryption with customer-managed keys
- Flexible timeout settings
- Labels support for resource organization

## Usage

### Basic Example

```hcl
module "spanner" {
  source = "./spanner"

  project_id    = "my-project-id"
  instance_name = "my-spanner-instance"
  config        = "regional-us-central1"
  display_name  = "My Spanner Instance"
  edition       = "STANDARD"
  num_nodes     = 1

  databases = [
    {
      name = "my-database"
    }
  ]

  labels = {
    environment = "production"
    team        = "backend"
  }
}
```

### Example with Database Roles

```hcl
module "spanner_with_roles" {
  source = "./spanner"

  project_id    = "my-project-id"
  instance_name = "my-spanner-with-roles"
  config        = "regional-us-central1"
  display_name  = "Spanner with Database Roles"
  edition       = "STANDARD"
  num_nodes     = 2

  databases = [
    {
      name             = "app-database"
      database_dialect = "GOOGLE_STANDARD_SQL"
      
      # Define database roles
      roles = [
        {
          name = "read_only_user"
          grants = [
            "GRANT SELECT ON TABLE users TO ROLE read_only_user",
            "GRANT SELECT ON TABLE profiles TO ROLE read_only_user"
          ]
        },
        {
          name = "app_user"
          grants = [
            "GRANT SELECT, INSERT, UPDATE ON TABLE users TO ROLE app_user",
            "GRANT SELECT, INSERT, UPDATE, DELETE ON TABLE sessions TO ROLE app_user"
          ]
        }
      ]
      
      # Use IAM bindings for access control
      iam_bindings = [
        {
          role = "roles/spanner.databaseUser"
          members = [
            "user:analyst@example.com",
            "group:readonly-users@example.com",
            "serviceAccount:app-backend@my-project.iam.gserviceaccount.com"
          ]
        }
      ]
    }
  ]
}
```

### Example with Autoscaling and IAM

```hcl
module "spanner_complete" {
  source = "./spanner"

  project_id    = "my-project-id"
  instance_name = "my-complete-instance"
  config        = "regional-us-central1"
  display_name  = "My Complete Spanner Instance"
  edition       = "ENTERPRISE"

  autoscaling_config = {
    max_nodes                              = 10
    min_nodes                              = 1
    max_processing_units                   = 4000
    min_processing_units                   = 1000
    high_priority_cpu_utilization_percent = 65
    storage_utilization_percent           = 95
  }

  instance_iam_bindings = [
    {
      role    = "roles/spanner.databaseAdmin"
      members = ["user:admin@example.com", "group:spanner-admins@example.com"]
    }
  ]

  databases = [
    {
      name                = "my-secure-database"
      database_dialect    = "GOOGLE_STANDARD_SQL"
      deletion_protection = true
      encryption_config = {
        kms_key_name = "projects/my-project/locations/us-central1/keyRings/my-ring/cryptoKeys/my-key"
      }
      iam_bindings = [
        {
          role    = "roles/spanner.databaseReader"
          members = ["user:readonly@example.com"]
        },
        {
          role    = "roles/spanner.databaseUser"
          members = ["serviceAccount:app@my-project.iam.gserviceaccount.com"]
          condition = {
            title      = "Time-based access"
            expression = "request.time < timestamp('2025-12-31T23:59:59Z')"
          }
        }
      ]
    }
  ]

  labels = {
    environment = "production"
    team        = "backend"
  }
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| project_id | The GCP project ID | `string` | n/a | yes |
| instance_name | The name of the Spanner instance | `string` | n/a | yes |
| config | The config of the Spanner instance (e.g., regional-us-central1) | `string` | n/a | yes |
| display_name | The display name of the Spanner instance | `string` | n/a | yes |
| edition | The edition of the Spanner instance (STANDARD, ENTERPRISE, ENTERPRISE_PLUS) | `string` | `"STANDARD"` | no |
| num_nodes | The number of nodes allocated to this instance | `number` | `null` | no |
| processing_units | The number of processing units allocated to this instance | `number` | `null` | no |
| labels | Labels to apply to the Spanner instance | `map(string)` | `{}` | no |
| autoscaling_config | Autoscaling configuration for the Spanner instance | `object` | `null` | no |
| force_destroy | When deleting a spanner instance, this boolean option will delete all backups | `bool` | `false` | no |
| databases | List of databases to create in the Spanner instance (with roles, role grants, and IAM bindings) | `list(object)` | `[]` | no |
| instance_iam_bindings | IAM bindings for the Spanner instance | `list(object)` | `[]` | no |
| timeout_create | Timeout for creating resources | `string` | `"20m"` | no |
| timeout_update | Timeout for updating resources | `string` | `"20m"` | no |
| timeout_delete | Timeout for deleting resources | `string` | `"20m"` | no |

## Outputs

| Name | Description |
|------|-------------|
| instance_id | The ID of the Spanner instance |
| instance_name | The name of the Spanner instance |
| instance_state | The current state of the Spanner instance |
| instance_config | The config of the Spanner instance |
| database_ids | The IDs of the created Spanner databases |
| database_names | The names of the created Spanner databases |
| database_states | The states of the created Spanner databases |
| instance_effective_labels | All labels (key/value pairs) present on the instance |
| instance_terraform_labels | The combination of labels configured directly on the resource and default labels |

## Database Roles

This module supports creating and managing database roles via DDL statements. Database roles provide fine-grained access control within Spanner databases.

### Role Configuration Structure

```yaml
databases:
  - name: "my-database"
    # Define database roles
    roles:
      - name: "role_name"           # Name of the database role
        grants:                     # List of GRANT statements for this role
          - "GRANT SELECT ON TABLE users TO ROLE role_name"
          - "GRANT INSERT ON TABLE logs TO ROLE role_name"
    
    # Use IAM bindings for access control (not role_grants)
    iam_bindings:
      - role: "roles/spanner.databaseUser"  # Google Cloud IAM role
        members:                            # IAM principals
          - "user:user@example.com"
          - "serviceAccount:service@project.iam.gserviceaccount.com"
          - "group:team@example.com"
```

### Role Types and Examples

**Read-Only Role:**
```yaml
roles:
  - name: "reader"
    grants: []  # Add table grants after tables are created
```

**Application User Role:**
```yaml
roles:
  - name: "app_user"
    grants: []  # Add specific table grants after schema creation
```

**Admin Role:**
```yaml
roles:
  - name: "admin"
    grants: []  # Add comprehensive grants after all tables exist
```

### Important Notes

- **Database roles** (created via DDL) are different from **IAM roles** (Google Cloud permissions)
- Database roles control table-level permissions within the database
- IAM roles control access to Spanner resources (instance, database)
- **Database roles CANNOT be directly granted to external IAM principals via DDL**
- **Use IAM bindings for access control**, not database role grants to external users
- Database roles are internal to Spanner and must be granted to users via SQL (after authentication)
- **Table grants should only be added after tables exist** - you cannot grant permissions on non-existent tables
- **Create roles first without grants, then add table permissions later** via separate DDL operations
- Use specific table names in GRANT statements - `ALL TABLES` syntax has limitations
- Role creation uses DDL statements, so changes may require database recreation in some cases

### Recommended Workflow

1. **Initial Setup**: Create database with roles (no table grants) + IAM bindings
```yaml
databases:
  - name: "my-database"
    roles:
      - name: "app_user"
        grants: []  # Empty grants initially
    iam_bindings:
      - role: "roles/spanner.databaseUser"
        members: ["user:developer@example.com"]
```

2. **After Schema Creation**: Add table-specific grants via separate DDL
```sql
-- Run these after creating tables
GRANT SELECT, INSERT, UPDATE ON TABLE users TO ROLE app_user;
GRANT SELECT ON TABLE profiles TO ROLE app_user;
```

3. **In Application**: Grant database roles to authenticated users
```sql
-- In your application, after user authentication
GRANT ROLE app_user TO SESSION USER;
```

### How Database Roles Work in Spanner

**Database roles in Spanner work differently from traditional database systems:**

1. **Creation**: Database roles are created via DDL (`CREATE ROLE role_name`)
2. **Permissions**: Roles are granted table/column permissions (`GRANT SELECT ON TABLE...`)
3. **Assignment**: Roles are granted to **session users**, not external IAM principals
4. **Access Control**: Use Google Cloud IAM for external access control

**Typical Flow:**
```sql
-- 1. Create role (done by module)
CREATE ROLE app_user;

-- 2. Grant permissions to role (done after tables exist)
GRANT SELECT, INSERT ON TABLE users TO ROLE app_user;

-- 3. In application session (done by application code)
GRANT ROLE app_user TO SESSION USER;
```

**Key Point**: Database roles are granted to the current session user, not to external Google accounts. The external accounts get access via IAM roles (`roles/spanner.databaseUser`), and then your application logic grants database roles to the session.

### Adding Table Permissions After Database Creation

Once your database and tables are created, you can add table-specific permissions to roles:

**Via gcloud CLI:**
```bash
gcloud spanner databases ddl update my-database \
  --instance=my-instance \
  --ddl='GRANT SELECT ON TABLE users TO ROLE app_user'
```

**Via Terraform (separate resource):**
```hcl
resource "google_spanner_database" "schema_update" {
  instance = google_spanner_instance.main.name
  name     = "my-database"
  
  ddl = [
    "GRANT SELECT, INSERT, UPDATE ON TABLE users TO ROLE app_user",
    "GRANT SELECT ON TABLE profiles TO ROLE read_only_user"
  ]
  
  depends_on = [
    google_spanner_database.databases,
    # your table creation resources
  ]
}
```

**Via Spanner Studio:**
1. Navigate to your database in Spanner Studio
2. Run DDL statements in the query editor:
```sql
GRANT SELECT ON TABLE users TO ROLE app_user;
GRANT INSERT, UPDATE ON TABLE sessions TO ROLE app_user;
```

## Notes

- You must specify either `num_nodes` or `processing_units`, but not both
- When using autoscaling, you can specify either node-based or processing unit-based limits
- Autoscaling mutual exclusivity: Do NOT mix `min_nodes`/`max_nodes` with `min_processing_units`/`max_processing_units` in the same `autoscaling_config`. Choose one strategy.
- Database deletion protection is enabled by default
- The module supports customer-managed encryption keys (CMEK) for databases
- **Database roles are created via DDL statements and provide fine-grained access control**
- **Role grants connect database roles to IAM principals (users, service accounts, groups)**
- IAM bindings can be set at both instance and database levels
- Database dialect defaults to `GOOGLE_STANDARD_SQL` but can be set to `POSTGRESQL`
- All timeouts default to 20 minutes but can be customized
- Conditional IAM bindings are supported with CEL expressions

## Requirements

- Terraform >= 0.13
- Google Provider >= 4.0
- Appropriate GCP permissions for Spanner resources

## License

This module is licensed under the MIT License.

## IAM behavior in this module

This module applies IAM using authoritative policy resources:

- Instance: `google_spanner_instance_iam_policy`
- Database: `google_spanner_database_iam_policy`

Authoritative means the full policy on the target resource is managed by Terraform. Any bindings not specified in inputs will be removed from that resource. To preserve existing bindings, include them in the module inputs:

- `instance_iam_bindings` for the instance
- `databases[*].iam_bindings` for each database

If you prefer additive behavior (don’t overwrite other bindings), consider switching to `google_spanner_instance_iam_binding` and `google_spanner_database_iam_binding` resources.