# VMaaS Export Resources

This directory contains the native Morpheus export (`.scribe`) resources required to deploy the Virtual Machine as a Service (VMaaS) Reference Architecture.

These resources can be imported into an HPE Morpheus Enterprise environment using the native Git integration, enabling administrators to quickly deploy the VM provisioning forms, option lists, automation tasks, and workflows required for Linux and Windows virtual machine provisioning.

---

# Directory Structure

```text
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

Complete the following prerequisites before importing the exported resources.

---

# Import Order

For the best experience, complete the following steps in order.

1. Upload the OpsRamp Agent installers.
2. Create the required Morpheus Cypher secrets.
3. Configure the Git integration.
4. Configure the repository for Manual Import.
5. Import the exported resources.
6. Verify the imported resources.
7. Upload the required Linux and Windows Virtual Images.
8. Update the Virtual Image Option Lists.
9. Create the required Service Plans.
10. Create the Catalog Items.
11. Validate the VM provisioning workflow.

---

# Step 1 - Upload the OpsRamp Agent Installers

Navigate to:

```text
Tools
    └── Archives
```

Upload the required OpsRamp agent installers.

| Operating System | Archive |
|------------------|---------|
| Linux | `opsramp-agent_20.0.0-1_amd64.deb` |
| Windows | `OpsRampAgent.msi` |

After uploading the installers, copy the archive download URLs.

These URLs are required when creating the Morpheus Cypher secrets used by the Linux and Windows post-provisioning automation tasks.

---

# Step 2 - Create the Required Morpheus Cypher Secrets

Navigate to:

```text
Tools
    └── Cypher
```

Create the following Cypher secrets using the exact key names shown below.

| Cypher Key | Description |
|------------|-------------|
| `secret/access-key` | OpsRamp Access Key |
| `secret/secret-key` | OpsRamp Secret Key |
| `secret/url` | OpsRamp Gateway or Server URL |
| `secret/Integration-id` | OpsRamp Integration ID |
| `secret/client-id` | OpsRamp Client ID (Windows only) |
| `secret/opsramp/linux/agent-download-url` | Download URL of the uploaded Linux agent package |
| `secret/opsramp/windows/agent-download-url` | Download URL of the uploaded Windows agent package |

> Contact your OpsRamp administrator to obtain the required credentials.

---

# Step 3 - Configure the Git Integration

Navigate to:

```text
Provisioning
    └── Code
        └── Integrations
```

Click **Add** and select **Git Repository**.

Configure the repository using the following values.

| Field | Value |
|------|------|
| Name | cloudops-service-catalogs |
| Git URL | https://github.com/HPE/cloudops-service-catalogs.git |
| Branch | main |
| Username | GitHub Username |
| Password / Personal Access Token | GitHub Personal Access Token |
| Enable Git Caching | Enabled |

Click **Save**.

---

# Step 4 - Configure the Repository Import Settings

Navigate to:

```text
Provisioning
    └── Code
        └── Repositories
```

Open the repository:

```text
cloudops-service-catalogs
```

Click **Edit** and configure the repository using the following values.

| Field | Value |
|------|------|
| Import/Export | Manual Import |
| Path | Leave empty |

Click **Save Changes**.

> **Note:** Configuring the repository for **Manual Import** and leaving the **Path** field empty allows you to browse the repository structure and selectively import the required `.scribe` resources.

---

# Step 5 - Import the Exported Resources

Navigate to:

```text
Provisioning
    └── Code
        └── Repositories
```

Open:

```text
cloudops-service-catalogs
```

Browse to the VMaaS export directory corresponding to the deployment model you want to import.

### Linux Custom

```text
vmaas/
└── exports/
    └── linux-custom/
```

### Linux T-Shirt

```text
vmaas/
└── exports/
    └── linux-tshirt/
```

### Windows Custom

```text
vmaas/
└── exports/
    └── windows-custom/
```

### Windows T-Shirt

```text
vmaas/
└── exports/
    └── windows-tshirt/
