---
name: personal-commit
description: Prepara mensagens de commit Git no padrão pessoal de Xamã e cria o commit quando solicitado. Use ao receber um pedido para commitar alterações ou elaborar uma mensagem de commit.
---

# Mensagens de commit Git

Siga as regras obrigatórias do repositório e as instruções do usuário para o commit atual. Onde houver liberdade, use o padrão pessoal abaixo.

```text
[#N ]:emoji: tipo [(escopo)]: resumo
```

- Os colchetes indicam trechos opcionais. Use o shortcode de emoji literal entre dois-pontos. Mantenha um espaço antes de `(escopo)` quando houver escopo.
- Use a issue informada pelo usuário ou claramente associada à tarefa pelo contexto, como uma branch de issue do repositório. Omita o prefixo quando não houver um número confiável. Nunca deduza a issue apenas por ver um número na branch.
- Escolha o tipo em minúsculas pelo efeito principal e o emoji que melhor descreve a mudança. Use como referência `:sparkles: feat`, `:bug: fix`, `:memo: docs`, `:art: style`, `:recycle: refactor`, `:white_check_mark: test` e `:wrench: chore`. Use `:seedling:` para mudanças cujo foco seja dados de seed, quando adequado ao tipo.
- Inclua escopo quando ele identificar com precisão o módulo afetado. Escreva o resumo em português, com verbo de ação, preferencialmente em uma linha. Se precisar de mais contexto, use uma única linha de complemento.

```text
#135 :sparkles: feat (orcamento): calcula projeção anual
#135 :bug: fix (pagamentos): respeita a vigência dos vínculos
:wrench: chore: atualiza dependências de desenvolvimento
```

## Preparar ou criar o commit

1. Confira a branch, o estado do Git e o diff real das alterações que entrarão no commit. Use o histórico recente como referência de escopo e vocabulário.
2. Para um pedido de mensagem, devolva o texto pronto. Para um pedido de commit, preserve o staging do usuário e inclua apenas arquivos ou trechos autorizados. Confira o diff staged antes de gravar. Se houver alterações staged fora do escopo, mantenha-as e resolva a seleção antes de commitar.
3. Ao criar o commit pela CLI, passe a mensagem explicitamente com `git commit -m` ou `git commit -F` e preserve o `#N` inicial. Para uma mensagem de uma linha, por exemplo:

   ```sh
   git commit --cleanup=whitespace -m '#135 :sparkles: feat (orcamento): calcula projeção anual'
   ```

4. Confira o hash e a mensagem gravada. A criação do commit é local. Envie ao remoto somente quando solicitado.
