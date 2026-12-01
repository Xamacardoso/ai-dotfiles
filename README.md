# ai-dotfiles

Repositório de configurações reutilizáveis para Hermes, Codex e ferramentas auxiliares, preparado para compartilhar somente arquivos selecionados entre computadores. Os scripts usam `$HOME`, então funcionam com nomes de usuário diferentes.

> Revise os arquivos no Git antes de sincronizar. Não inclua credenciais, sessões, históricos, bancos de memória, dados institucionais restritos nem caminhos locais sem revisão.

## Estrutura

```text
ai-dotfiles/
├── codex/                 # Instruções, agentes e configuração de referência
├── antigravity/           # Agentes Markdown para Antigravity e formatos compatíveis
├── hermes/                # Perfis SOUL.md
├── herdr/                 # Arquivo de configuração de referência
├── scripts/               # Exportar, restaurar, sincronizar e conferir
├── shell/                 # Integração Codex–Herdr
├── skills/                # Skills personalizadas completas
├── .gitignore
├── INSTRUCOES.md
└── README.md
```

Por padrão, os scripts detectam a raiz do repositório a partir do próprio caminho do script, então o clone pode ficar em qualquer diretório. O vault Obsidian fica em `~/knowledge` por padrão. `AI_DOTFILES_DIR` continua disponível para sobrescrever a detecção quando necessário.

## Requisitos

- Bash e Git.
- `rsync` no computador de origem para exportar skills.
- Hermes e Codex instalados para usar seus perfis e agentes.
- Clones em `~/ai-dotfiles` e, para sincronizar a base, em `~/knowledge`.

## Tutorial: exportar no computador de origem

1. Confira o estado local:

   ```bash
   git -C ~/ai-dotfiles status -sb
   git -C ~/knowledge status -sb
   ```

2. Rode a exportação:

   ```bash
   ~/ai-dotfiles/scripts/export.sh
   ```

3. O script copia apenas os cinco arquivos `SOUL.md` listados abaixo, `~/.codex/AGENTS.md`, os arquivos `~/.codex/agents/*.toml` e as skills personalizadas listadas em `export.sh`. Itens ausentes são ignorados com aviso. Arquivos idênticos não são recopiados. Antes de sobrescrever um arquivo diferente, pede confirmação e faz backup com data e hora.

4. Revise as diferenças:

   ```bash
   ~/ai-dotfiles/scripts/status.sh
   git -C ~/ai-dotfiles status --short
   git -C ~/ai-dotfiles diff
   git -C ~/ai-dotfiles diff --cached
   ```

5. Para preparar alterações do vault e deste repositório para revisão, rode `sync.sh`:

   ```bash
   ~/ai-dotfiles/scripts/sync.sh
   git -C ~/knowledge diff --cached
   git -C ~/ai-dotfiles diff --cached
   ```

   O script pergunta separadamente antes de preparar somente `AI/` em `knowledge` e `.gitignore`, `codex/`, `hermes/`, `skills/`, `shell/` e `scripts/` em `ai-dotfiles`.

6. Depois de revisar, faça commit/pull/push manualmente. Exemplo:

   ```bash
   git -C ~/ai-dotfiles commit -m "Atualiza configurações dos agentes"
   git -C ~/ai-dotfiles pull --rebase
   git -C ~/ai-dotfiles push
   ```

   Os scripts não criam commits nem acessam remotos. Repita no `knowledge` somente se ele tiver mudanças; resolva conflitos antes de continuar.

## Tutorial: restaurar no segundo computador

Antes de atualizar, confira e preserve alterações locais que ainda sejam necessárias. Se os repositórios estiverem prontos:

```bash
git -C ~/knowledge pull --ff-only
git -C ~/ai-dotfiles pull --ff-only
~/ai-dotfiles/scripts/restore.sh
~/ai-dotfiles/scripts/status.sh
```

`restore.sh` instala arquivos em `~/.hermes/profiles/`, `~/.codex/AGENTS.md`, `~/.codex/agents/`, `~/.gemini/config/agents/`, `~/.agents/skills/` e `~/.gemini/config/skills/`. Pede confirmação antes de criar ou substituir cada arquivo e salva backup antes de sobrescrever. Não apaga arquivos locais excedentes. Não restaura `config.toml`, credenciais nem históricos.

