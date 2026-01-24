---
name: Backend Refactoring Prompter
description: Generates a structured prompt to guide an AI in refactoring complex code.
---

# Backend Refactoring Prompter

This skill creates a structured prompt populated with the actual complex code found by the analysis.

## Capability

- Runs `radon` analysis.
- Extracts code snippets for high-complexity functions.
- Formats everything into a Refactoring Request prompt.

## usage

Run the script from the root of the workspace:

```bash
python .agent/skills/backend_refactoring_prompter/scripts/prompt_gen_refactoring.py <backend_directory>
```

Example:

```bash
backend/.venv/bin/python .agent/skills/backend_refactoring_prompter/scripts/prompt_gen_refactoring.py backend
```
