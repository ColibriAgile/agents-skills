# Julgar paralelismo

A execução padrão é sequencial: uma sessão escreve uma task por vez. Este julgamento diz se dividir a implementação em **raias**, cada uma num worktree próprio com um executor, tende a encurtar o tempo de relógio da feature. Ele recomenda; o humano decide. Os limiares abaixo são ponto de partida, calibrável pelo `tasks/paralelismo-log.jsonl` que `sdd-orquestrar-tasks` grava nos dois modos.

## Recortar

Classifique cada task do DAG em exatamente um grupo:

| Grupo | Critério | Execução |
| --- | --- | --- |
| Fundação | Outras tasks dependem dela e ela fixa algo compartilhado: tipo, schema, contrato, configuração comum | Sequencial, antes das raias |
| Raia | Depois da fundação, depende só de tasks da própria raia, e nenhum arquivo dela é escrito por outra raia | Paralela, uma raia por worktree |
| Fecho | Depende de tasks de mais de uma raia | Sequencial, depois da integração |

Nomeie cada raia pela camada ou projeto que ela possui (`api`, `web`, `relatorios`). O **alcance** de uma raia é a lista de arquivos e pastas que só ela escreve: os `Arquivos afetados` das suas tasks mais o que elas alteram sem citar, como arquivo de projeto e de solução, lockfile, registro de injeção de dependência, tabela de rotas, arquivo de recursos ou de designer e script de banco numerado em sequência. Duas raias cujo alcance se cruza viram uma só, ou o arquivo em comum vai para a fundação ou para o fecho. O executor de cada raia recebe o alcance e só escreve dentro dele.

## Elegibilidade

Todas valem, com evidência; a primeira que falha encerra o julgamento em `sequencial`, com o motivo registrado:

1. Há pelo menos duas raias, e no máximo três rodam ao mesmo tempo: acima disso, funda as menores.
2. O nível da feature não é `sdd-enxuto`, e a etapa não é uma rodada de correções.
3. O repositório é Git e o código da feature pode ser commitado numa branch que não é a padrão: um worktree nasce de um commit e não enxerga mudança não commitada.
4. O contrato entre as raias está congelado em `contrato-publico.md` ou em `Contratos e dados` da TechSpec, de modo que uma raia consiga trabalhar contra o contrato da outra com dados fictícios.
5. Cada raia compila e roda seus testes sozinha no seu worktree, sem disputar com outra um recurso de fora dele: banco compartilhado, porta fixa, arquivo ou fixture global, licença por máquina.
6. O host lança subagente de contexto novo que escreve arquivos e roda build e testes.

## Ganho

Conte em tasks: `total` é o número de tasks do plano; `caminho crítico` é fundação + a maior raia + fecho. Recomende `paralelo` quando as duas valem:

- o caminho crítico é no máximo dois terços do total;
- pelo menos duas raias têm duas tasks ou mais, porque raia de uma task pequena não paga o custo de abrir e integrar um worktree.

Fora disso, recomende `sequencial`. Declare o custo junto da recomendação: cada executor carrega as fontes de novo, então o gasto de tokens cresce com o número de raias; o modo cria commits locais na branch da feature (um por task de fundação ou fecho e um por raia integrada, incluindo os artefatos das specs em `tasks/prd-[slug]/`, além dos commits internos nos worktrees das raias); e a integração pode expor conflito que o recorte não previu.

## Registrar

Grave a seção `Paralelismo` de `tasks.md` pelo template: grupo de cada task, alcance de cada raia, a evidência de cada item de elegibilidade, total, caminho crítico e recomendação. Com recomendação `paralelo`, grave `Decisão: pendente`. Com `sequencial`, grave `Decisão: sequencial (recomendação)`, o item que falhou ou o ganho insuficiente, e dispense a tabela de grupos quando não houver recorte.

**Concluído quando:** toda task está em exatamente um grupo, toda raia tem alcance que não cruza o de outra, cada item de elegibilidade tem evidência ou é o motivo da recomendação, e a seção `Paralelismo` está gravada com a decisão no estado acima.