## Para que serve cada script

| Script | Função | Efeito |
|---|---|---|
| `export.sh` | Exportar perfis, agentes e skills do computador para o repositório. | Cria/atualiza cópias versionadas; confirma sobrescrita e salva backup. |
| `restore.sh` | Aplicar cópias do repositório nos diretórios locais de Hermes, Codex e Antigravity. | Confirma instalação/substituição e salva backup. |
| `sync.sh` | Preparar alvos limitados no índice Git para revisão. | Executa `git add` seletivo após confirmação; sem commit ou operação remota. |
| `status.sh` | Mostrar estado Git e comparar arquivos locais compartilháveis. | Somente leitura. |

Confirmações têm padrão negativo. `export.sh --yes` e `restore.sh --yes` aceitam todas as substituições sem perguntar; use apenas após conferir os destinos. Backups continuam sendo criados ao sobrescrever.

Para checkout ou vault em outro local, use `AI_DOTFILES_DIR` e `KNOWLEDGE_DIR`:

```bash
AI_DOTFILES_DIR="$HOME/repos/ai-dotfiles" KNOWLEDGE_DIR="$HOME/repos/knowledge" \
  "$HOME/repos/ai-dotfiles/scripts/status.sh"
```

## Perfis Hermes (`hermes/`)

Cada pasta contém um `SOUL.md`, com identidade e comportamento do perfil:

- `assistant`: organização, prioridades e decisões.
- `learning-mentor`: ensino adaptativo e aplicação prática do conhecimento.
- `project-manager`: gestão técnica, dependências e continuidade de projetos.
- `researcher`: pesquisa técnica, priorizando fontes oficiais.
- `reviewer`: revisão de documentos, requisitos e regras de negócio.
- `tech-lead`: execução e orquestração de features ponta a ponta com múltiplos agentes, RTK, `personal-commit` e contexto no Obsidian.

A exportação limita-se ao `SOUL.md`; sessões, autenticação e bancos internos ficam locais.

## Agentes Codex (`codex/agents/`)

Arquivos TOML de subagentes especializados, restaurados para `~/.codex/agents/`:

- `architect`: arquitetura, contratos e dependências.
- `business`: requisitos, regras e critérios de aceitação.
- `debugger`: diagnóstico e causa raiz.
- `developer`: implementação limitada ao escopo.
- `qa`: testes, critérios e regressões.
- `researcher`: pesquisa e documentação técnica.
- `reviewer`: bugs, qualidade e regressões.
- `security`: auditoria defensiva de segurança.

A disponibilidade depende da versão e configuração local do Codex. O script não altera `~/.codex/config.toml`.

## Agentes Antigravity (`antigravity/agents/`)

Cada arquivo Markdown usa frontmatter YAML com `name`, `description`, `mainAgent` e `subagent`; o corpo contém as instruções do agente. Os oito agentes Codex existentes foram adaptados para esse formato, mantendo os TOML originais como fonte independente. Não são definidos `tools`, permissões nem modelo no frontmatter, para evitar assumir capacidades ou configurações específicas da instalação.

`restore.sh` instala esses agentes em `~/.gemini/config/agents/`, onde ficam disponíveis globalmente no Antigravity. `export.sh` e `status.sh` também sincronizam/comparam esse diretório local. Os arquivos são cópias em Markdown compatíveis com Antigravity, não um formato universal reconhecido automaticamente por toda IA; outras ferramentas podem exigir adaptação específica.

Os agentes de projeto `architect`, `business`, `debugger`, `developer`, `qa`, `researcher`, `reviewer` e `security` foram incluídos. Os perfis Hermes não são convertidos automaticamente, pois citam ferramentas e dependências específicas do Hermes, Herdr e Obsidian.

## Skills (`skills/`)

Os diretórios incluem `SKILL.md` e podem conter auxiliares. São instalados em `~/.agents/skills/` para ferramentas compatíveis com Agent Skills e em `~/.gemini/config/skills/` para uso global no Antigravity (app e CLI):

