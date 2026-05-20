# `skills/` — plugin skills

German-native skills the artbeats plugin ships. Auto-discovered by the plugin loader from this directory (one folder per skill, each with a `SKILL.md`).

## What v1 ships

| Skill | Role |
|---|---|
| `resolve-integration` | Orientation skill for Nica's first contact with the DaVinci Resolve integration. Prerequisites check (DVR running? External Scripting set to Local? Studio edition?), mental model of how the MCP talks to Resolve, safe read-only entry commands, four task clusters (research / orientation / channel-merge / technical) with concrete prompt examples, source-safety reassurance, Blackmagic API gaps, prompt templates, tonality guidance. |

## Anticipated, not yet shipped

Real skills land as the dependent capabilities mature. Tracking what we've sketched:

| Skill | Role | Blocked on |
|---|---|---|
| `comment-triage` | Read the comment queue (from the hosted artbeats MCP). Classify each comment as mechanical vs. judgment-call. German NLU. | Hosted `artbeats` MCP exported via plugin (needs external-user JWT). |
| `resolve-mutation-staging` | For mechanical comments, produce a Resolve mutation against a duplicated timeline. Records a post-mutation marker linking comment → edit. | Decision to re-introduce spine-mediated Resolve mutation discipline (currently dropped per ADR 0006). |
| `transcript-lookup` | Find a frame from a transcript phrase. Powers comments like "when he says 'Holzspielzeuge'" and any other transcript-anchored operation. | Whisper integration on the spine side; transcript storage shape. |
| `research-assistant` | For judgment-call comments — B-roll candidate search, music search, related-shot pull. The agent acts as research support rather than executor. | Library / archive integrations (Artlist, Epidemic Sound, local archive index). |

## Voice

German throughout — Jonathan and Nica are German-native, the product surface is German. Where a skill needs to surface English (internal logging, error trace), keep it inside the skill boundary; the user-facing surface stays German.
