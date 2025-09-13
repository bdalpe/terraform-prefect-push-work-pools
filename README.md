# Terraform Modules for Prefect Push Work Pools

⚠️ Current work in progress, not ready for use. ⚠️

This repository contains Terraform modules to create the required infrastructure to run [Prefect](https://www.prefect.io/) push work pools on various cloud providers.

Supported cloud providers:
- [Azure Container Instances (ACI)](modules/aci)
- [Amazon ECS](modules/ecs)
- [Google Cloud Run](modules/gcr)