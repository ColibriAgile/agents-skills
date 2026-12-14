# Perguntas de decisão

Formato de toda pergunta de produto ou de design que uma skill SDD faz ao humano fora da Fase Elefante, cuja entrevista segue a skill `grilling`.

## Antes de perguntar

- **Fato é trabalho da sessão.** O que código, configuração ou documento responde é investigado, nunca perguntado. Decisão é do humano.
- **Afirmação conferida.** Quando o humano diz como algo funciona, confira no código e mostre a contradição antes de construir sobre a afirmação.
- **Tamanho não dispensa pergunta.** Uma pergunta sai da lista porque a evidência a responde. Feature de aparência simples ainda recebe as perguntas das premissas que ninguém examinou.
- **Aprovação vigente vale.** Decisão já registrada para o mesmo escopo não é perguntada de novo.

## Formato

Use a tool de perguntas do host (`AskUserQuestion` no Claude Code), com o título no cabeçalho, o corpo no texto e as opções como alternativas. Sem a tool, envie as perguntas relacionadas numa só mensagem, neste formato, e diga que a resposta pode ser curta, como `Q1 a`:

```markdown
### Q1. Pergunta curta e direta?

**Por que importa:** o que esta resposta decide, o que acontece hoje e o que muda com cada caminho.

- a) Opção (Recomendada). Efeito prático e custo principal.
- b) Opção. Efeito prático e custo principal.
```

- Numere `Q1`, `Q2`… ao longo de toda a etapa, para que uma resposta nunca fique ambígua.
- Escreva para quem não leu o código: troque identificador interno pelo que ele faz e explique o termo que o humano pode não conhecer. Mantenha um identificador só quando ele é o objeto da decisão.
- Dê de 2 a 4 opções reais, exatamente uma recomendada e primeiro na lista; resposta em texto livre é aceita.
- Uma pergunta dentro da resposta é pedido de explicação: explique antes de pedir a decisão de novo.

## Conduzir

- Resposta vaga recebe o desdobramento específico: "depende" pede "de quê?", "provavelmente" pede a decisão.
- Decisão que sustenta outras é testada com um cenário concreto na fronteira entre dois conceitos ("dois caixas fecham o mesmo turno ao mesmo tempo; o que o segundo vê?").
- Termo novo, ou usado com sentido diferente do que o projeto já usa, tem a definição gravada no artefato em redação.
- A rodada termina quando o artefato pode ser escrito corretamente; o que continuar sem resposta fica como pendência nomeada, nunca como premissa silenciosa.
