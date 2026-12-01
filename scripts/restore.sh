#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
SCRIPT_REPO="$(dirname -- "$SCRIPT_DIR")"
REPO="${AI_DOTFILES_DIR:-$SCRIPT_REPO}"
AUTO_YES=0; [[ ${1:-} == --yes ]] && AUTO_YES=1
[[ $# -le 1 ]] || { echo "Uso: $0 [--yes]" >&2; exit 2; }
[[ -d "$REPO/.git" ]] || { echo "Repositório não encontrado: $REPO" >&2; exit 1; }
confirm() { (( AUTO_YES )) && return 0; local a; read -r -p "$1 [s/N] " a; [[ "$a" == s || "$a" == S || "$a" == sim || "$a" == SIM ]]; }
restore_file() {
  local src="$1" dst="$2"; [[ -f "$src" ]] || return 0
  [[ -e "$dst" ]] && cmp -s "$src" "$dst" && { echo "Igual: $dst"; return 0; }
  if [[ -e "$dst" ]]; then confirm "Substituir $dst (backup será criado)?" || return 0; cp -p "$dst" "$dst.backup-$(date +%Y%m%d-%H%M%S)"; else confirm "Instalar $dst?" || return 0; fi
  mkdir -p "$(dirname "$dst")"; install -m 0644 "$src" "$dst"; echo "Restaurado: $dst"
}
restore_tree() {
  local src="$1" dst="$2" f rel target mode; [[ -d "$src" ]] || return 0
  while IFS= read -r -d '' f; do
    rel="${f#"$src"/}"; target="$dst/$rel"; mode=0644; [[ "$rel" == *.sh || "$rel" == *.py || "$rel" == *.pl ]] && mode=0755
    if [[ -e "$target" ]] && cmp -s "$f" "$target"; then continue; fi
    if [[ -e "$target" ]]; then confirm "Substituir $target (backup será criado)?" || continue; cp -p "$target" "$target.backup-$(date +%Y%m%d-%H%M%S)"; else confirm "Instalar $target?" || continue; fi
    mkdir -p "$(dirname "$target")"; install -m "$mode" "$f" "$target"
  done < <(find "$src" -type f -not -path '*/.git/*' -print0)
}
hermes_commit_skill="$REPO/skills/personal-commit"
restore_tree "$hermes_commit_skill" "$HOME/.hermes/skills/personal-commit"
for p in researcher reviewer assistant learning-mentor project-manager tech-lead; do
  profile_dir="$HOME/.hermes/profiles/$p"
  restore_file "$REPO/hermes/$p/SOUL.md" "$profile_dir/SOUL.md"
  restore_tree "$hermes_commit_skill" "$profile_dir/skills/personal-commit"
done
for s in project-onboarding feature-development full-review bug-investigation multi-agent-team project-handoff tech-lead-orchestration; do
  restore_tree "$REPO/skills/$s" "$HOME/.hermes/profiles/tech-lead/skills/$s"
done
restore_file "$REPO/codex/AGENTS.md" "$HOME/.codex/AGENTS.md"
shopt -s nullglob
for f in "$REPO"/codex/agents/*.toml; do restore_file "$f" "$HOME/.codex/agents/$(basename "$f")"; done
for f in "$REPO"/antigravity/agents/*.md; do restore_file "$f" "$HOME/.gemini/config/agents/$(basename "$f")"; done
for s in project-onboarding feature-development full-review bug-investigation multi-agent-team project-handoff personal-commit tech-lead-orchestration; do
  restore_tree "$REPO/skills/$s" "$HOME/.agents/skills/$s"
  restore_tree "$REPO/skills/$s" "$HOME/.gemini/config/skills/$s"
done
echo "Restauração concluída; config.toml, credenciais e históricos não são aplicados."
