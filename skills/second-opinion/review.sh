#!/bin/sh
# A second opinion from an OpenAI model through the Codex CLI, billed to your ChatGPT plan.
# Read-only: Codex runs in an empty temporary folder and writes nothing.
# Usage: review.sh <brief.md> <answer.md> [image.png ...]
set -eu

[ $# -ge 2 ] || { echo "usage: $0 <brief.md> <answer.md> [image.png ...]" >&2; exit 2; }
brief=$1
out=$2
shift 2

# Codex: $CODEX_BIN, else `codex` on PATH, else the copy bundled with the ChatGPT desktop app (macOS).
codex=${CODEX_BIN:-$(command -v codex || echo /Applications/ChatGPT.app/Contents/Resources/codex-cli/bin/codex)}
[ -x "$codex" ] || { echo "Codex not found at $codex; install the Codex CLI or set CODEX_BIN" >&2; exit 1; }
[ -f "$brief" ] || { echo "brief not found: $brief" >&2; exit 1; }
[ ! -e "$out" ] || { echo "$out already exists; choose another name" >&2; exit 1; }

# An empty throwaway folder: the reviewer sees only the brief and the images, never your repository.
work=$(mktemp -d)
set -- "$@" __end__
while [ "$1" != __end__ ]; do
  [ -f "$1" ] || { echo "image not found: $1" >&2; exit 1; }
  set -- "$@" -i "$1"
  shift
done
shift

# OPENAI_API_KEY is removed on purpose: with a key Codex bills the paid API instead of your ChatGPT plan.
# Model and effort are always stated, because the Codex default effort can be low.
env -u OPENAI_API_KEY "$codex" exec --skip-git-repo-check --ephemeral -s read-only \
  -m "${REVIEW_MODEL:-gpt-6.2-astra}" -c "model_reasoning_effort=\"${REVIEW_EFFORT:-high}\"" \
  -C "$work" "$@" -o "$out" <"$brief" >"$work/log.txt" 2>&1 ||
  { tail -20 "$work/log.txt" >&2; echo "Codex failed; full log: $work/log.txt" >&2; exit 1; }

[ -s "$out" ] || { echo "Codex finished without an answer; log: $work/log.txt" >&2; exit 1; }
# The session header proves which model answered; asked directly, a model may not know its own name.
grep -E '^(model|reasoning effort|sandbox):' "$work/log.txt"
echo "saved $out"
