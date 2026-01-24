---
name: Test Coverage Expert
description: Identifies parts of the codebase that are not covered by automated tests.
---

# Test Coverage Expert

This skill helps you identify gaps in test coverage within the backend codebase.

## Capability
- Runs `pytest` with coverage analysis.
- Generates a detailed report of missing test coverage.
- Lists specific files and line numbers that need testing.

## Prerequisites
- `pytest`
- `pytest-cov`

You can install them via:
```bash
pip install pytest pytest-cov
```

## Usage

Run the auditor script from the root of the workspace (or adjust paths):

```bash
python .agent/skills/test_coverage_expert/scripts/find_uncovered.py <backend_directory>
```
