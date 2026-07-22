# Manual Configuration

This section describes how to manually create the automation Tasks and Workflows required by the VMaaS Reference Architecture.

## Prerequisites

Before creating the automation resources, complete the following prerequisites.

1. Upload the OpsRamp Agent installers.
2. Create the required Morpheus Cypher secrets.
3. Upload the required Linux and Windows Virtual Images.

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