- `bug-investigation`: reproduzir e investigar bugs antes de corrigir.
- `feature-development`: planejar, implementar e validar funcionalidades.
- `full-review`: revisão de qualidade, segurança, negócio e testes.
- `multi-agent-team`: coordenar agentes independentes no Herdr.
- `personal-commit`: preparar mensagens e criar commits no padrão pessoal de Xamã.
- `project-handoff`: registrar contexto, decisões e próximos passos.
- `project-onboarding`: preparar o contexto de um projeto para agentes.
- `tech-lead-orchestration`: orquestrar features com descoberta dinâmica de agentes, RTK, `personal-commit` e Obsidian.

A `personal-commit` também é instalada pelo `restore.sh` no diretório global
de skills do Antigravity, no diretório de skills do Hermes padrão e no dos cinco perfis abaixo de `hermes/`. No Antigravity, pode ser chamada como `/personal-commit`. Cada
`SOUL.md` versionado orienta o agente a carregar a skill em tarefas de commit
e a passar a instrução em delegações. Depois da restauração, abra uma nova
sessão da ferramenta. A fonte para os dois ambientes é
`skills/personal-commit/` neste repositório.

A exportação usa `rsync` e exclui padrões comuns de dados locais, como `.env`, `credentials/`, `secrets/`, sessões, históricos, bancos, chaves e caches. Filtros por nome não substituem a revisão do conteúdo.

## Outros arquivos

- `codex/AGENTS.md`: instruções exportadas para `~/.codex/AGENTS.md`.
- `codex/RTK.md`: orientação para o utilitário RTK; confirme que ele está instalado antes de usar.
- `shell/codex-herdr.sh`: define a função `codex`, que usa `codex --no-daemon` quando `HERDR_ENV=1`. Não é carregada automaticamente. Para Zsh, adicione ao `~/.zshrc`:

  ```zsh
  source "$HOME/ai-dotfiles/shell/codex-herdr.sh"
  ```

  Abra outro terminal ou rode `source ~/.zshrc`. Para desfazer, remova essa linha.

- `codex/config.toml` e `herdr/config.toml`: referências que os scripts não instalam. Configurações podem conter caminhos absolutos, projetos confiáveis, servidores MCP ou preferências de uma máquina. **O `codex/config.toml` deste repositório contém referências específicas do computador em que foi preparado; não o copie sem revisar e adaptar.** A configuração local permanece em `~/.codex/config.toml`.
- `.gitignore`: ignora padrões comuns de credenciais, bancos, históricos, temporários e chaves; não remove arquivos já rastreados.
- `INSTRUCOES.md`: resumo do fluxo entre computadores.

## Segurança e limites

- Nenhum filtro reconhece todo segredo possível. Examine `git diff` e `git diff --cached` antes de commit.
- Não sincronize documentos restritos, dados confidenciais, tokens, chaves privadas ou históricos profissionais.
- `sync.sh` prepara apenas `AI/` no vault e `.gitignore`, `codex/`, `hermes/`, `skills/`, `shell/` e `scripts/` neste repositório.
- `sync.sh` não executa commit, pull, push ou merge.
- Configurações locais `config.toml` não são exportadas nem restauradas.

## Solução de problemas

- **Repositório não encontrado:** use `~/ai-dotfiles` ou defina `AI_DOTFILES_DIR`.
- **`rsync` ausente:** instale no computador de origem; é necessário para exportar skills.
- **Perfil, agente ou skill ausente:** o script não inventa conteúdo; confira se existe na origem.
- **`pull --ff-only` falha:** preserve alterações e resolva a divergência antes de atualizar; não force o pull.
- **Desfazer restauração:** recupere o `*.backup-AAAAmmdd-HHMMSS` junto ao arquivo de destino, após conferir seu conteúdo.

## Manutenção

Se mudar a lista de perfis ou skills, atualize `export.sh`, `restore.sh` e `status.sh`, revise os alvos de `sync.sh` e ajuste este README. Valide a sintaxe dos scripts com:

```bash
for script in ~/ai-dotfiles/scripts/*.sh; do bash -n "$script" || exit 1; done
NaN
Teste mudanças de escopo usando diretórios temporários antes de aplicá-las às configurações reais.
