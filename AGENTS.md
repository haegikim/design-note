# Git Agent Rules
- You are allowed to use the `bash` tool to run git commands.
- When I ask for a "save" or "backup," use `git add .` followed by `git commit -m "message"`.
- Always run `git status` before committing to see what changed.
- If you encounter a merge conflict, list the conflicting files first using `git status` and wait for user guidance.

# Codex Collaboration Rules (Global)
- Decision Prompt Mode (always on): If any agent needs user input, surface it immediately to the user as a direct choice prompt and pause dependent work until answered.
- Routing Rule: User replies to decision prompts in the main thread must be forwarded to the correct agent session explicitly; do not assume replies in other agent views are routed automatically.
- Heartbeat Rule (always on): Provide status updates at least every 2 minutes while work is in progress, including:
  - active agent(s)
  - blocked agent(s)
  - pending user decisions
- Default-on-Block Rule: For low-risk implementation choices, apply the pre-agreed default when possible and log the assumption in the update. For high-impact choices, ask explicitly.
- Task Exit Cleanup (mandatory): Run `scripts/task_exit_cleanup.sh` at the end of every task before claiming task completion.
- Phase Exit Snapshots (mandatory): Capture frontend snapshot artifacts at each phase exit under `output/playwright/phase-<N>/` before moving to the next phase.
