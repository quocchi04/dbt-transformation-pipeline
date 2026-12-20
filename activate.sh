#!/bin/bash

# Activate Python virtual environment
source venv/bin/activate

# Load environment variables
set -a
source .env
set +a

echo "dbt environment activated"