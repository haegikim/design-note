---
name: Security Audit Prompter
description: Scans code for common security vulnerabilities and generates a review prompt.
---

# Security Audit Prompter

This skill performs a lightweight static analysis of the codebase to identify potential security risks (hardcoded secrets, weak crypto, insecure configurations) and generates a structured prompt for further AI review.

## Capability

- Scans Python (`.py`) and Flutter (`.dart`) files.
- Detects:
  - Hardcoded credentials/secrets.
  - Insecure HTTP usage.
  - Weak hashing algorithms (MD5/SHA1).
  - Dangerous functions (`eval`, `exec`).
  - Debug flags enabled.
- Generates a prompt linking to specific lines in files.

## Usage

Run the script from the root of the workspace:

```bash
python .agent/skills/security_audit_prompter/scripts/audit_security.py <directory>
```

Example:

```bash
# Scan entire project
python .agent/skills/security_audit_prompter/scripts/audit_security.py .

# Scan backend only
python .agent/skills/security_audit_prompter/scripts/audit_security.py backend

# Scan frontend only
python .agent/skills/security_audit_prompter/scripts/audit_security.py mobile
```
