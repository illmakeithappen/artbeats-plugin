# `agents/` — artbeats plugin agents

V1 ships **no agents**. The plugin's user-facing surface is the `resolve` MCP plus the `resolve-integration` skill (in `../skills/`).

## Why no agent in v1

An earlier draft of this plugin shipped a feedback-queue PM agent that talked to a hosted `artbeats` MCP. That MCP is in production but currently only auth-scoped for the project owner — external users (the audience of this plugin) can't reach it yet. Shipping the agent without its dependent MCP would leave it inert.

The agent rejoins this directory once external-user auth lands on the hosted MCP.

## Future agents (plausible, not committed)

- **Delivery agent** — final-handoff checklist when a project hits DELIVERED state.
- **Classifier agent** — owns an empirical feedback-tier classifier once enough labelled data accumulates.
- **Cross-project research agent** — searches precedent across projects.

None ship until the dependent capabilities exist.

## File shape (when agents return)

Agent files use YAML frontmatter (`name`, `description`, `tools`) plus the system-prompt body. Same shape as Anthropic's `financial-services` reference plugin.
