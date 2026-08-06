# MaaS Manual Resources

This directory contains the manually maintained Linux shell scripts and Windows PowerShell scripts used by the Monitoring as a Service (MaaS) solution.

Unlike the resources under `exports/`, these files are **not imported into Morpheus**. Instead, they serve as reference implementations that can be used to manually create the required automation tasks and workflows.

---

# Directory Structure

```
manual/
├── linux/
│   ├── Master-Linux-OpsRampAgentInstallation-Catalog-Task.sh
│   └── Master-Linux-Trigger-Catalog-Task.sh
└── windows/
    ├── Master-Windows-OpsRampAgentInstallation-Catalog-Task.ps1
    └── Master-Windows-Trigger-Catalog-Task.sh
```

---

# Prerequisites

Complete the following prerequisites before creating the automation resources.

---

## 1. Upload the OpsRamp Agent Installers

The MaaS automation downloads the OpsRamp Agent installers during execution.

Navigate to:

```
Tools
    └── Archives
```

Create a new archive bucket (or use an existing one) and upload the following installer packages.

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
| `secret/opsramp/linux/agent-download-url` | Linux Agent download URL |
| `secret/opsramp/windows/agent-download-url` | Windows Agent download URL |
| `secret/morpheus-url` | Morpheus Appliance URL |

> Contact your OpsRamp administrator to obtain the required values before proceeding.

---

# Create the Automation Tasks

Navigate to:

```
Library
    └── Automation
            └── Tasks
```

Create the following **Script Tasks**.

## Task Execution Target

Configure the **Execute Target** as shown below.

| Task | Execute Target |
|------|----------------|
| Master-Linux-Trigger-Catalog-Task | Local |
| Master-Linux-OpsRampAgentInstallation-Catalog-Task | Resource |
| Master-Windows-Trigger-Catalog-Task | Local |
| Master-Windows-OpsRampAgentInstallation-Catalog-Task | Resource |

> **Note:** The Trigger tasks execute on the Morpheus appliance (**Local**) because they invoke the Morpheus API to start the installation task. The OpsRamp installation tasks execute on the target virtual machine (**Resource**) where the OpsRamp Agent is installed.

---

## Linux Tasks

### 1. Master-Linux-Trigger-Catalog-Task

Create a new **Shell Script Task**.

Configure:

| Setting | Value |
|---------|-------|
| Name | Master-Linux-Trigger-Catalog-Task |
| Source | Local |
| Execute Target | Local |

Open:

```
maas/manual/linux/Master-Linux-Trigger-Catalog-Task.sh
```

Copy the entire script and paste it into the **Content** section.

Save the task.

---

### 2. Master-Linux-OpsRampAgentInstallation-Catalog-Task

Create a new **Shell Script Task**.

Configure:

| Setting | Value |
|---------|-------|
| Name | Master-Linux-OpsRampAgentInstallation-Catalog-Task |
| Source | Local |
| Execute Target | Resource |

Open:

```
maas/manual/linux/Master-Linux-OpsRampAgentInstallation-Catalog-Task.sh
```

Copy the entire script and paste it into the **Content** section.

Save the task.

---

## Windows Tasks

### 1. Master-Windows-Trigger-Catalog-Task

Create a new **Shell Script Task**.

Configure:

| Setting | Value |
|---------|-------|
| Name | Master-Windows-Trigger-Catalog-Task |
| Source | Local |
| Execute Target | Local |

Open:

```
maas/manual/windows/Master-Windows-Trigger-Catalog-Task.sh
```

Copy the entire script and paste it into the **Content** section.

Save the task.

---

### 2. Master-Windows-OpsRampAgentInstallation-Catalog-Task

Create a new **PowerShell Script Task**.

Configure:

| Setting | Value |
|---------|-------|
| Name | Master-Windows-OpsRampAgentInstallation-Catalog-Task |
| Source | Local |
| Execute Target | Resource |

Open:

```
maas/manual/windows/Master-Windows-OpsRampAgentInstallation-Catalog-Task.ps1
```

Copy the entire script and paste it into the **Content** section.

Save the task.

---

# Create the Automation Workflows

Navigate to:

```
Library
    └── Automation
            └── Workflows
```

---

## Linux Workflow

Create a workflow with the following configuration.

| Setting | Value |
|---------|-------|
| Name | Master-Linux-OpsRampAgentInstallation-Wf |

Add the following task to the workflow.

```
Master-Linux-Trigger-Catalog-Task
```

Save the workflow.

---

## Windows Workflow

Create a workflow with the following configuration.

| Setting | Value |
|---------|-------|
| Name | Master-Windows-OpsRampAgentInstallation-Wf |

Add the following task to the workflow.

```
Master-Windows-Trigger-Catalog-Task
```

Save the workflow.

---

# Update the Trigger Tasks

The trigger tasks invoke the OpsRamp installation tasks by calling the Morpheus API.

Since Morpheus generates Task IDs when tasks are created, the placeholder Task ID must be updated before using the workflows.

---

## Linux

Navigate to:

```
Library
    └── Automation
            └── Tasks
```

Open:

```
Master-Linux-Trigger-Catalog-Task
```

Locate:

```bash
TASK_ID="<TASK_ID>"
```

