---
name: Backend Test Gen Prompter
description: Generates a structured prompt to guide an AI in writing tests for uncovered code.
---

# Test Gen Prompter

This skill runs a coverage analysis (similar to Test Coverage Expert) but formats the output specifically as a structured prompt. You can paste this prompt into an LLM chat (or use it directly) to request generated tests.

## Capability

- Runs `pytest` with coverage.
- extracting the exact source code lines that are missing coverage.
- Outputs a ready-to-use prompt including context and instructions for writing the missing tests.

## Usage

Run the script from the root of the workspace:

```bash
python .agent/skills/test_gen_prompter/scripts/prompt_gen.py <backend_directory>
```

Example:

```bash
backend/.venv/bin/python .agent/skills/test_gen_prompter/scripts/prompt_gen.py backend
```
