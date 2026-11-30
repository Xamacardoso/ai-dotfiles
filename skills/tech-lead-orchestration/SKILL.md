---
name: tech-lead-orchestration
description: Orquestra a criação de features de ponta a ponta descobrindo dinamicamente agentes e subagentes disponíveis (Herdr, Codex, Hermes), aplicando RTK, personal-commit e contexto do Obsidian quando necessário.
---

# Orquestração de Features pelo Tech Lead

Use este procedimento ao liderar a criação de uma feature com múltiplos agentes.

## 1. Levantamento de contexto e capacidades

1. Confirme a raiz do projeto, o estado do Git (`rtk git status -sb`) e leia o `AGENTS.md` e a documentação técnica do repositório.
2. Se precisar de decisões anteriores, arquitetura ou histórico de projeto, consulte `~/knowledge` (incluindo `~/knowledge/AI/Projects/AGENTS.md`), respeitando o isolamento entre projetos pessoais e institucionais.
3. **Descubra dinamicamente os agentes disponíveis no ambiente atual:**
   - Liste `~/.codex/agents/*.toml` e `.codex/agents/*.toml` (se existir) e leia nome/descrição de cada subagente para incorporar também quaisquer subagentes novos.
   - Se `HERDR_ENV=1`, execute `herdr agent list` e consulte `herdr agent start --help` para ver agentes ativos e `--kind` suportados.
   - Considere as skills disponíveis em `~/.agents/skills/` e nas skills do perfil atual.

## 2. Planejamento e divisão de trabalho

1. Defina objetivo, escopo, componentes afetados, dependências, critérios de aceitação e testes necessários.
2. Separe tarefas em:
   - **Paralelas:** módulos ou arquivos independentes, sem sobreposição de escrita.
   - **Sequenciais:** etapas que dependem de contratos ou saídas anteriores.
3. Escolha para cada etapa o agente/subagente mais adequado às capacidades descobertas no passo 1. Evite subir agentes extras sem necessidade.

## 3. Execução orquestrada

- **No Herdr (`HERDR_ENV=1`):**
  1. Crie painéis irmãos com `herdr pane split --current --direction <right|down> --cwd "$PWD" --no-focus`.
  2. Inicie o agente com `herdr agent start <nome> --kind <kind> --pane <pane_id>`.
  3. Envie prompts claros com objetivo, arquivos permitidos, restrições (`rtk`, sem `push`/`merge`, sem worktrees) e critérios de aceitação via `herdr agent prompt <nome> "<prompt>" --wait --timeout 120000`.
  4. Acompanhe com `herdr agent list`, `herdr agent read <nome> --source recent-unwrapped --lines 120` e `herdr agent wait`.
- **Via Codex CLI / delegação nativa:**
  - Passe contexto objetivo, limites de arquivos e instrução de `personal-commit` caso a delegação envolva commit.

## 4. Validação e entrega

1. Execute ou valide testes, lint e build aplicáveis usando `rtk` (ex.: `rtk pytest -q`, `rtk cargo test`, `rtk npm run build`).
2. Quando a mudança justificar, acione revisão especializada (qualidade, segurança, regras de negócio ou QA) com base nos agentes disponíveis.
3. Confira `rtk git status` e `rtk git diff` para garantir que não houve alterações fora do escopo nem conflitos entre agentes.
4. Não execute `git push` ou `git merge` automaticamente. Se o usuário pedir commit, use `personal-commit`.
5. Reporte o que foi implementado, os testes executados com seus resultados reais e eventuais pendências.
