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

# Next Steps

After completing the automation tasks and workflows, continue with the following:

- Create the required Forms.
- Create the Catalog Items.
- Update any remaining environment-specific values.
- Validate the end-to-end deployment by submitting a test catalog request.

---

## Copyright

Copyright © 2026 Hewlett Packard Enterprise Development LP.

All rights reserved.