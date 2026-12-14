# PRD — [nome da feature]

**Chamado:** [chave do Jira, ex.: `WIN-1234`; remova a linha sem chamado]

## Problema e contexto

[Problema, usuários afetados e razão para resolver agora.]

- **Problema motivador:** [a dor concreta que originou o pedido e o comportamento mais simples, de ponta a ponta, que a resolve, descrito como resultado observável de fora do sistema. A primeira entrega do plano o resolve.]

## Resultados e métricas

| ID | Resultado esperado | Métrica ou evidência |
| --- | --- | --- |
| OBJ-01 | [resultado] | [medida observável] |

## Histórias e jornadas

[Índice de [historias.md](historias.md), o catálogo com critérios `AC` e bordas `EC`: uma linha por área, sem repetir as histórias. No nível `sdd-enxuto` não há catálogo: use aqui a tabela `ID | Usuário | Necessidade | Benefício | Fluxo ou borda`.]

| Área | Histórias | Tema |
| --- | --- | --- |
| [área] | US-01 a US-03 | [o que a área cobre] |

## Requisitos funcionais

| ID | Requisito | Critério de aceite |
| --- | --- | --- |
| RF-01 | [comportamento] | [`US-01.AC-1`, `US-01.AC-2`; no nível `sdd-enxuto`, a condição observável] |

## Requisitos não funcionais

| ID | Atributo | Limite ou critério |
| --- | --- | --- |
| RNF-01 | [segurança, desempenho, acessibilidade ou outro] | [valor ou evidência] |

## Experiência do usuário

[Jornada, feedback, estados de erro e acessibilidade; remova se não houver interface humana.]

## Restrições e dependências

- [integração, norma, prazo ou tecnologia não negociável]

## Fora do escopo

[Registra decisão do usuário, nunca redução de tamanho: capacidade desejada que não cabe agora vai para um recorte seguinte nomeado, e não some daqui.]

- [limite explícito e quem o decidiu]

## Alternativas descartadas

[Exclusiva do nível `sdd-egm` ou de pasta com `brief.md` aprovado; remova nos demais. Alternativas de produto rejeitadas, vindas do brief: não fazer, reaproveitar o que existe, outro escopo.]

| Alternativa | Motivo da rejeição |
| --- | --- |
| [opção] | [motivo concreto] |

## Premissas e fontes

- Premissa: [afirmação, origem e impacto se estiver errada]
- Fonte externa: [link canônico e regra sustentada]

## Gate de aceite do PRD

- [ ] Cada requisito possui ID e critério observável.
- [ ] O problema motivador está descrito como resultado observável de ponta a ponta.
- [ ] Toda história tem `AC`, e a varredura de bordas foi aplicada a cada uma (dispensado no nível `sdd-enxuto`).
- [ ] Métricas, limites e fora de escopo estão explícitos.
- [ ] Regras internas vieram do usuário ou de fonte organizacional identificada.
- [ ] Detalhes de implementação permanecem para a TechSpec.
