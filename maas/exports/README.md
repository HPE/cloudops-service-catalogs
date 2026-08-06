# MaaS Export Resources

This directory contains the native Morpheus export (`.scribe`) resources required to deploy the Monitoring as a Service (MaaS) Reference Architecture.

These resources can be imported into an HPE Morpheus Enterprise environment using the native Git integration, enabling administrators to quickly deploy the MaaS workflows, forms, and automation tasks.

---

# Directory Structure

```
exports/
├── linux/
│   ├── automation/
│   └── forms/
└── windows/
    ├── automation/
    └── forms/
```

Each platform contains the following exported resources:

- Automation
  - Tasks
  - Workflows
  - Workflow Task Mappings
  - Script Content

- Forms
  - Forms
  - Option Lists

---

# Prerequisites

Complete the following prerequisites before importing any resources.

---

# Import Order

For the best experience, import and configure the resources in the following order:

1. Upload the OpsRamp Agent installers.
2. Create the required Morpheus Cypher secrets.
3. Configure the Git integration.
4. Configure the repository for Manual Import.
5. Import the exported resources.
6. Verify the imported automation tasks, workflows, forms, and option lists.
7. Update the imported task references.
8. Update the imported Option Lists.
9. Create the Catalog Items.
10. Validate the deployment.

## 1. Upload the OpsRamp Agent Installers

The MaaS automation downloads the OpsRamp Agent installers during execution.

Before importing the automation resources, upload the required installer packages to Morpheus Archives.

Navigate to:

```
Tools
    └── Archives
```

Create a new archive bucket (or use an existing one) and upload the following files.

| Platform | Installer |
|----------|-----------|
| Linux | `opsramp-agent_20.0.0-1_amd64.deb` |
| Windows | `OpsRampAgent.msi` |

After uploading the files, note their download URLs.

Example:

Linux

```
https://<MORPHEUS_MANAGER>/public-archives/download/<ARCHIVE_BUCKET>/opsramp-agent_20.0.0-1_amd64.deb
```

Windows

```
https://<MORPHEUS_MANAGER>/public-archives/download/<ARCHIVE_BUCKET>/OpsRampAgent.msi
```

These URLs will be referenced by Morpheus Cypher.

---

## 2. Create the Required Morpheus Cypher Secrets

Navigate to:

```
Tools
    └── Cypher
```

Create the following Cypher secrets using the exact key names shown below.

| Cypher Key | Description |
|------------|-------------|
| `secret/access-key` | OpsRamp Access Key |
| `secret/secret-key` | OpsRamp Secret Key |
| `secret/url` | OpsRamp Gateway / Server URL |
| `secret/Integration-id` | OpsRamp Integration ID |
| `secret/client-id` | OpsRamp Client ID (Windows only) |
| `secret/opsramp/linux/agent-download-url` | Linux Agent download URL from Morpheus Archives |
| `secret/opsramp/windows/agent-download-url` | Windows Agent download URL from Morpheus Archives |
| `secret/morpheus-url` | Morpheus Appliance URL |

> Contact your OpsRamp administrator to obtain the required OpsRamp credentials.

---

# Importing the Repository

## Step 1 - Configure the Git Integration

Navigate to:

```
Provisioning
    └── Code
            └── Integrations
```

Click **Add** and select **Git Repository**.

Configure the repository using the following values.

| Field | Value |
|--------|-------|
| Name | cloudops-service-catalogs |
| Git URL | https://github.com/HPE/cloudops-service-catalogs.git |
| Branch | main |
| Username | GitHub Username |
| Password / Personal Access Token | GitHub Personal Access Token |
| Enable Git Caching | Enabled |

Click **Save**.


---

## Step 1.1 - Configure the Repository Import Settings

Navigate to:

```
Provisioning
    └── Code
            └── Repositories
```

Open the newly created repository:

```
cloudops-service-catalogs
```

Click **Edit** and update the following settings.

| Field | Value |
|--------|-------|
| Import/Export | Manual Import |
| Path | Leave empty |

Click **Save Changes**.

> **Note:** Setting **Import/Export** to **Manual Import** and leaving the **Path** field empty allows you to browse the complete repository structure and manually import the required `.scribe` resources.
---

## Step 2 - Import the Exported Resources

Navigate to:

```
Provisioning
    └── Code
            └── Repositories
```

Open the repository:

```
cloudops-service-catalogs
```

Browse to the required platform.

### Linux

