# BaaS Export Resources

This directory contains the native Morpheus export (`.scribe`) resources required to deploy the Backup as a Service (BaaS) Reference Architecture.

These resources can be imported into an HPE Morpheus Enterprise environment using the native Git integration.

## Directory Structure

```
exports/
├── automation/
└── forms/
```

The exported resources include the BaaS automation resources and forms required to configure the backup workflow.

## Prerequisites

Before importing the BaaS resources, complete the following prerequisites:

1. Configure the required Morpheus Cypher secrets
2. Configure the Git integration
3. Configure the repository for Manual Import
4. Import the BaaS exported resources
5. Verify the imported automation and forms
6. Update any environment-specific values
7. Validate the BaaS workflow

## Configure the Required Morpheus Cypher Secrets

The BaaS automation retrieves Commvault connection details securely using Morpheus Cypher.

Navigate to:
```
Tools
└── Cypher
```

Create the following Cypher secrets:

| Cypher Key | Description |
|---|---|
| `secret/commvault/host` | Commvault server / CommServe host |
| `secret/commvault/commcell` | Commvault CommCell name |
| `secret/commvault/username` | Commvault username |
| `secret/commvault/password` | Commvault password |
| `secret/commvault/resolve-ip` | Commvault host IP used when required for name resolution |

> **Important:** Do not store Commvault credentials, passwords, API tokens, or environment-specific IP addresses directly in the exported resources. The BaaS automation retrieves these values from Morpheus Cypher.

## Importing the Repository

### Step 1 - Configure the Git Integration

Navigate to:
```
Provisioning
└── Code
    └── Integrations
```

Click **Add** and select **Git Repository**.

Configure the repository using the following values:

| Field | Value |
|---|---|
| Name | `cloudops-service-catalogs` |
| Git URL | `https://github.com/HPE/cloudops-service-catalogs.git` |
| Branch | `feature/baas-reference-architecture` |
| Username | GitHub Username |
| Password / Personal Access Token | GitHub Personal Access Token |
| Enable Git Caching | Enabled |

Click **Save**.

### Step 2 - Configure the Repository Import Settings

Navigate to:
```
Provisioning
└── Code
    └── Repositories
```

Open: `cloudops-service-catalogs`

Click **Edit**.

Configure:

| Field | Value |
|---|---|
| Import/Export | Manual Import |
| Path | Leave empty |

Click **Save Changes**.

> **Note:** Leaving the Path field empty allows the complete repository structure to be browsed and the required BaaS `.scribe` resources to be imported individually.

## Import the BaaS Resources

Navigate to:
```
Provisioning
└── Code
    └── Repositories
```

Open: `cloudops-service-catalogs`

Browse to:
```
baas/
└── exports/
```

The BaaS resources are organized into:

```
baas/
└── exports/
    ├── automation/
    └── forms/
```

### Import the Automation Resources

Open:
```
baas/
└── exports/
    └── automation/
```

Import all `.scribe` resources contained in this directory.

For each resource:

1. Select the `.scribe` resource
2. Click the Settings (⚙) menu
3. Select **Import Resource**
4. Wait for the import to complete
5. Verify that the resource was created successfully in Morpheus

The automation resources include the BaaS backup workflow and associated script content.

### Import the Forms and Option Lists

Open:
```
baas/
└── exports/
    └── forms/
```

Import all `.scribe` resources contained in this directory.

For each resource:

1. Select the `.scribe` resource
2. Click the Settings (⚙) menu
3. Select **Import Resource**
4. Wait for the import to complete
5. Verify that the resource was created successfully

## Verify Imported Resources

After completing the import, verify the BaaS resources in Morpheus.

### Automation

Navigate to:
```
Library
└── Automation
```

Verify that the BaaS automation resources have been imported successfully.

The exported BaaS workflow includes:

- **WF:001 CV Backup**

Verify that the associated task and script content are also available.

### Forms and Option Lists

Navigate to:
```
Library
└── Options
    ├── Forms
    └── Option Lists
```

Verify that the exported BaaS forms and Option Lists are available.

The BaaS export includes the **Commvault Backup Policy Option List**.

## Environment-Specific Configuration

After importing the resources, review the BaaS configuration for environment-specific values.

