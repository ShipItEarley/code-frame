#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

require_file() {
  local path="$1"
  if [[ ! -f "$ROOT/$path" ]]; then
    echo "Missing required file: $path" >&2
    return 1
  fi
}

require_dir() {
  local path="$1"
  if [[ ! -d "$ROOT/$path" ]]; then
    echo "Missing required directory: $path" >&2
    return 1
  fi
}

require_text() {
  local path="$1"
  local text="$2"
  if ! grep -Fq -- "$text" "$ROOT/$path"; then
    echo "Missing expected text in $path: $text" >&2
    return 1
  fi
}

normalize_runtime_names() {
  sed \
    -e 's/AGENTS\.md/RUNTIME.md/g' \
    -e 's/CLAUDE\.md/RUNTIME.md/g' \
    -e 's/Codex/RUNTIME/g' \
    -e 's/Claude Code/RUNTIME/g' \
    -e 's/Claude/RUNTIME/g' \
    "$1"
}

require_file ".agents/skills/agent-feature/SKILL.md"
require_file ".claude/skills/agent-feature/SKILL.md"
require_file "context/current-agent-run.md"
require_dir "context/agent-runs"
require_file "context/agent-runs/.gitkeep"

for runtime in .agents .claude; do
  skill="$runtime/skills/agent-feature/SKILL.md"
  require_text "$skill" 'name: agent-feature'
  require_text "$skill" '/agent-feature run <issue-slug-or-path>'
  require_text "$skill" 'Accept only prepared local issues from `context/issues/`'
  require_text "$skill" 'Always run a short research pass first'
  require_text "$skill" 'Evidence-first TDD'
  require_text "$skill" 'No commits happen before explicit chat approval'
  require_text "$skill" 'QA agent returns PASS'
  require_text "$skill" 'Reviewer agent returns READY'
  require_text "$skill" 'context/agent-runs/{timestamp}-{issue-slug}/'
  require_text "$skill" 'run.md'
  require_text "$skill" 'research.md'
  require_text "$skill" 'plan.md'
  require_text "$skill" 'verification.md'
  require_text "$skill" 'review.md'
done

for template in \
  ".agents/skills/to-issues/templates/issue.md" \
  ".claude/skills/to-issues/templates/issue.md"; do
  require_text "$template" '## Agent Readiness'
  require_text "$template" '- **Risk Class**: low | medium | high'
  require_text "$template" '- **Allowed Side Effects**:'
  require_text "$template" '- **Autonomous QA Expectations**:'
  require_text "$template" '- **Partial Completion Policy**:'
done

agents_norm="$(mktemp)"
claude_norm="$(mktemp)"
trap 'rm -f "$agents_norm" "$claude_norm"' EXIT
normalize_runtime_names "$ROOT/.agents/skills/agent-feature/SKILL.md" > "$agents_norm"
normalize_runtime_names "$ROOT/.claude/skills/agent-feature/SKILL.md" > "$claude_norm"
diff -u "$agents_norm" "$claude_norm"

echo "agent-feature checks passed"