Replace `<TASK_ID>` with the Task ID of:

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

Open:

```
Master-Windows-Trigger-Catalog-Task
```

Locate:

```powershell
TASK_ID="<TASK_ID>"
```

Replace `<TASK_ID>` with the Task ID of:

```
Master-Windows-OpsRampAgentInstallation-Catalog-Task
```

Save the task.

> **Note:** The installation task must be created before updating the trigger task because the Task ID is generated by Morpheus during task creation.

---

# Create the Option Lists

The MaaS catalogs use REST Option Lists to dynamically retrieve eligible virtual machines from the selected cloud.

Navigate to:

```text
Library
    └── Options
            └── Option Lists
```

Create the following Option Lists before creating the Forms.

## Ubuntu Option List

Create a new REST Option List using the following configuration.

### Basic Configuration

| Setting | Value |
|---------|-------|
| Name | Get Ubuntu VM |
| Description | Returns the list of running Ubuntu virtual machines that do not have the `linuxonly` label. |
| Type | REST |
| Visibility | Public |

### REST Configuration

| Setting | Value |
|---------|-------|
| Source URL | `https://<MORPHEUS_MANAGER>/api/instances?status=running` |
| Source Method | GET |
| Ignore SSL Errors | Enabled |
| Inject System Authorization Header | Enabled |
| Use Owner Authorization | Disabled |

> Replace `<MORPHEUS_MANAGER>` with your Morpheus appliance hostname or IP address.

Leave all remaining settings at their default values.

### Translation Script

Open:

```text
maas/manual/linux/Get-Ubuntu-VM-Translation-Script.js
```

Copy the entire contents and paste them into the **Translation Script** field.

> **Important:** Update the `ubuntuImageIds` array with the Ubuntu Virtual Image IDs available in your Morpheus environment. Multiple image IDs can be specified if multiple Ubuntu images are used.

Leave the **Request Script** empty.

Click **Save** to create the Option List.

---

## Windows Option List

Create a new Form named **OpsRamp Installation - Windows** and configure it using the same field layout as the Ubuntu form.

Use:

- Group field
- Cloud field
- Virtual Machine (Select List)

For the Virtual Machine field, select the **Get Windows VM** Option List.

| Setting | Value |
|---------|-------|
| Name | Get Windows VM |
| Description | Returns the list of running Windows virtual machines that do not have the `windowsonly` label. |
| Type | REST |
| Visibility | Public |

Configure the same REST settings as the Ubuntu Option List.

### Translation Script

Open:

```text
maas/manual/windows/Get-Windows-VM-Translation-Script.js
```

Copy the entire contents and paste them into the **Translation Script** field.

> **Important:** Update the `windowsImageIds` array with the Windows Virtual Image IDs available in your Morpheus environment. Multiple image IDs can be specified if multiple Windows images are used.

Leave the **Request Script** empty.

Click **Save** to create the Option List.

---

# Create the Forms

Navigate to:

```text
Library
    └── Options
            └── Forms
```

Create the following Forms.

## OpsRamp Installation - Ubuntu

Create a new Form named **OpsRamp Installation - Ubuntu**.

Add the following fields in the order shown.

### Field 1 - Group

| Setting | Value |
|---------|-------|
| Use Existing | No |
| Type | Group |
| Field Label | Group |
| Field Name | `groupid` |
| Required | Enabled |

### Field 2 - Cloud

| Setting | Value |
|---------|-------|
| Use Existing | No |
| Type | Cloud |
| Field Label | Cloud |
| Field Name | `cloudid` |
| Required | Enabled |
| Group | Group |
| Dependent Field | Leave empty |

### Field 3 - Virtual Machine

| Setting | Value |
|---------|-------|
| Use Existing | No |
| Type | Select List |
| Option List | Get Ubuntu VM |
| Field Label | Select VM |
| Field Name | `instid` |
| Required | Enabled |
| Help Block | Select the VM on which you want to install the OpsRamp Agent. |
| Dependent Field | `cloudid` |

Save the Form.

---

## OpsRamp Installation - Windows

Repeat the same process.

Configure:

- Form Name: **OpsRamp Installation - Windows**
- Option List: **Get Windows VM**

Use the same Group and Cloud fields.

For the Virtual Machine field, select the **Get Windows VM** Option List.

Save the Form.

---

# Create the Catalog Items

Navigate to:

```text
Provisioning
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
| Workflow | Master-Windows-OpsRampAgentInstallation-Wf |
| Form | OpsRamp Installation - Windows |
| Context | None |

Click **Save**.

---

# Validate the Deployment

Navigate to:

```text
Provisioning
    └── Blueprints
            └── Catalog Items
```

Verify that the following catalog items are available:

- MaaS - OpsRamp Agent Deployment (Ubuntu)
- MaaS - OpsRamp Agent Deployment (Windows)

Submit a test request from each catalog item and verify the following:

- The form loads successfully.
- The Option List displays the expected virtual machines.
- The selected workflow executes successfully.
- The OpsRamp Agent is installed successfully on the selected virtual machine.
- The virtual machine is successfully onboarded into OpsRamp.

---

## Copyright

Copyright © 2026 Hewlett Packard Enterprise Development LP.

All rights reserved.