# CloudOps Service Catalogs

This repository provides reference implementations, sample automation, workflows, forms, and supporting documentation for **HPE Morpheus Enterprise** Reference Architecture (RA) solutions.

Whether you are getting started with **HPE Morpheus Enterprise** or looking to accelerate your automation journey, these resources demonstrate recommended implementation patterns that can be imported directly or recreated manually. Each solution includes step-by-step documentation to help you deploy, configure, and customize the resources within your own Morpheus environment.

---

## Supported Platform

This repository contains reference implementations for **HPE Morpheus Enterprise**.

Refer to the documentation accompanying each Reference Architecture (RA) solution for any solution-specific software prerequisites or version requirements.

---

## Repository Structure

```text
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

> **Note:** This repository will continue to evolve as additional as-a-Service Reference Architecture (RA) solutions are published. New solution directories and supporting resources will be added while maintaining a consistent repository structure.

---

## Available Solutions

### MaaS (Monitoring as a Service)

Provides automation for deploying and managing the OpsRamp Agent through HPE Morpheus Enterprise using reusable workflows, forms, and automation tasks.

The `maas` directory contains:

- Native Morpheus exported resources (`.scribe`)
- Manual implementation scripts
- Deployment documentation (`README.md`)
- Forms and Workflows

For implementation and deployment instructions, refer to:

```text
maas/README.md
```

---

### VMaaS (Virtual Machine as a Service)

Provides reference implementations for provisioning Linux and Windows virtual machines through HPE Morpheus Enterprise using reusable Catalog Items, Forms, Workflows, Tasks, Option Lists, and supporting automation.

The `vmaas` directory contains:

- Native Morpheus exported resources (`.scribe`)
- Manual implementation scripts
- Deployment documentation (`README.md`)
- Catalog Items, Forms, Workflows, Tasks, and Option Lists

For implementation and deployment instructions, refer to:

```text
vmaas/README.md
```

### BaaS (Backup as a Service)
 
Provides automation for configuring and managing Commvault backup protection through HPE Morpheus Enterprise using reusable Catalog Items, Forms, Workflows, Tasks, and Option Lists.
 
The `baas` directory contains:
 
* Native Morpheus exported resources (`.scribe`)
* Manual implementation scripts
* Deployment documentation (`README.md`)
* Catalog Items, Forms, Workflows, Tasks, and Option Lists
For implementation and deployment instructions, refer to:
 
```
baas/README.md
```

---

## Repository Organization

Each solution directory contains:

### exports/

Contains native Morpheus exported (`.scribe`) resources that can be imported directly into an HPE Morpheus Enterprise environment.

### manual/

Contains reference implementation scripts and documentation for manually recreating the automation resources within HPE Morpheus Enterprise.

### README.md

Provides solution-specific implementation, deployment, configuration, and validation guidance.

---

## Copyright

Copyright © 2026 Hewlett Packard Enterprise Development LP.

All rights reserved.