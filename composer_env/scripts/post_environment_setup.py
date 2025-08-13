import sys
import argparse
import requests
import subprocess
import sys

import google.auth
import google.auth.transport.requests

def validate_non_empty(value, name):
    if not value or not value.strip():
        print(f"ERROR: {name} must not be empty.")
        sys.exit(1)

def set_airflow_variable(api_url, key, value, token):
    print(f"Setting Airflow variable {key}")
    url = f"{api_url}/api/v1/variables"
    headers = {
        "Authorization": f"Bearer {token}",
        "Content-Type": "application/json"
    }
    payload = {"key": key, "value": value}
    resp = requests.post(url, json=payload, headers=headers)
    if resp.status_code not in (200, 201, 409):  # 409 if already exists
        print(f"Failed to set variable {key}: {resp.status_code} {resp.text}")
        sys.exit(1)

def set_airflow_pool(api_url, name, slots, description, token):
    print(f"Setting Airflow pool {name}")
    url = f"{api_url}/api/v1/pools"
    headers = {
        "Authorization": f"Bearer {token}",
        "Content-Type": "application/json"
    }
    payload = {"name": name, "slots": int(slots), "description": description}
    resp = requests.post(url, json=payload, headers=headers)
    if resp.status_code not in (200, 201, 409):  # 409 if already exists
        print(f"Failed to set pool {name}: {resp.status_code} {resp.text}")
        sys.exit(1)

def get_gcp_token():
    # Use google-auth if available, else fallback to gcloud
    try:
        credentials, _ = google.auth.default(scopes=["https://www.googleapis.com/auth/cloud-platform"])
        credentials.refresh(google.auth.transport.requests.Request())
        return credentials.token
    except Exception:
        out = subprocess.check_output(["gcloud", "auth", "print-access-token"])
        return out.decode().strip()

if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Create Airflow variables and pools using Airflow REST API.")
    parser.add_argument("-u", "--airflow_uri", required=True)
    args = parser.parse_args()

    airflow_uri = args.airflow_uri

    validate_non_empty(airflow_uri, "airflow_uri")

    api_url = airflow_uri
    token = get_gcp_token()

    # Define Airflow variables and pools
    variables = {
        "ORCHESTRATION_FRAMEWORK_BATCH_HOLDS": "[]"
    }
    pools = {
        "orchestrator_adhoc_table_pool": 20
    }

    # Set variables
    for key, value in variables.items():
        validate_non_empty(key, "Variable key")
        set_airflow_variable(api_url, key, value, token)

    # Set pools
    for key, slots in pools.items():
        validate_non_empty(key, "Pool name")
        if not isinstance(slots, int) or slots <= 0:
            print(f"ERROR: Pool slots for {key} must be a positive integer.")
            sys.exit(1)
        set_airflow_pool(api_url, key, slots, f"Pool for {key} tasks", token)

    print("Airflow variables and pool set successfully via Airflow API.")