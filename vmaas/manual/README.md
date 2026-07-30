# Manual Configuration

This guide describes how to manually configure the automation resources required by the VMaaS Reference Architecture.

## Prerequisites

Before creating the automation Tasks and Workflows, complete the following prerequisites.

---

# Upload the OpsRamp Agent Installers

Navigate to:

```text
Tools
    └── Archives
```

Upload the following installers.

### Linux

```text
opsramp-agent_20.0.0-1_amd64.deb
```

### Windows

```text
OpsRampAgent.msi
```

These installers are referenced by the automation Tasks during virtual machine provisioning.

---

# Create the Required Morpheus Cypher Secrets

Navigate to:

```text
Tools
    └── Cypher
```

Create the following Cypher secrets.

| Key | Description |
|------|-------------|
| secret/access-key | OpsRamp Access Key |
| secret/secret-key | OpsRamp Secret Key |
| secret/url | OpsRamp Gateway URL |
| secret/Integration-id | OpsRamp Integration ID |
| secret/client-id | OpsRamp Client ID |
| secret/opsramp/linux/agent-download-url | Linux Agent Archive Download URL |
| secret/opsramp/windows/agent-download-url | Windows Agent Archive Download URL |

These secrets are referenced by the Linux and Windows automation scripts during agent installation.

---

# Upload the Required Virtual Images

Navigate to:

```text
Library
    └── Virtual Images
```

Upload the required Linux and Windows Virtual Images.

Assign the following labels to the uploaded images.

| Operating System | Label |
|------------------|-------|
| Linux | `linux` |
| Windows | `MSFT WIN SRV` |

These labels are used by the Catalog Forms to dynamically populate the available Virtual Images during provisioning.

---

# Create the Linux Automation Task

Navigate to:

```text
Library
    └── Automation
        └── Tasks
```

Click **Add**.

Configure the Task using the following values.

| Field | Value |
|------|------|
| Name | OpsRamp-Linux-Installation-Post-Provisioning |
| Type | Shell Script |
| Source | Local |
| Execute Target | Resource |
| Result Type | None |
| Sudo | Enabled |
| Visibility | Public |

Copy the contents of the following script from this repository and paste it into the script editor.

```text
manual
└── linux-custom
    └── OpsRamp-Linux-Installation-Post-Provisioning.sh
```

Click **Save**.

---

# Create the Linux Provisioning Workflow

Navigate to:

```text
Library
    └── Automation
        └── Workflows
```

Click **Add** and select **Provisioning Workflow**.

Configure the Workflow using the following values.

| Field | Value |
|------|------|
| Name | WF-Linux-OpsRampAgentInstallation-PostProvisioning |
| Visibility | Public |

Under the **Post Provision** section, click **Add Task** and select:

```text
OpsRamp-Linux-Installation-Post-Provisioning
```

Click **Save**.

---

# Create the Windows Automation Task

Navigate to:

```text
Library
    └── Automation
        └── Tasks
```

Click **Add**.

Configure the Task using the following values.

| Field | Value |
|------|------|
| Name | Master-Windows-OpsRampAgentInstallation-Catalog-Task |
| Type | PowerShell Script |
| Source | Local |
| Execute Target | Resource |
| Visibility | Public |

Copy the contents of the following script from this repository and paste it into the script editor.

```text
manual
└── windows-custom
    └── OpsRamp-Windows-Installation-Post-Provisioning.ps1
```

Click **Save**.

---

# Create the Windows Provisioning Workflow

Navigate to:

```text
Library
    └── Automation
        └── Workflows
```

Click **Add** and select **Provisioning Workflow**.

Configure the Workflow using the following values.

| Field | Value |
|------|------|
| Name | WF-Windows-OpsRampAgentInstallation-PostProvisioning |
| Visibility | Public |

Under the **Post Provision** section, click **Add Task** and select:

```text
Master-Windows-OpsRampAgentInstallation-Catalog-Task
```

Click **Save**.

---

After completing these steps, the required automation Tasks and Workflows will be available for use by the VMaaS Catalog Items.