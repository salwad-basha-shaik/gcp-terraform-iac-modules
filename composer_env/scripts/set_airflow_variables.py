import subprocess
import argparse

# Define Airflow variables to set
variables = {
    "ORCHESTRATION_FRAMEWORK_BATCH_HOLDS": "[]"
}

# Define pool configuration
pools = {
    "orchestrator_adhoc_table_pool": "20"
}

# Composer environment details
parser = argparse.ArgumentParser(description="This Script creates variables and pools in Airflow post Composer deployment.")
parser.add_argument("-n", "--composer_env_name", required=True)
parser.add_argument("-r", "--region", required=True)

args = parser.parse_args()
composer_env_name = args.composer_env_name
region = args.region

# Set each Airflow variable using gcloud CLI
for key, value in variables.items():
    cmd = [
        "gcloud", "composer", "environments", "run", composer_env_name,
        "--location", region,
        "variables", "--", "set", key, value
    ]
    subprocess.run(cmd, check=True)

# Create a pool in Airflow using gcloud CLI
for key, value in pools.items():
    pool_cmd = [
        "gcloud", "composer", "environments", "run", composer_env_name,
        "--location", region,
        "pools", "--", "set", key, value, f"Pool for {key} tasks"
    ]
    subprocess.run(pool_cmd, check=True)

print("Airflow variables and pool set successfully.")