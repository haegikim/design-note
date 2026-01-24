---
name: Frontend Refactoring Prompter
description: Generates a structured prompt to guide an AI in refactoring Flutter code.
---

# Frontend Refactoring Prompter

This skill analyzes the Flutter codebase for large files and long methods to identify refactoring candidates.

## Capability

- Scans `.dart` files for size (> 300 lines).
- Scans for long methods (> 60 lines) using heuristic analysis.
- Generates a refactoring prompt with code context.

## Prerequisites

- `dart` installed (usually part of Flutter).

## Usage

Run the script from the root of the workspace:

```bash
python .agent/skills/frontend_refactoring_prompter/scripts/prompt_gen_flutter_refactoring.py <frontend_directory>
```

Example:

```bash
python .agent/skills/frontend_refactoring_prompter/scripts/prompt_gen_flutter_refactoring.py mobile
```