```

Import every `.scribe` resource contained within the selected solution directory.

For each resource:

1. Select the `.scribe` file.
2. Click the **Settings (⚙)** menu.
3. Select **Import Resource**.
4. Wait for the import to complete successfully.

Repeat the process until all resources have been imported.

---

# Step 6 - Verify Imported Resources

After the import completes, verify that the required resources are available within Morpheus.

## Automation

Navigate to:

```text
Library
    └── Automation
```

Verify that the following resources have been imported successfully.

- Tasks
- Workflows

---

## Forms

Navigate to:

```text
Library
    └── Forms
```

Verify that the following resources have been imported successfully.

- Forms
- Option Lists

If all resources are present, continue to the post-import configuration steps.

# Step 7 - Upload Virtual Images

Navigate to:

```text
Library
    └── Virtual Images
```

Upload the required Linux and Windows virtual machine images.

Assign the following labels to the uploaded images.

| Operating System | Required Label |
|------------------|----------------|
| Ubuntu Linux | `linux` |
| Windows Server | `MSFT WIN SRV` |

These labels are used by the VM provisioning forms to populate the available operating system images.

---

# Step 8 - Update Option Lists

Navigate to:

```text
Library
    └── Forms
        └── Option Lists
```

Edit the following Option Lists.

- `Lin-virtual-images`
- `Win-Virtual Images`

Replace the `<MORPHEUS_MANAGER>` placeholder in the **Source URL** with the IP address or hostname of your Morpheus appliance.

Example:

```text
https://<MORPHEUS_MANAGER>/api/virtual-images?imageType=qcow2
```

becomes

```text
https://<your-morpheus-host>/api/virtual-images?imageType=qcow2
```

Save the changes.

---

# Step 9 - Create Service Plans

Service Plans must be created before creating the Catalog Items. The created plans are used to populate the **Plan** field within the VM provisioning forms.

Navigate to:

```text
Administration
    └── Plans & Pricing
```

Click **Add** and select **Service Plan**.

Configure the Service Plan using values appropriate for your environment.

Recommended settings:

| Field | Value |
|------|------|
| Name | A descriptive plan name (for example: `2 CPU - 4 GB Memory`) |
| Active | Enabled |
| Provision Type | KVM |
| Display Order | As desired |
| Default Storage | Optional |
| Memory | According to the plan |
| Core Count | According to the plan |
| Cores Per Socket | According to the plan |

Click **Save Changes**.

Repeat these steps to create additional service plans for the VM sizes you want to offer.

> **Note:** These Service Plans populate the **Plan** selection within the VM provisioning catalog forms.

---

# Step 10 - Create Catalog Items

Navigate to:

```text
Library
    └── Blueprints
        └── Catalog Items
```

Click **Add** and select **Instance**.

Create the following Catalog Items.

- Linux VM Provision - Custom
- Linux VM Provision - T-Shirt
- Windows VM Provision - Custom
- Windows VM Provision - T-Shirt

## Step 10.1 - Create the Linux VM Provision - Custom Catalog Item

Navigate to:

```text
Library
    └── Blueprints
        └── Catalog Items
```

Click **Add** and select **Instance**.

### General

Configure the Catalog Item using the following values.

| Field | Value |
|------|------|
| Name | Linux VM Provision - Custom |
| Visibility | Public |

All remaining fields can be configured as required for your environment.

Click **Configure**.

---

### Instance Configuration

Configure the instance using values appropriate for your environment.

| Field | Value |
|------|------|
| Type | HVM |
| Group | Select any valid Group |
| Cloud | Select any valid Cloud |
| Environment | Select any valid Environment |
| Label | `linuxonly` |

Click **Next**.

---

### Configuration

Complete the configuration wizard using values appropriate for your environment.

Temporary values may be selected during creation, as these will be overridden by the custom form during provisioning.

Click **Next**.

---

### Automation

Select the following workflow.

| Field | Value |
|------|------|
| Workflow | `WF-Linux-OpsRampAgentInstallation-PostProvisioning` |

> **Note:** Selecting this workflow is mandatory. It installs and configures the OpsRamp Agent after the virtual machine has been provisioned.

Click **Next**.

---

### Review

Review the configuration and continue.

After completing the wizard, the generated Instance Configuration JSON will be displayed.

---

### Attach the Custom Form

Select the following form.

| Field | Value |
|------|------|
| Form | `Linux VM Provision-Custom` |

---

### Update the Instance Configuration

Modify the generated Instance Configuration JSON as follows.

#### Image

Replace the static image identifier with the custom form variable.

```json
"imageId": <%=customOptions.Image%>,
```

#### VM Name

Replace both the **name** and **hostName** fields.

```json
"name": "<%=customOptions.vmName%>",
"hostName": "<%=customOptions.vmName%>",
```

These values allow the Catalog Item to use the values entered by the user during provisioning.

Click **Save**.

---

### Verify

Navigate to:

```text
Provisioning
    └── Catalog
