#!/usr/bin/env bash
set -euo pipefail
SCRIPT_DIR="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)"
SCRIPT_REPO="$(dirname -- "$SCRIPT_DIR")"
REPO="${AI_DOTFILES_DIR:-$SCRIPT_REPO}"; KNOWLEDGE="${KNOWLEDGE_DIR:-$HOME/knowledge}"
confirm() { local a; read -r -p "$1 [s/N] " a; [[ "$a" == s || "$a" == S || "$a" == sim || "$a" == SIM ]]; }
stage_repo() {
  local label="$1" dir="$2"; shift 2
  [[ -d "$dir/.git" ]] || { echo "$label não encontrado: $dir" >&2; return 1; }
  local -a targets=() p
  for p in "$@"; do [[ -e "$dir/$p" ]] && targets+=("$p"); done
  echo "=== $label ==="; git -C "$dir" status -sb
  if ((${#targets[@]} == 0)); then echo "Nenhum alvo versionável encontrado."; return 0; fi
  echo "Alvos para staging: ${targets[*]}"
  if confirm "Executar git add somente nesses alvos?"; then
    git -C "$dir" add -- "${targets[@]}"; git -C "$dir" diff --cached --stat
    echo "Revise: git -C '$dir' diff --cached"
  else echo "Nenhum arquivo preparado em $label."; fi
}
stage_repo knowledge "$KNOWLEDGE" AI/
stage_repo ai-dotfiles "$REPO" .gitignore codex/ antigravity/ hermes/ skills/ shell/ scripts/ README.md
echo "Somente staging seletivo. Commit, pull e push continuam manuais."
