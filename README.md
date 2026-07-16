# CloudOps Service Catalogs

This repository provides reference implementations, sample automation, service catalogs, forms, and workflows for **HPE Morpheus VM Essentials**.

Whether you are new to **HPE Morpheus VM Essentials** or looking to accelerate your automation journey, these resources demonstrate recommended implementation patterns that can be imported directly or recreated manually. Each solution includes step-by-step documentation to help you deploy, configure, and customize the resources within your own Morpheus environment.

---

## Supported Platform

The resources in this repository have been developed and validated using:

| Component | Version |
|----------|---------|
| HPE Morpheus VM Essentials | **8.1.1** |

> **Note:** All exported `.scribe` resources included in this repository were collected from **HPE Morpheus VM Essentials 8.1.1**. While many resources may be compatible with newer releases, compatibility should be validated before use in production environments.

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

> **Note:** The `vmaas` solution will be published in a future update.

---

## Available Solutions

### MaaS (Monitoring as a Service)

Provides automation for deploying and managing the OpsRamp Agent using HPE Morpheus VM Essentials.

The `maas` directory contains:

- Native Morpheus exported resources (`.scribe`)
- Manual implementation scripts
- Deployment documentation
- Forms and workflows

Refer to:

```
maas/README.md
```

for implementation and deployment instructions.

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