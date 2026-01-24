---
name: Frontend Design Reviewer
description: Generates a prompt to review Flutter UI code against design guidelines.
---

# Frontend Design Reviewer

This skill scans the Flutter codebase for UI components and generates a prompt that asks an AI to review them against your custom `ui_design_guideline.md`.

## Capability

- Scans `lib` for UI-related files (in `presentation`, `widgets`, or named `*Screen.dart`, etc.).
- Injects the content of `docs/ui_design_guideline.md` into the prompt.
- Generates a file list for the AI to review.

## Usage

Run the script from the root of the workspace:

```bash
python .agent/skills/frontend_design_reviewer/scripts/prompt_gen_design_review.py <frontend_directory> <guideline_file>
```

Example:

```bash
python .agent/skills/frontend_design_reviewer/scripts/prompt_gen_design_review.py mobile docs/ui_design_guideline.md
```
