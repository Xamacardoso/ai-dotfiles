# Integração Codex + Herdr
codex() {
    if [ "${HERDR_ENV:-}" = "1" ]; then
        command codex --no-daemon "$@"
    else
        command codex "$@"
    fi
}

