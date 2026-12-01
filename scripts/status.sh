#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
SCRIPT_REPO="$(dirname -- "$SCRIPT_DIR")"
REPO="${AI_DOTFILES_DIR:-$SCRIPT_REPO}"; KNOWLEDGE="${KNOWLEDGE_DIR:-$HOME/knowledge}"
[[ -d "$REPO/.git" ]] || { echo "ai-dotfiles não encontrado: $REPO" >&2; exit 1; }
show_repo() {
  local label="$1" dir="$2"; echo "=== $label ($dir) ==="
  if [[ -d "$dir/.git" ]]; then
    git -C "$dir" status -sb
    if [[ "$label" == ai-dotfiles ]]; then git -C "$dir" diff -- codex/AGENTS.md codex/agents hermes skills shell/codex-herdr.sh; else git -C "$dir" status --short -- AI/; fi
  else echo "Repositório ausente."; fi; echo
}
show_repo ai-dotfiles "$REPO"; show_repo knowledge "$KNOWLEDGE"
compare() { local a="$1" b="$2"; if [[ -f "$a" && -f "$b" ]]; then cmp -s "$a" "$b" && echo "IGUAL $a" || echo "DIFERENTE $a <-> $b"; elif [[ -e "$a" || -e "$b" ]]; then echo "AUSENTE em um lado: $a <-> $b"; fi; }
hermes_commit_skill="$REPO/skills/personal-commit/SKILL.md"
compare "$HOME/.hermes/skills/personal-commit/SKILL.md" "$hermes_commit_skill"
for p in researcher reviewer assistant learning-mentor project-manager tech-lead; do
  profile_dir="$HOME/.hermes/profiles/$p"
  compare "$profile_dir/SOUL.md" "$REPO/hermes/$p/SOUL.md"
  compare "$profile_dir/skills/personal-commit/SKILL.md" "$hermes_commit_skill"
done
for s in project-onboarding feature-development full-review bug-investigation multi-agent-team project-handoff tech-lead-orchestration; do
  compare "$HOME/.hermes/profiles/tech-lead/skills/$s/SKILL.md" "$REPO/skills/$s/SKILL.md"
done
for s in project-onboarding feature-development full-review bug-investigation multi-agent-team project-handoff personal-commit tech-lead-orchestration; do
  compare "$HOME/.agents/skills/$s/SKILL.md" "$REPO/skills/$s/SKILL.md"
  compare "$HOME/.gemini/config/skills/$s/SKILL.md" "$REPO/skills/$s/SKILL.md"
done
compare "$HOME/.codex/AGENTS.md" "$REPO/codex/AGENTS.md"
shopt -s nullglob
for f in "$HOME"/.codex/agents/*.toml; do compare "$f" "$REPO/codex/agents/$(basename "$f")"; done
for f in "$REPO"/codex/agents/*.toml; do compare "$HOME/.codex/agents/$(basename "$f")" "$f"; done
for f in "$HOME"/.gemini/config/agents/*.md; do compare "$f" "$REPO/antigravity/agents/$(basename "$f")"; done
for f in "$REPO"/antigravity/agents/*.md; do compare "$HOME/.gemini/config/agents/$(basename "$f")" "$f"; done
for s in project-onboarding feature-development full-review bug-investigation multi-agent-team project-handoff personal-commit tech-lead-orchestration; do
  a="$HOME/.agents/skills/$s"; b="$REPO/skills/$s"
  if [[ -d "$a" && -d "$b" ]]; then diff -qr --exclude='.git' --exclude='.cache' --exclude='__pycache__' "$a" "$b" || true; elif [[ -e "$a" || -e "$b" ]]; then echo "Skill ausente em um lado: $s"; fi
done
echo "Somente leitura; nenhuma operação Git remota foi executada."
