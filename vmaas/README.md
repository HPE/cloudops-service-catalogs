# VMaaS (Virtual Machine as a Service)

This directory contains all resources required to deploy the VMaaS (Virtual Machine as a Service) solution.

The repository is organized into two approaches for creating and maintaining VMaaS resources in Morpheus.

---

## Repository Structure

```text
vmaas/
├── exports/
├── manual/
└── README.md
```

---

## exports/

Contains resources exported directly from Morpheus using the native Library Code export feature.

These exported `.scribe` files preserve the original Morpheus resource definitions and can be imported back into Morpheus.

Examples include:

- Catalog Items
- Forms
- Option Lists
- Tasks
- Workflows

Refer to `exports/README.md` for details on importing, configuring, and validating these resources.

---

## manual/

Contains manually maintained resources and documentation.

This section is intended for source-controlled scripts and files that are easier to review and maintain outside of Morpheus exports.

Examples include:

- Linux shell scripts
- Windows PowerShell scripts
- Manual Task creation
- Manual Workflow creation
- Supporting documentation
- Implementation guidance

Refer to `manual/README.md` for details.

---

## Which approach should I use?

Choose the approach based on your use case.

| Approach | Recommended When |
|----------|-------------------|
| **exports** | You want to preserve native Morpheus resources and import them into another Morpheus environment. |
| **manual** | You want readable, version-controlled scripts and documentation that can be maintained independently of Morpheus exports. |

---

## Notes

- Exported resources are stored in `.scribe` format.
- Sensitive information has been removed from exported resources.
- Secrets are referenced through Morpheus Cypher wherever applicable.
- Environment-specific values (such as URLs, IDs, or image references) should be reviewed and updated before importing into another environment.
- For detailed implementation instructions, refer to the README files under the respective directories.

---

## Copyright

Copyright © 2026 Hewlett Packard Enterprise Development LP.

All rights reserved.