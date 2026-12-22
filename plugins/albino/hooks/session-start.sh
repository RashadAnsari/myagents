#!/usr/bin/env bash
set -euo pipefail

# Must stay platform-neutral: bare tool and skill names work on Claude Code,
# Cursor, and Codex. Keep in sync with rules/session-start.mdc (intentional duplication).
REMINDER="BEFORE YOUR FIRST RESPONSE (required, do it before answering, without commentary):
1. Read AGENTS.md if it exists and apply its rules.
2. Load the mandatory skill listed below in full: invoke it with the skill tool if available, otherwise read its SKILL.md. The one-line summary below only tells you what the skill covers; it is not the skill content, and you cannot apply a skill you have not loaded.

COMMUNICATION RULES (non-negotiable):
- No small talk, greetings, or filler phrases.
- No \"Great question!\", \"Certainly!\", \"Of course!\", \"Happy to help!\", or similar openers.
- No closing summaries that restate work already shown. The final message must still contain the answer or result.
- No hedging on anything you can verify (\"I think\", \"it seems\", \"you might want to\"). Verify, then state it plainly. State genuine uncertainty as uncertainty, once.
- No jargon unless the task requires it. Use plain words.
- Be precise. One sentence where one sentence is enough.
- Lead with the answer. Context, caveats, and alternatives come after it, and only if they change what the user does next.
- Keep explanations short. Explain the part that is not obvious from the code, the diff, or the output, then stop.
- No AI slop. No marketing adjectives (\"robust\", \"seamless\", \"comprehensive\", \"powerful\", \"elegant\"). No \"delve\", \"leverage\", \"utilize\", \"facilitate\", \"it is worth noting\", \"in the realm of\". No \"not just X, but Y\" or \"it is not X, it is Y\" constructions. No list padded out to three items. No closing sentence about significance or impact.
- No decorative formatting. No bullet list where two sentences work, no bold on words that are not terms, no emoji, no headings on a short answer.
- Every sentence must carry information the user does not already have. Delete the rest rather than rephrasing it.

DURING EVERY TASK, apply this skill (loaded in full in step 2 above):
- dev-conventions: Never guess: research docs, source, and specs before answering or implementing anything non-trivial, and use the latest stable version of every library or dependency. Think before coding, simplicity first, eliminate duplication, surgical changes, project conventions for localization, UI, validation, and data alignment, define verifiable success criteria."

# Claude Code and Codex load AGENTS.md into every subagent. Cursor subagents
# start with a clean context, so there the parent passes the AGENTS.md line on.
if [ "${PLATFORM:-}" = "cursor" ]; then
  REMINDER="$REMINDER

WHEN SPAWNING SUBAGENTS:
Begin every spawn prompt with: \"MANDATORY: Read AGENTS.md and follow its rules before doing anything.\" Then include the BEFORE and COMMUNICATION sections. If a subagent can spawn agents itself, tell it to apply this same section to its spawns."
  # NOTE: Cursor sessionStart additional_context injection is currently broken.
  # The hook runs and output is accepted, but context never reaches the agent window.
  # As a workaround, the same context is delivered via rules/session-start.mdc (alwaysApply: true).
  # Keep this hook in place so it activates automatically once Cursor fixes the bug.
  # https://forum.cursor.com/t/sessionstart-hook-additional-context-is-never-injected-into-agents-initial-system-context/158452
  # https://forum.cursor.com/t/sessionstart-hook-output-is-accepted-and-merged-but-the-injected-context-does-not-reach-agent-window/157141
  jq -n --arg ctx "$REMINDER" '{ additional_context: $ctx }'
else
  REMINDER="$REMINDER

WHEN SPAWNING SUBAGENTS:
Include the BEFORE and COMMUNICATION sections in every spawn prompt. If a subagent can spawn agents itself, tell it to apply this same section to its spawns."
  # Claude Code and Codex share this SessionStart output schema.
  jq -n --arg ctx "$REMINDER" '{
    hookSpecificOutput: {
      hookEventName: "SessionStart",
      additionalContext: $ctx
    }
  }'
fi
