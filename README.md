# Second opinion for Claude Code

A Claude Code skill that gets an independent second opinion on hard decisions from a model of another company (OpenAI, through Codex), next to two Claude opinions, and merges the three.

![How it works](docs/diagram-en.png)

## Why

Every model has blind spots, and a model reviewing its own work shares them. A reviewer from another model family makes different mistakes, so it notices what we miss. In my projects it caught, for example, a website promising "we don't share your data" while voice recordings actually went to a speech recognition service.

The outside model is not a judge. It is one of three opinions, and the final word stays with you.

## How it works

1. **One brief.** Claude writes a self-contained brief: context, decisions already made, constraints, and the shape of the answer.
2. **Three blind opinions on the same brief:**
   - an OpenAI model (GPT-6.2 Astra by default) through Codex, in an empty read-only folder: it sees only the brief, never your code or the conversation;
   - a Claude subagent (Fable for hard work, Opus for lighter checks);
   - the calling Claude session, which writes its own critique before reading the others.
3. **Claude merges them.** Points raised by several models matter most. Points found only by the outside model are checked again against the work.
4. **You decide.**

Use it only for hard things: architecture, design, methods, prompts, important texts. A run takes 5-10 minutes.

## Requirements

- [Claude Code](https://claude.com/claude-code)
- The Codex CLI (`codex` on PATH), or the ChatGPT desktop app for macOS, which bundles it
- A ChatGPT plan with Codex access, signed in to Codex. The script removes `OPENAI_API_KEY` from the environment, so calls go to your plan, not to the paid API.

## Install

```sh
git clone https://github.com/EitanZi/claude-second-opinion.git
mkdir -p ~/.claude/skills
cp -R claude-second-opinion/skills/second-opinion ~/.claude/skills/
```

Claude Code picks the skill up automatically. Ask for "a second opinion" on a hard decision, or let Claude call it on its own when the stakes are high.

Settings (environment variables):

| Variable | Default | Meaning |
|---|---|---|
| `REVIEW_MODEL` | `gpt-6.2-astra` | The outside model |
| `REVIEW_EFFORT` | `high` | Reasoning effort (`medium` is cheaper) |
| `CODEX_BIN` | `codex` on PATH, then the ChatGPT app copy | Path to Codex |

## Privacy

The brief and any images go to OpenAI. The skill tells Claude to check every brief before sending: no keys, passwords, personal or users' data. If the work cannot be judged without private material, it skips the outside review and says so.

## License

MIT
