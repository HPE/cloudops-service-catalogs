# CloudOps Service Catalogs

This repository provides reference implementations, sample automation, service catalogs, forms, and workflows for **HPE Morpheus VM Essentials**.

Whether you are new to **HPE Morpheus VM Essentials** or looking to accelerate your automation journey, these resources demonstrate recommended implementation patterns that can be imported directly or recreated manually. Each solution includes step-by-step documentation to help you deploy, configure, and customize the resources within your own Morpheus environment.

---

## Supported Platform

The resources in this repository have been developed and validated on:

| Component | Version |
|----------|---------|
| HPE Morpheus VM Essentials | **8.1.1** |

> **Note:** All exported `.scribe` resources included in this repository were collected from **HPE Morpheus VM Essentials 8.1.1**. If you are using a newer version of HPE Morpheus VM Essentials, verify that these resources work as expected before deploying them in a production environment.

---

## Repository Structure

```
cloudops-service-catalogs/
├── maas/
│   ├── exports/
│   ├── manual/
│   └── README.md
└── vmaas/
    ├── exports/
    ├── manual/
    └── README.md
```

> **Note:** Note: This repository will continue to evolve as additional `as-a-Service` Reference Architecture (RA) solutions are published. New solution directories and supporting resources will be added while maintaining a consistent repository structure.

---

## Available Solutions

### MaaS (Monitoring as a Service)

Provides automation for deploying and managing the OpsRamp Agent using HPE Morpheus VM Essentials.

The `maas` directory contains:

- Native Morpheus exported resources (`.scribe`)
- Manual implementation scripts
- Deployment documentation (README.md)
- Forms and workflows

For implementation and deployment instructions, please refer :

```
maas/README.md
```



---

## Repository Organization

Each solution directory contains:

### exports/

Contains native Morpheus exported (`.scribe`) resources that can be imported directly into an HPE Morpheus VM Essentials environment.

### manual/

Contains reference implementation scripts and documentation for manually creating the automation resources within HPE Morpheus VM Essentials.

### README.md

Provides solution-specific implementation, deployment, and configuration guidance.

---

## Security

All resources in this repository have been sanitized before publication.

The repository does **not** contain:

- Credentials
- API Keys
- Access Tokens
- Cloud Account Information
- SSH Keys
- Environment-specific IP Addresses

Sensitive configuration values are expected to be supplied through Morpheus Cypher or updated using the documented placeholders during deployment.

---

## Copyright

Copyright © 2026 Hewlett Packard Enterprise Development LP.

All rights reserved.

---

## License

The project license will be added once the appropriate license has been approved through the Open Source Review Board (OSRB).