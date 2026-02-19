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

# Subagent Workflow Rules
- Subagent-Driven Execution: Use subagents for multi-step implementation/review tasks when work can be split independently.
- Immediate Decision Escalation: If any subagent blocks on a decision, post a direct numbered choice prompt in the main thread immediately.
- Main-Thread Routing: Treat main-thread user replies as the source of truth; explicitly forward that answer to the waiting subagent.
- Task Exit Hygiene: At each task exit, ensure no stale background processes remain and run `scripts/task_exit_cleanup.sh`.
- Verification-Fix Cycle: For each planned task, run tests, capture failures, implement minimal fix, rerun tests, and only then mark done.

# Pilot Branch Context
- Primary implementation branch: `feature/real-user-pilot`
- Worktree used for pilot work: `.worktrees/real-user-pilot/`
- If direct push fails with remote unpacker error on mounted Windows bare repo, use safe fallback:
  - `git --git-dir=/mnt/e/git-origin/design-note.git fetch <local-path> feature/real-user-pilot:refs/heads/feature/real-user-pilot`
  - Then `git -C <local-path> fetch origin` and verify `status -sb` is synchronized.
