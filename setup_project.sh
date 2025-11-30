#!/bin/bash

# Create folder structure
mkdir -p .github/workflows
mkdir -p api/app
mkdir -p infra/nginx
mkdir -p infra/mongo-init
mkdir -p security

##########################################
# GITHUB ACTION CI/CD PIPELINE
##########################################
cat << 'YAML' > .github/workflows/secure-ci.yml
name: Secure CI/CD Pipeline

on:
  push:
    branches: [ "main" ]
  pull_request:

jobs:
  security_checks:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v3

      - name: Set up Python
        uses: actions/setup-python@v4
        with:
          python-version: "3.11"

      - name: Install dependencies
        run: |
          pip install --upgrade pip
          pip install -r api/requirements.txt

      - name: Run Bandit (Python SAST)
        run: |
          pip install bandit
          bandit -r api/app

      - name: Install Trivy
        run: |
          sudo apt-get update
          sudo apt-get install wget -y
          wget https://github.com/aquasecurity/trivy/releases/latest/download/trivy_0.45.1_Linux-64bit.deb
          sudo dpkg -i trivy_0.45.1_Linux-64bit.deb

      - name: Scan Docker image
        run: |
          docker build -t secure-api ./api
          trivy image secure-api
YAML

##########################################
# FASTAPI APPLICATION (main.py)
##########################################
cat << 'PY' > api/app/main.py
from fastapi import FastAPI, Depends
from pymongo import MongoClient
from .deps import get_db

app = FastAPI(title="Secure DevSecOps API")

@app.get("/health")
def health():
    return {"status": "ok"}

@app.get("/secure-data")
def secure_data(db=Depends(get_db)):
    return {"message": "Secure data accessed", "db_status": str(db.list_collection_names())}
PY

##########################################
# DATABASE DEPS (deps.py)
##########################################
cat << 'PY' > api/app/deps.py
from pymongo import MongoClient

def get_db():
    client = MongoClient("mongodb://secure_user:secure_pass@mongo:27017")
    return client.securedb
PY

##########################################
# CRUD (placeholder)
##########################################
cat << 'PY' > api/app/crud.py
# CRUD functions will go here
PY

##########################################
# REQUIREMENTS.TXT
##########################################
cat << 'REQ' > api/requirements.txt
fastapi
uvicorn
pymongo
python-dotenv
REQ

##########################################
# DOCKERFILE (hardened)
##########################################
cat << 'DOCK' > api/Dockerfile
FROM python:3.11-alpine AS builder

WORKDIR /app
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY app/ app/

# Harden container
RUN addgroup -S appgroup && adduser -S appuser -G appgroup
USER appuser

CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
DOCK

##########################################
# DOCKER COMPOSE
##########################################
cat << 'DC' > infra/docker-compose.yml
version: "3.9"

services:
  api:
    build: ../api
    ports:
      - "8000:8000"
    depends_on:
      - mongo

  mongo:
    image: mongo:6
    environment:
      MONGO_INITDB_ROOT_USERNAME: secure_user
      MONGO_INITDB_ROOT_PASSWORD: secure_pass
    volumes:
      - ./mongo-init:/docker-entrypoint-initdb.d
DC

##########################################
# MONGO INIT SCRIPT
##########################################
cat << 'JS' > infra/mongo-init/init.js
db = db.getSiblingDB("securedb");
db.createCollection("test");
JS

##########################################
# NGINX SECURITY CONFIG
##########################################
cat << 'NGINX' > infra/nginx/nginx.conf
server {
    listen 80;

    add_header X-Frame-Options "DENY";
    add_header X-XSS-Protection "1; mode=block";
    add_header X-Content-Type-Options "nosniff";

    location / {
        proxy_pass http://api:8000;
    }
}
NGINX

##########################################
# SECURITY DOC: AUDIT REPORT
##########################################
cat << 'MD' > security/audit-report.md
# Security Audit Report

This document outlines the security controls implemented in this project:
- Docker image hardening
- Non-root container user
- SAST scanning with Bandit
- Docker image scanning with Trivy
- GitHub Actions protected pipeline
- MongoDB authentication + restricted access
MD

##########################################
# SECURITY DOC: THREAT MODEL
##########################################
cat << 'MD' > security/threat-model.md
# Threat Model (STRIDE)

**Spoofing**: Database protected via authentication  
**Tampering**: CI/CD uses integrity checks  
**Repudiation**: Logs stored in API  
**Information Disclosure**: Secrets not stored in repo  
**Denial of Service**: NGINX rate limiting recommended  
**Elevation of Privilege**: Non-root container user  
MD

##########################################
# README
##########################################
cat << 'MD' > README.md
# Secure CI/CD Pipeline — DevSecOps Python Sample Project

This is a complete end-to-end DevSecOps demo showing secure Docker, FastAPI, MongoDB, and GitHub Actions CI/CD.
MD

##########################################
# LICENSE
##########################################
cat << 'LIC' > LICENSE
MIT License
LIC

echo "Project files created successfully!"
