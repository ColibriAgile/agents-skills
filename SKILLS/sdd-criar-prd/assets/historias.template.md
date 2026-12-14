# Histórias — [nome da feature]

Catálogo de comportamento de `prd.md`. Toda história, critério de aceite e borda da feature vive aqui e só aqui: o PRD traz o índice, `testes.md` monta a cobertura sobre estes IDs, `mapa-ui.md` tira deles os estados de cada tela e a revisão confere a implementação contra eles.

## IDs

- História: `US-NN`. Critério e borda são numerados dentro da história e citados de fora como `US-NN.AC-N` e `US-NN.EC-N`.
- ID gravado é permanente: não renumere nem reutilize. História abandonada fica no índice marcada `(retirada)`.

## Personas

- **[persona]** — [quem é, em que contexto trabalha e o que precisa desta feature]

## Índice

| ID | Área | Persona | História | Requisitos |
| --- | --- | --- | --- | --- |
| US-01 | [área] | [persona] | [resumo em uma linha] | RF-01 |

## [Área 1]

### US-01: [título curto]

**Como** [persona], **quero** [capacidade], **para** [resultado].

Critérios de aceite:

- AC-1: Dado [contexto inicial], quando [ação], então [resultado observável].

Bordas:

- EC-1: [condição] → [comportamento que o usuário observa].

## Varredura de bordas

Sonde cada classe contra o comportamento que a história muda, antes de descartá-la: o veredito "não se aplica" costuma cair quando alguém olha de fato. Achado material vira `EC` com o comportamento esperado. Classe descartada depois da sondagem não gera entrada, e não há cota por história.

| Classe | Sondagem |
| --- | --- |
| Entrada inválida | Malformada, tipo errado, fora da faixa, ilegível, hostil |
| Vazio ou ausente | Coleção vazia, texto em branco, dado opcional ausente, primeiro uso |
| Limites | Tamanho máximo, cota, truncamento, fronteira de paginação |
| Permissões | Usuário sem direito, sessão expirada, perfil insuficiente, outra loja ou outro cliente |
| Concorrência | A mesma ação duas vezes em curso, dois atores no mesmo recurso, leitura desatualizada |
| Interrupção | Cancelamento no meio, queda de rede ou de energia, reinício do processo, conclusão parcial |
| Repetição | Nova tentativa depois do sucesso, envio duplicado, reprocessamento: a ação é idempotente? |
| Ordem | Passos fora de ordem, pré-requisito pulado, retorno à tela anterior |
| Transição de estado | Ação sobre item excluído, fechado ou cancelado; salto de estado inválido |
| Escala | Zero itens, volume típico e 100 vezes o volume típico |

## Regras de redação

- Descreva o que o usuário observa, nunca a implementação: "vê o último rascunho salvo", não "lê da tabela de rascunhos".
- Uma história por capacidade. Fundir histórias para encurtar o catálogo esconde comportamento.
- Todo `AC` é verificável no produto entregue: alguém marca verdadeiro ou falso usando a feature.
- Todo `EC` traz condição **e** comportamento esperado: "arquivo acima do limite → recusado com mensagem do limite", nunca só "arquivos grandes".
- Persona secundária (gerente, suporte, integrador) tem histórias próprias: é nos fluxos dela que ficam as bordas esquecidas.
