#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
SCRIPT_REPO="$(dirname -- "$SCRIPT_DIR")"
REPO="${AI_DOTFILES_DIR:-$SCRIPT_REPO}"
PROFILES=(researcher reviewer assistant learning-mentor project-manager tech-lead)
SKILLS=(project-onboarding feature-development full-review bug-investigation multi-agent-team project-handoff personal-commit tech-lead-orchestration)
AUTO_YES=0; [[ ${1:-} == --yes ]] && AUTO_YES=1
[[ $# -le 1 ]] || { echo "Uso: $0 [--yes]" >&2; exit 2; }
[[ -d "$REPO/.git" ]] || { echo "Repositório não encontrado: $REPO" >&2; exit 1; }
confirm() { (( AUTO_YES )) && return 0; local a; read -r -p "$1 [s/N] " a; [[ "$a" == s || "$a" == S || "$a" == sim || "$a" == SIM ]]; }
copy_file() {
  local src="$1" dst="$2"
  [[ -f "$src" ]] || { echo "Ausente: $src"; return 0; }
  [[ -e "$dst" ]] && cmp -s "$src" "$dst" && { echo "Igual: $dst"; return 0; }
  if [[ -e "$dst" ]]; then confirm "Sobrescrever $dst (backup será criado)?" || return 0; cp -p "$dst" "$dst.backup-$(date +%Y%m%d-%H%M%S)"; fi
  mkdir -p "$(dirname "$dst")"; install -m 0644 "$src" "$dst"; echo "Exportado: $dst"
}
copy_skill() {
  local src="$1" dst="$2"; [[ -d "$src" ]] || { echo "Skill ausente: $src"; return 0; }
  command -v rsync >/dev/null || { echo "rsync é necessário para filtrar arquivos sensíveis." >&2; return 1; }
  mkdir -p "$dst"
  rsync -a --exclude='.git/' --exclude='.env' --exclude='.env.*' --exclude='!.env.example' --exclude='auth.json' --exclude='credentials.json' --exclude='credentials/' --exclude='secrets/' --exclude='*.db' --exclude='*.db-*' --exclude='*.sqlite' --exclude='*.sqlite3' --exclude='sessions/' --exclude='history/' --exclude='history.jsonl' --exclude='logs/' --exclude='memories/' --exclude='memory/' --exclude='*.log' --exclude='*.pem' --exclude='*.key' --exclude='.cache/' --exclude='__pycache__/' "$src/" "$dst/"
  echo "Skill exportada: $dst"
}
for p in "${PROFILES[@]}"; do copy_file "$HOME/.hermes/profiles/$p/SOUL.md" "$REPO/hermes/$p/SOUL.md"; done
copy_file "$HOME/.codex/AGENTS.md" "$REPO/codex/AGENTS.md"
shopt -s nullglob
for f in "$HOME"/.codex/agents/*.toml; do copy_file "$f" "$REPO/codex/agents/$(basename "$f")"; done
for f in "$HOME"/.gemini/config/agents/*.md; do copy_file "$f" "$REPO/antigravity/agents/$(basename "$f")"; done
for s in "${SKILLS[@]}"; do copy_skill "$HOME/.agents/skills/$s" "$REPO/skills/$s"; done
echo "Exportação concluída. Revise: git -C '$REPO' status --short"
