---
title: new
layout: doc
parent: Command reference
nav_order: 2
permalink: /docs/commands/new/
description: Create a task in the entry stage of a Hive workflow.
---

# hive new

Creates a task in the first stage of the selected workflow. Hive saves your
text in the entry stage's `state_file`, assigns the task a stable slug, and
commits it to the project's Hive state branch.

## Usage

```bash
hive new <project> [--workflow ID] [--idempotency-key KEY] [--json] <text...>
```

`<project>` must already be registered with
[`hive init`]({{ '/docs/commands/init/' | relative_url }}). Hive uses the project's
default workflow unless you select a built-in, installed, or project-authored
workflow with `--workflow ID`. Quote the task text to pass it as one argument.

## Options

| Flag | What it does |
|------|--------------|
| `--workflow ID` | Select the workflow for this task. See [Custom workflows](/docs/custom-workflows/) to define one. |
| `--idempotency-key KEY` | Return the original task on a retry with the same input and resolved workflow. Reusing the key with different input fails. |
| `--depends-on TASK` | Hold daemon advancement until a prerequisite reaches the configured gate. Repeat the flag to require all listed tasks to reach `9-done` without stacking their branches. |
| `--base BRANCH` | Choose the GitHub base branch for workflows that use a worktree and hand off a draft pull request. |
| `--json` | Emit one `hive-new.v1` JSON document to stdout on success or failure in Hive v0.8.0. |

## What happens

- A readable slug is derived from your text (e.g. `add-inbox-filter-260603-abcd`).
- The built-in `coding` workflow starts at `1-inbox/<slug>/idea.md`. A custom
  workflow with `name: brief` and `state_file: brief.md` in its first stage
  starts at `1-brief/<slug>/brief.md`.
- Hive generates a display name in the background. Use the slug to look up
  the same task after it moves to another stage.

An enrolled daemon can advance a ready task automatically. For manual
operation, check the workflow-specific `next:` hint in the capture summary.
The JSON result includes `slug`, `workflow`, `current_stage`, and `next_action`.

## Examples

```bash
# Capture an idea into the "hive" project
hive new hive "Add a filter to the inbox view so I can hide done tasks"

# Capture a quick bug report
hive new myapp "OAuth login redirects to a blank page on Safari"

# Select the built-in content workflow and return a structured result
hive new myapp --workflow content --json "Draft the release announcement"
```

To capture an idea with images attached, use the new-idea composer inside
[`hive tui`]({{ '/docs/commands/tui/' | relative_url }}) (press `n`), which
supports pasting and drag-dropping image files.
