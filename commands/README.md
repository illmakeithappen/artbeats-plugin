# `commands/` — plugin slash commands

Slash commands the plugin exposes. Auto-discovered.

## Anticipated commands

Directory stubs only for now.

| Command | Role |
|---|---|
| `/queue` | Show the open comment queue. Pulls from `../fixtures/comments.json` today; from the hosted comment-queue MCP later. |
| `/stage <comment-id>` | Stage the Resolve mutation for a single mechanical comment on a duplicated timeline. |
| `/audit <comment-id>` | Show the audit trail for a comment — duplicated timeline name, applied marker, who confirmed, when. |

Names and shape will firm up once the workflow demos in front of Nica / Joni. Do not lock these in before the first end-to-end run with Florian.
