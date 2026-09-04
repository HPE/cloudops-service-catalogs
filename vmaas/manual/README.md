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

## Create the Linux T-Shirt Option Lists
 
The Linux T-Shirt Catalog uses two Option Lists:
 
- `Lin-std-tshirt` — provides the available VM T-Shirt sizes.
- `Lin-virtual-images` — dynamically retrieves Linux Virtual Images.
Navigate to:
 
```text
Library
└── Options
    └── Option Lists
```
 
### Create the Linux T-Shirt Size Option List
 
Click **Add**, then configure the Option List using the following values.
 
| Field | Value |
| --- | --- |
| Name | `Lin-std-tshirt` |
| Type | Manual |
| Visibility | Public |
 
#### Initial Dataset
 
Add the following dataset:
 
```json
[
  {
    "name": "SMALL (2 CPU, 4GB Memory)",
    "value": "243"
  },
  {
    "name": "MEDIUM (2 CPU, 8GB Memory)",
    "value": "23"
  },
  {
    "name": "LARGE (2 CPU, 16GB Memory)",
    "value": "25"
  },
  {
    "name": "X-LARGE (4 CPU, 24GB Memory)",
    "value": "27"
  }
]
```
 
Click **Save**.
 
> **Note:** The values in the dataset correspond to the resource or plan IDs used by the VMaaS environment. Verify these values if the target environment uses different resource IDs.
 
---
 
### Create the Linux Virtual Image Option List
 
Click **Add**, then configure the Option List using the following values.
 
| Field | Value |
| --- | --- |
| Name | `Lin-virtual-images` |
| Type | REST |
| Visibility | Public |
| Source URL | `https://<MORPHEUS_URL>/api/virtual-images?imageType=qcow2` |
| Source Method | GET |
| Real Time | Enabled |
| Ignore SSL Errors | Enabled |
| Inject System Authorization Header | Enabled |
 
#### Translation Script
 
Add the following Translation Script:
 
```javascript
for (var x = 0; x < data.virtualImages.length; x++) {
  var vi = data.virtualImages[x];
 
  if (vi.labels) {
    for (var i = 0; i < vi.labels.length; i++) {
      if (vi.labels[i] === 'linux') {
        results.push({
          name: vi.name,
          value: vi.id
        });
        break;
      }
    }
  }
}
```
 
Click **Save**.
 
> **Important:** Linux Virtual Images uploaded to Morpheus must have the `linux` label. The Translation Script uses this label to display only Linux Virtual Images in the Option List.
 
---
 
## Create the Linux T-Shirt Form
 
Navigate to:
 
```text
Library
└── Options
    └── Forms
```
 
Click **Add** and create a Form named `Linux-VM-Provision-t-shirt`.
 
Add the following input fields in the specified order.
 
### 1. Group
 
Click **Add Input**, then configure the field using the following values.
 
| Field | Value |
| --- | --- |
| Use Existing | No |
| Type | Group |
| Field Label | Group Name |
| Field Name | `group_name` |
| Required | Enabled |
 
Click **Save**.
 
---
 
### 2. Cloud
 
Click **Add Input**, then configure the field using the following values.
 
| Field | Value |
| --- | --- |
| Use Existing | No |
| Type | Cloud |
| Field Label | Target Cloud |
| Field Name | `cloudid` |
| Required | Enabled |
| Locked | Enabled |
| Group | Select the **Group** field |
 
Click **Save**.
 
---
 
### 3. Layout
 
Click **Add Input**, then configure the field using the following values.
 
| Field | Value |
| --- | --- |
| Use Existing | No |
| Type | Layout |
| Field Label | Layout |
| Field Name | `layoutId` |
| Hidden | Enabled |
| Group | Select the **Group** field |
| Cloud | Select the **Cloud** field |
 
Click **Save**.
 
---
 
### 4. Resource Pool
 
Click **Add Input**, then configure the field using the following values.
 
| Field | Value |
| --- | --- |
| Use Existing | No |
| Type | Resource Pool |
| Field Label | Resource Pool |
| Field Name | `resourcePool` |
| Required | Enabled |
| Hidden | Enabled |
| Group | Select the **Group** field |
| Cloud | Select the **Cloud** field |
| Layout | Select the **Layout** field |
 
Click **Save**.
 
---
 
### 5. VM Name
 
Click **Add Input**, then configure the field using the following values.
 
| Field | Value |
| --- | --- |
| Use Existing | No |
| Type | Text |
| Field Label | VM Name |
| Field Name | `vmname` |
| Required | Enabled |
 
Click **Save**.
 
---
 
### 6. T-Shirt Size
 
Click **Add Input**, then configure the field using the following values.
 
| Field | Value |
| --- | --- |
| Use Existing | No |
| Type | Select List |
| Option List | `Lin-std-tshirt` |
| Field Label | Select T Shirt size for the Instance |
| Field Name | `tshirtSL` |
| Required | Enabled |
 
Click **Save**.
 
---
 
### 7. Virtual Image
 
Click **Add Input**, then configure the field using the following values.
 
| Field | Value |
| --- | --- |
| Use Existing | No |
| Type | Select List |
| Option List | `Lin-virtual-images` |
| Field Label | Virtual Images |
| Field Name | `virtImageL` |
 
Click **Save**.
 
After adding all fields, click **Save** to finalize the Form.
 
---