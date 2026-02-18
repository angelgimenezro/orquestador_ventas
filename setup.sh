#!/bin/bash

# Project Setup Script for Dropshipping Ecosystem

echo "Starting project structure setup..."

# Define base directories
DIRS=(
  "config/nginx"
  "config/php"
  "config/n8n"
  "data/mariadb"
  "data/redis"
  "data/wordpress"
  "data/n8n"
  "data/postgres"
  "data/uptime-kuma"
  "scripts"
  "workflows"
)

# Create directories
for dir in "${DIRS[@]}"; do
  if [ ! -d "$dir" ]; then
    mkdir -p "$dir"
    echo "Created directory: $dir"
  else
    echo "Directory exists: $dir"
  fi
done

echo "Setting permissions..."
# Ensure data directories are writable by Docker users (standard generic fix, might need adjustment based on specific PUID/PGID)
chmod -R 775 data
mkdir -p data/npm/data
mkdir -p data/npm/letsencrypt

echo "Project structure setup complete."