```
maas/
└── exports/
    └── linux/
```

### Windows

```
maas/
└── exports/
    └── windows/
```

Import all `.scribe` resources contained within the following directories:

- `automation`
- `forms`

For each `.scribe` resource:

1. Select the resource.
2. Click the **Settings (⚙)** menu.
3. Select **Import Resource**.
4. Wait for the import to complete.

Repeat this process until all automation and form resources have been imported successfully.

---

# Verify Imported Resources

After completing the import, verify that the following resources have been imported successfully.

## Automation

Navigate to:

```
Library
    └── Automation
```

Verify that the following resources have been imported successfully:

- Tasks
- Workflows

---

## Forms

Navigate to:

```
Library
    └── Options
            ├── Forms
            └── Option Lists
```

Verify that the following resources have been imported successfully:

- Forms
- Option Lists

---

---

# Update Imported Task References

Some imported automation tasks reference other Morpheus tasks by their numeric **Task ID**.

Task IDs are assigned by HPE Morpheus Enterprise during import and may differ between environments. After importing the resources, update the placeholder Task IDs in the trigger tasks before using the catalog.

## Linux

Navigate to:

```
Library
    └── Automation
            └── Tasks
```

Open the task:

```
Master-Linux-Trigger-Catalog-Task
```

Replace:

```bash
TASK_ID="<TASK_ID>"
```

with the Task ID of:

```
Master-Linux-OpsRampAgentInstallation-Catalog-Task
```

Save the task.

---

## Windows

Navigate to:

```
Library
    └── Automation
            └── Tasks
```

Open the task:

```
Master-Windows-Trigger-Catalog-Task
```

Replace:

```powershell
$TASK_ID = "<TASK_ID>"
```

with the Task ID of:

```
Master-Windows-OpsRampAgentInstallation-Catalog-Task
```

Save the task before creating the catalog items.

# Update the Option Lists

The exported Option Lists contain environment-specific values that must be updated after import.

Navigate to:

Library
    └── Options
            └── Option Lists

Update the following Option Lists:

- **Get Ubuntu VM**
- **Get Windows VM**

Review the imported Option Lists and update the following values to match your environment:

- Morpheus appliance URL
- `ubuntuImageIds` array
- `windowsImageIds` array

**Important:** Update the `ubuntuImageIds` and `windowsImageIds` arrays in the Translation Script with the Virtual Image IDs available in your Morpheus environment. Multiple image IDs can be specified if multiple Ubuntu or Windows base images are used.

For example:

https://morpheus.company.com

Save the Option Lists.

---

# Create the Catalog Items

Navigate to:

```
Library
    └── Blueprints
            └── Catalog Items
```

Click **Add** and select **Workflow**.

Create the following Workflow Catalog Items to expose the MaaS automation through the Morpheus Service Catalog.

## Ubuntu Catalog

Create a Catalog Item with the following configuration.

| Field | Value |
|--------|-------|
| Name | MaaS - OpsRamp Agent Deployment (Ubuntu) |
| Type | Workflow |
| Workflow | Master-Linux-OpsRampAgentInstallation-Wf |
| Form | OpsRamp Installation - Ubuntu |
| Context | None |

Click **Save**.

---

## Windows Catalog

Create a Catalog Item with the following configuration.

| Field | Value |
|--------|-------|
| Name | MaaS - OpsRamp Agent Deployment (Windows) |
| Type | Workflow |
| Workflow | Master-Windows-OpsRampAgentInstallation-Wf |
| Form | OpsRamp Installation - Windows |
| Context | None |

Click **Save**.

---

# Verify the Catalog

Navigate to:

```
Provisioning
    └── Catalog
```

Verify that the following catalog items are available:

- MaaS - OpsRamp Agent Deployment (Ubuntu)
- MaaS - OpsRamp Agent Deployment (Windows)

Submit a test request from each catalog item to verify the following:

- Forms load successfully.
- Option Lists populate correctly.
- Workflows execute successfully.
- OpsRamp Agent installs successfully.
- The provisioned resource is successfully onboarded into OpsRamp.

---

# Notes

- All exported resources have been sanitized before publishing.
- No credentials, API tokens, or environment-specific secrets are stored in this repository.
- All sensitive values are retrieved securely using Morpheus Cypher.
- Review and update any environment-specific placeholders, resource IDs, or configuration values after importing the resources.


---

## Copyright

Copyright © 2026 Hewlett Packard Enterprise Development LP.

All rights reserved.