```

Verify that the **Linux VM Provision - Custom** Catalog Item is available and can be successfully ordered.

## Step 10.2 - Create the Linux VM Provision - T-Shirt Catalog Item

Navigate to:

```text
Library
    └── Blueprints
        └── Catalog Items
```

Click **Add** and select **Instance**.

### General

Configure the Catalog Item using the following values.

| Field | Value |
|------|------|
| Name | Linux VM Provision - T-Shirt |
| Visibility | Public |

All remaining fields can be configured as required for your environment.

Click **Configure**.

---

### Instance Configuration

Configure the instance using values appropriate for your environment.

| Field | Value |
|------|------|
| Type | HVM |
| Group | Select any valid Group |
| Cloud | Select any valid Cloud |
| Environment | Select any valid Environment |
| Label | `linuxonly` |

Enter a temporary virtual machine name.

Click **Next**.

---

### Configuration

Complete the configuration wizard using values appropriate for your environment.

Select any available Service Plan and the uploaded Linux Virtual Image.

These values are temporary and will be overridden by the Catalog Form during provisioning.

Click **Next**.

---

### Automation

No workflow is required for the Linux T-Shirt Catalog Item.

Click **Next**.

---

### Review

Review the configuration and continue.

After completing the wizard, the generated Instance Configuration JSON will be displayed.

---

### Attach the Form

Select the following form.

| Field | Value |
|------|------|
| Form | `Linux-VM-Provision-t-shirt` |

---

### Update the Instance Configuration

Modify the generated Instance Configuration JSON as follows.

#### VM Name

Replace both the **name** and **hostName** fields.

```json
"name": "<%=customOptions.vmName%>",
"hostName": "<%=customOptions.vmName%>",
```

#### Service Plan

Replace the static plan identifier with the T-Shirt form variable.

```json
"plan": {
  "id": <%=customOptions.tshirtSL%>,
```

This allows the Service Plan to be selected dynamically from the T-Shirt sizing options presented in the Catalog Form.

Click **Save**.

---

### Verify

Navigate to:

```text
Provisioning
    └── Catalog
```

Verify that the **Linux VM Provision - T-Shirt** Catalog Item is available and can be successfully ordered.

## Step 10.3 - Create the Windows VM Provision - Custom Catalog Item

Navigate to:

```text
Library
    └── Blueprints
        └── Catalog Items
```

Click **Add** and select **Instance**.

### General

Configure the Catalog Item using the following values.

| Field | Value |
|------|------|
| Name | Windows VM Provision - Custom |
| Visibility | Public |

All remaining fields can be configured as required for your environment.

Click **Configure**.

---

### Instance Configuration

Configure the instance using values appropriate for your environment.

| Field | Value |
|------|------|
| Type | HVM |
| Group | Select any valid Group |
| Cloud | Select any valid Cloud |
| Environment | Select any valid Environment |
| Label | `windowsonly` |

Enter a temporary virtual machine name.

Click **Next**.

---

### Configuration

Complete the configuration wizard using values appropriate for your environment.

Select any available Service Plan and the uploaded Windows Virtual Image.

These values are temporary and will be overridden by the Catalog Form during provisioning.

Click **Next**.

---

### Automation

Select the following workflow.

| Field | Value |
|------|------|
| Workflow | `WF-Windows-OpsRampAgentInstallation-PostProvisioning` |

> **Note:** Selecting this workflow is mandatory. It installs and configures the OpsRamp Agent after the virtual machine has been provisioned.

Click **Next**.

---

### Review

Review the configuration and continue.

After completing the wizard, the generated Instance Configuration JSON will be displayed.

---

### Attach the Custom Form

Select the following form.

| Field | Value |
|------|------|
| Form | `Master-Windows VM Provisioning - Custom` |

---

### Update the Instance Configuration

Modify the generated Instance Configuration JSON as follows.

#### Image

Replace the static image identifier with the custom form variable.

```json
"imageId": <%=customOptions.vm_image%>,
```

#### VM Name

Replace both the **name** and **hostName** fields.

```json
"name": "<%=customOptions.vmname%>",
"hostName": "<%=customOptions.vmname%>",
```

These values allow the Catalog Item to use the values entered by the user during provisioning.

Click **Save**.

---

### Verify

Navigate to:

```text
Provisioning
    └── Catalog
```

Verify that the **Windows VM Provision - Custom** Catalog Item is available and can be successfully ordered.

## Step 10.4 - Create the Windows VM Provision - T-Shirt Catalog Item

Navigate to:

```text
Library
    └── Blueprints
        └── Catalog Items
```

Click **Add** and select **Instance**.

### General

Configure the Catalog Item using the following values.

| Field | Value |
|------|------|
| Name | Windows VM Provision - T-Shirt |
| Visibility | Public |

All remaining fields can be configured as required for your environment.

Click **Configure**.

---

### Instance Configuration

Configure the instance using values appropriate for your environment.

| Field | Value |
|------|------|
| Type | HVM |
| Group | Select any valid Group |
| Cloud | Select any valid Cloud |
| Environment | Select any valid Environment |
| Label | `windowsonly` |

Enter a temporary virtual machine name.

Click **Next**.

---

### Configuration

Complete the configuration wizard using values appropriate for your environment.

Select any available Service Plan and the uploaded Windows Virtual Image.

These values are temporary and will be overridden by the Catalog Form during provisioning.

Click **Next**.

---

### Automation

No workflow is required for the Windows T-Shirt Catalog Item.

Click **Next**.

---

### Review

Review the configuration and continue.

After completing the wizard, the generated Instance Configuration JSON will be displayed.

---

### Attach the Form

Select the following form.

| Field | Value |
|------|------|
| Form | `Windows-VM-Provision-t-shirt` |

---

### Update the Instance Configuration

Modify the generated Instance Configuration JSON as follows.

#### VM Name

Replace both the **name** and **hostName** fields.

```json
"name": "<%=customOptions.vmname%>",
"hostName": "<%=customOptions.vmname%>",
```

#### Service Plan

Replace the static plan identifier with the T-Shirt form variable.

```json
"plan": {
  "id": <%=customOptions.tshirtS%>,
```

This allows the Service Plan to be selected dynamically from the T-Shirt sizing options presented in the Catalog Form.

Click **Save**.

---

### Verify

Navigate to:

```text
Provisioning
    └── Catalog
```

Verify that the **Windows VM Provision - T-Shirt** Catalog Item is available.

Finally, place a test order from:

```text
Provisioning
    └── Catalog
```

Confirm that:

- The Catalog Item launches successfully.
- The VM provisioning form is displayed correctly.
- The selected T-Shirt Service Plan is applied.
- The virtual machine provisions successfully.

# Step 11 - Validate the VMaaS Deployment

After completing the configuration, validate that each Catalog Item provisions virtual machines successfully.

Navigate to:

```text
Provisioning
    └── Catalog
```

Verify the following Catalog Items are available.

- Linux VM Provision - Custom
- Linux VM Provision - T-Shirt
- Windows VM Provision - Custom
- Windows VM Provision - T-Shirt

Place a test order for each Catalog Item and verify that:

- The Catalog Item launches successfully.
- The appropriate provisioning form is displayed.
- The selected Service Plan is applied.
- The selected Virtual Image is used.
- The virtual machine is provisioned successfully.
- For the Custom Catalog Items, the appropriate OpsRamp Agent installation workflow executes successfully.
- The provisioned virtual machine appears in Morpheus.
- The OpsRamp Agent is installed and configured successfully on the provisioned virtual machine.

Successful completion of these validation steps confirms that the VMaaS Reference Architecture has been imported and configured correctly.

---

# Copyright

Copyright © 2026 Hewlett Packard Enterprise Development LP.

All rights reserved.