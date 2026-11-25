---
name: project-onboarding
description: Prepara projetos novos ou existentes para desenvolvimento multiagente com Codex, Herdr e Hermes. Utilize quando solicitado a preparar, inicializar, documentar ou atualizar o contexto de um projeto.
---

# Objetivo

Preparar o projeto atual para desenvolvimento assistido por múltiplos agentes, preservando sua arquitetura, documentação e convenções.

# Procedimento

## 1. Diagnóstico

- Identifique a raiz do projeto.
- Verifique o estado do Git.
- Consulte a documentação existente.
- Identifique tecnologias, frameworks e dependências.
- Identifique frontend, backend, serviços e banco de dados.
- Identifique comandos de execução, build e testes.

## 2. Análise especializada

Quando a complexidade justificar, utilize os subagentes:

- architect: arquitetura e dependências.
- business: requisitos e regras de negócio.
- qa: testes e critérios de aceitação.
- security: restrições e riscos relevantes.

Evite delegações desnecessárias em projetos pequenos.

## 3. Documentação

Crie ou atualize, conforme necessário:

- AGENTS.md
- docs/ARCHITECTURE.md
- docs/BUSINESS_RULES.md
- docs/DECISIONS.md
- docs/TESTING.md
- docs/TASKS.md
- docs/HANDOFF.md

Reutilize documentos existentes que já cumpram essas funções. Não duplique informações.

## 4. Colaboração multiagente

- Identifique os limites de responsabilidade entre componentes.
- Documente dependências e contratos entre serviços.
- Defina procedimentos seguros para desenvolvimento paralelo.
- Não utilize Git Worktrees como estratégia padrão.
- Evite alterações concorrentes nos mesmos arquivos.

## 5. Continuidade

Configure o AGENTS.md para orientar sessões futuras a consultar a documentação relevante antes de executar tarefas.

Registre lacunas de conhecimento, decisões pendentes e riscos identificados.

## Restrições

- Não modifique código-fonte.
- Não invente regras de negócio.
- Não sobrescreva documentação válida.
- Não exponha informações sensíveis.
- Não execute commits ou pushes automaticamente.

## Resultado

Apresente os arquivos criados ou atualizados, a estrutura identificada, as pendências e as recomendações para colaboração multiagente.
