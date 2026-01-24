---
name: Frontend Test Gen Prompter
description: Generates a structured prompt to guide an AI in writing tests for uncovered code.
---

# Frontend Test Gen Prompter

This skill creates a structured prompt for generating Flutter tests based on coverage gaps.

## Capability

- Runs `flutter test --coverage`.
- Parses `lcov.info` to find uncovered lines.
- Outputs a ready-to-use prompt including context and instructions for writing the missing tests.

## Usage

Run the script from the root of the workspace:

```bash
python .agent/skills/frontend_test_gen_prompter/scripts/prompt_gen_flutter.py <mobile_directory>
```

Example:

```bash
python .agent/skills/frontend_test_gen_prompter/scripts/prompt_gen_flutter.py mobile
```