The BaaS automation is designed to retrieve the following values dynamically:

- Commvault host
- Commvault CommCell
- Commvault username
- Commvault password
- Commvault host resolution IP

These values should be supplied through Morpheus variables or Cypher secrets rather than hardcoded in the repository.

> **Important:** Do not replace the Commvault Cypher references with hardcoded credentials, passwords, API tokens, or private IP addresses.

## Create the BaaS Catalog Item
 
After validating the BaaS configuration, create a Catalog Item for the BaaS VM Provisioning workflow.
 
### Step 1 - Navigate to the Catalog Items
 
Navigate to:
```
Library
└── Blueprints
    └── Catalog Items
```
 
Click **Add** and select **Instance**.
 
### Step 2 - Configure Catalog Item Details
 
Configure the following:
 
| Field | Value |
|---|---|
| Name | `BaaS - VM Provisioning with Commvault Backup` |
| Enabled | ✓ Checked |
| Featured | ✓ Checked |
| Visibility | Public |
 
Click **Configure**.
 
### Step 3 - Configure Instance Settings
 
In the Configure section, select all random values for the instance configuration.
 
The base instance configuration should include the instance and user group settings:
 
```json
{
  "instance": {
    "userGroup": {
      "id": ""
    }
  }
}
```
 
### Step 4 - Select and Configure Form
 
Select the form: **VM Provisioning with Backup Form**
 
#### Add Backup Policy Variable
 
From the form variables on the right side, drag and drop the **Backup Policy** variable into the Configure section at the **tags** field.
 
The instance configuration should now look like:
 
```json
{
  "instance": {
    "tags": "<%=customOptions.backupPolicy%>",
    "userGroup": {
      "id": ""
    }
  }
}
```
 
#### Add VM Name Variable
 
Drag and drop the **VM Name** variable to the **name** and **hostname** sections.
 
The configuration should now look like:
 
```json
{
  "name": "<%=customOptions.vmName%>",
  "environment": "1",
  "instance": {
    "tags": "<%=customOptions.backupPolicy%>",
    "userGroup": {
      "id": ""
    }
  },
  "defaultExpandAdvanced": false,
  "hostName": "<%=customOptions.vmName%>"
}
```
 
### Step 5 - Configure Image Settings
 
Select the **Image** section and drag and drop the **Image ID** variable to the **Image Name** field.
 
The image configuration should look like:
 
```json
{
  "copies": 1,
  "showScale": false,
  "imageName": "<%=customOptions.imageId%>",
  "hasImage": true
}
```
 
### Step 6 - Save and Validate
 
Click **Save**.
 
Verify the catalog item was created successfully by navigating to:
 
```
Provisioning
└── Catalog
```
 
Locate and verify the catalog by the name **BaaS - VM Provisioning with Commvault Backup**.
 
## Validate the BaaS Configuration

After importing and configuring the resources, validate the BaaS workflow.

Verify that:

- The required Cypher secrets exist
- The Commvault connection details are resolved correctly
- The BaaS Option Lists populate correctly
- The BaaS workflow is available
- The backup task executes successfully
- A backup job is successfully created in Commvault
- The expected VM is associated with the correct Commvault backup configuration

**Perform an end-to-end test using a non-production virtual machine before using the BaaS workflow in production.**

## Notes
 
- All exported resources should be sanitized before publishing
- No Commvault passwords or API tokens should be stored in this repository
- Environment-specific values should be retrieved through Morpheus variables or Cypher
- Review all resource IDs and environment-specific configuration after importing into a new Morpheus environment
- The repository branch used for this BaaS Reference Architecture is `feature/baas-reference-architecture`
- Ensure all form variables are properly mapped in the Catalog Item configuration

## Copyright
 
Copyright © 2026 Hewlett Packard Enterprise Development LP.
 
All rights reserved.


## Notes

- All exported resources should be sanitized before publishing
- No Commvault passwords or API tokens should be stored in this repository
- Environment-specific values should be retrieved through Morpheus variables or Cypher
- Review all resource IDs and environment-specific configuration after importing into a new Morpheus environment
- The repository branch used for this BaaS Reference Architecture is `feature/baas-reference-architecture`

## Copyright

Copyright © 2026 Hewlett Packard Enterprise Development LP.

All rights reserved.