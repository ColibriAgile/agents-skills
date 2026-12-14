# Testes — [nome da feature]

Contrato de testes de `techspec.md`. Todo caso de teste da feature vive aqui com ID estável: cada `TC` pertence a exatamente uma task, quem implementa escreve os casos da sua task e a revisão confere a suíte entregue contra este arquivo. A estratégia (perfil, runner, comandos, exclusões) fica em `Abordagem de testes` da TechSpec.

## IDs

- `TC-NN`, sequencial. ID citado por uma task é permanente: não renumere nem reutilize. Caso abandonado fica marcado `(retirado)` no lugar.

## Matriz de cobertura

Uma linha por `RF`, por `US-NN.AC-N`, por `US-NN.EC-N` e por componente com regra própria. O dono de cada linha é um `TC`, uma cobertura existente citada por caminho, ou o motivo, em uma linha, de não haver teste automatizado. Linha sem dono é lacuna. Componente só com casos de caminho feliz é lacuna, salvo quando seus modos de falha têm dono em outra linha.

| Origem | Comportamento | Unitário | Integração | E2E ou manual |
| --- | --- | --- | --- | --- |
| US-01.AC-1 | [resumo] | TC-01, TC-02 | TC-10 | [TC-20 \| roteiro manual \| —] |
| US-01.EC-1 | [borda] | TC-03 | — | — |
| CMP-01 | [responsabilidade] | TC-04 | `[teste existente: caminho]` | — |

## Casos unitários

### [CMP-01 — componente]

- **TC-01** (feliz): [função ou comportamento alvo] — dado [entrada ou estado concreto], produz [saída concreta].
- **TC-02** (erro): [alvo] — dado [entrada inválida], devolve [o erro específico].
- **TC-03** (limite): [alvo] — em [valor exato da fronteira], faz [resultado].

## Casos de integração

### [fronteira ou fluxo]

- **TC-10**: [componentes ligados de verdade] — preparo [fixtures ou estado]; ação [o que se faz]; esperado [resultado observável do outro lado da fronteira].

## Casos E2E ou roteiro manual

[E2E só onde o perfil da TechSpec o permite. Em desktop C#/.NET, esta seção é o roteiro de aceite manual: passos, resultado esperado e a evidência verificável antes e depois.]

### [jornada] (US-01, US-03)

- **TC-20**: [ponto de entrada] → [passos visíveis ao usuário] → [resultado final observável].

## Regras de redação

- **Concreto ou nada.** Nomeie a função, rota ou comando real, os valores de entrada e a saída ou o erro exatos. "Verificar tratamento de erro" não é caso; "POST /pedidos com loja inexistente devolve 404 com `codigo=loja_nao_encontrada`" é.
- Todo caso unitário leva uma classe: `feliz`, `erro`, `limite`, `concorrência`, `idempotência`, `ordem` ou `estado`.
- Um comportamento observável por caso: caso que precisa de dois "e" são dois casos.
- Unitário substitui só fronteiras de I/O. Integração usa a ligação real entre os componentes; um dublê não comprova a semântica do serviço real. E2E passa pela superfície pública como o usuário passaria; para API, CLI ou evento, são os exemplos de `contrato-publico.md` ao pé da letra.
- Reutilize cobertura existente: ID novo só para lacuna. Integração e E2E cobrem os riscos de fronteira e de jornada, sem repetir cada caso unitário.
- Fluxo interrompido, permissão negada e atores concorrentes ganham caso quando o contrato alterado os torna relevantes.
