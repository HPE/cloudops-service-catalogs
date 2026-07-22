# VMaaS Export Resources

This directory contains the native Morpheus export (`.scribe`) resources required to deploy the Virtual Machine as a Service (VMaaS) Reference Architecture.

These resources can be imported into an HPE Morpheus Enterprise environment using the native Git integration, enabling administrators to quickly deploy the VM provisioning workflows, forms, option lists, and supporting automation.

---

# Directory Structure

```
exports/
├── linux-custom/
│   ├── automation/
│   └── forms/
├── linux-tshirt/
│   └── forms/
├── windows-custom/
│   ├── automation/
│   └── forms/
└── windows-tshirt/
    └── forms/
```

The exported resources are organized by operating system and deployment model.

| Directory | Description |
|----------|-------------|
| `linux-custom` | Linux VM provisioning with customizable infrastructure parameters and post-provisioning automation. |
| `linux-tshirt` | Linux VM provisioning using predefined T-Shirt sizing profiles. |
| `windows-custom` | Windows VM provisioning with customizable infrastructure parameters and post-provisioning automation. |
| `windows-tshirt` | Windows VM provisioning using predefined T-Shirt sizing profiles. |

---

# Prerequisites

Complete the following prerequisites before importing any resources.

---

# Import Order

For the best experience, import and configure the resources in the following order.

1. Create the required Morpheus Cypher secrets.
2. Configure the Git integration.
3. Configure the repository for Manual Import.
4. Import the exported resources.
5. Verify the imported automation tasks, workflows, forms, and option lists.
6. Update any environment-specific placeholders.
7. Create the Catalog Items.
8. Validate the deployment.

---

## 1. Create the Required Morpheus Cypher Secrets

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
| `secret/opsramp/linux/agent-download-url` | Linux Agent download URL |
| `secret/opsramp/windows/agent-download-url` | Windows Agent download URL |

> Contact your OpsRamp administrator to obtain the required credentials.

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

Browse to the required deployment model.

### Linux Custom

```
vmaas/
└── exports/
    └── linux-custom/
```

### Linux T-Shirt

```
vmaas/
└── exports/
    └── linux-tshirt/
```

### Windows Custom

```
vmaas/
└── exports/
    └── windows-custom/
```

### Windows T-Shirt

```
vmaas/
└── exports/
    └── windows-tshirt/
```

Import all `.scribe` resources contained within each solution directory.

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

Verify:

- Tasks
- Workflows

---

## Forms

Navigate to:

```
Library
    └── Forms
```

Verify:

- Forms
- Option Lists