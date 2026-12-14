# Plano de implementação — [nome da feature]

## Fontes estáveis

- PRD: `tasks/prd-[slug]/prd.md`
- TechSpec: `tasks/prd-[slug]/techspec.md`
- Quando existirem: `historias.md`, `contrato-publico.md`, `mapa-ui.md`, `testes.md`

> Fontes comuns antes da task e do estado mutável; ordem de leitura não garante cache hit.

## Grafo de dependências

| ID | Entrega | Depende de | Desbloqueia |
| --- | --- | --- | --- |
| T01 | [resultado observável] | — | T02 |

## Matriz de rastreabilidade

| ID de origem | Seção da fonte | Obrigação | Tarefas | Evidência ou teste |
| --- | --- | --- | --- | --- |
| RF-01 | `prd.md#requisitos-funcionais` | [requisito] | T01 | [verificação] |
| US-01.AC-1 | `historias.md#us-01` | [critério] | T01 | TC-01 |
| TC-01 | `testes.md#casos-unitários` | [cenário] | T01 | [teste] |

## Tarefas

- [T01 — título](task_01.md): [resultado em uma frase].

## Gate de cobertura

- Cobertura: [pass/fail e lacunas; todo `RF`, `AC`, `EC` e `TC` com task]
- Problema motivador: [pass/fail; task que o entrega de ponta a ponta]
- Rastreabilidade: [pass/fail e lacunas]
- Dependências: [pass/fail e lacunas]
- Atomicidade: [pass/fail e lacunas]
- Executabilidade: [pass/fail e lacunas]
- Perfil de validação: [pass/fail, E2E omitido em desktop .NET, ambiente e lacunas]
- Idempotência: [pass/fail e lacunas]

## Paralelismo

- Recomendação: [sequencial | paralelo] — [motivo em uma linha; em `sequencial`, o item de elegibilidade que falhou ou o ganho insuficiente]
- Total de tasks: [n] · Caminho crítico: [n] (fundação [n] + maior raia [n] + fecho [n])
- Decisão: [`pendente`, só com recomendação `paralelo` | `sequencial (recomendação)` | depois da resposta: `paralelo` ou `sequencial`, quem decidiu, data e, em `paralelo`, a branch da feature]
- Base das raias: [commit, preenchido pela execução depois da fundação]
- Devoluções: 0 · Conflitos: 0 [contadores da execução paralela]

| Grupo | Tasks | Alcance (arquivos e pastas que só o grupo escreve) | Worktree e branch | Estado |
| --- | --- | --- | --- | --- |
| Fundação | T01 | [contratos compartilhados] | — | pendente |
| Raia `[nome]` | T02, T03 | `[pastas e arquivos, incluindo projeto, lockfile, rotas e registros que as tasks alteram]` | [preenchido pela execução] | pendente / em execução / integrando `[commit de topo]` / integrada `(raia [commit de topo])` |
| Fecho | T06 | [o que liga as raias] | — | pendente |

| Elegibilidade | Evidência |
| --- | --- |
| [item de `references/paralelismo.md`] | [`caminho:linha`, comando ou fato] |

## Premissas e pendências

- Premissa: [decisão necessária para interpretar as fontes]
- Pendente: [pergunta bloqueante, tarefas afetadas e responsável pela decisão]
- Ambiente necessário: [cenário, obrigação de origem, pré-requisito e autorização/pendência] | Nenhum.

## Estado

- [ ] T01 — pendente [a execução acrescenta `início` e `fim` em data e hora UTC]

## Problemas e soluções

- Nenhum.
