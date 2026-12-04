---
title: setup
layout: doc
parent: Command reference
nav_order: 19
permalink: /docs/commands/setup/
description: First-run provisioning that checks prerequisites, installs Hive's services, and enrolls the current project.
---

# hive setup

Provisions a machine for Hive. It checks prerequisites, provisions Hive's managed
agent skills and dependencies, enrolls the current project, and installs the
daemon, PR babysitter, and web service. Run it after installing Hive.

In a terminal, setup previews its changes and asks for one confirmation. A
provisioning run with `--json` or without a terminal needs `--yes`. Without it,
the run reports `consent_required` and exits before provisioning. A
diagnostic run with `--no-bootstrap` can run without confirmation.

## Usage

```bash
hive setup [--yes] [--no-service] [--no-bootstrap] [--no-init] [--json]
```

## Options

| Flag | What it does |
|------|--------------|
| `--yes` | Confirm the complete setup plan without a prompt. Required for provisioning with `--json` or without a terminal. |
| `--no-service` | Run the other setup phases and report the web service's observed state. |
| `--no-bootstrap` | Diagnose only. Runs the checks and provisions nothing. |
| `--no-init` | Do not enroll the current project. |
| `--json` | Print one versioned `hive-setup.v1` JSON document. |

## What it does

1. Runs diagnostics on the tools Hive needs: Ruby, git, the Claude and Codex
   CLIs, Node/npm, QMD, and SQLite.
2. Provisions Hive's managed agent skills for your configured agents.
3. Installs QMD if it is missing, and installs or refreshes the web app bundle.
4. Enrolls the current project, unless `--no-init` is set.
5. Installs the daemon and the PR babysitter services.
6. Installs and starts the Hive web service, unless `--no-service` is set.

In a terminal, setup also offers once to import your personal MCP servers. See
[`hive mcp`]({{ '/docs/commands/mcp/' | relative_url }}).

By default the web UI listens on loopback at `http://127.0.0.1:4567`. LAN,
public, or Tailscale exposure requires separate operator configuration.

## Machine output and service readiness

The [hive-setup.v1 schema](https://github.com/ivankuznetsov/hive/blob/v0.8.0/schemas/hive-setup.v1.json)
defines the effective `url`, `mode`, per-step `phases`, and observed `service`
state. The setup modes are `managed_service`, `service_opt_out`, and
`diagnose_only`. When the service was observed, the document reports whether
the manager is available, whether the service is installed, enabled, and
running, and whether its local health check reports `ready`.

On Linux without a systemd user manager, setup can succeed with
`readiness: "manager_unavailable"` and the service lifecycle flags set to false.
Run `hive web` in the foreground on that host, or enable systemd if you use WSL.
A failed install or a running service that fails its health probe makes setup
exit nonzero. Inspect the service with `hive web status --json`. If setup
reports a customized or drifted unit, use `hive web install --force` when you
intend to replace it.

## Examples

```bash
# First run: review the plan and confirm once
hive setup

# Scripted core provisioning, without enrolling the current project
hive setup --no-init --yes --json

# Check prerequisites and change nothing
hive setup --no-bootstrap --json

# Provision everything except the web service
hive setup --no-service --yes
```

To manage the web service afterwards, see
[`hive web`]({{ '/docs/commands/web/' | relative_url }}). To enroll more projects,
see [`hive init`]({{ '/docs/commands/init/' | relative_url }}).
