# Criar e preencher o chamado

O passo 3 da skill usa Procurar duplicado e Criar, só quando o pedido veio como descrição. O passo 4 usa Preencher, nos 2 casos, depois da triagem.

## Procurar duplicado

Busque um chamado aberto do mesmo defeito: `searchJiraIssuesUsingJql` com `project = <PROJETO> AND statusCategory != Done AND text ~ "<termos do sintoma>" ORDER BY updated DESC`. O projeto é a chave mais frequente nos títulos de `git log -50 --format=%s`. Se um chamado descreve o mesmo defeito, **Pergunte** se o hotfix usa esse chamado. Auto: use-o quando o sintoma e o produto são os mesmos, pela regra "Com chave" do passo 3 da skill. Um chamado só parecido vira citação na descrição.

## Campos

Leia os 5 últimos chamados do mesmo tipo e componente, sem contar o atual: `project = <PROJETO> AND issuetype = Emergency AND component = "<componente>" ORDER BY created DESC`, com `view: "evidence"`. Sem resultado, tire o componente da busca. Eles mostram o padrão atual do time para os campos marcados com "padrão".

| Campo | Valor |
|---|---|
| Resumo | `[<Produto>] <sintoma visível>`, sem a solução |
| Descrição | Problema, Comportamento esperado, Como reproduzir, Evidências e Origem (link da thread). Só fatos das fontes; o que falta fica como **Dúvida:** |
| Sprint | a ativa. Na criação: `assignToSprint: "active"`. Num chamado que já existe: `executeRead` de `getJiraBoardSprintData` com `projectKeyOrId`, `includeIssues: false` e `responseFields: ["resolvedSprint.id", "resolvedSprint.name"]`; depois, `transitionJiraIssue` com `sprint: {"id": "<id>"}` |
| Assignee | o `accountId` de `atlassianUserInfo` |
| Fix version | a versão do passo 2 da skill |
| Componente | o do pacote (`listJiraProjectComponents`): `pis` para o PIS, `pis-scripts` para o PIS Scripts |
| Prioridade | a que o pedido informa pelo nome (`P1`); sem isso, o valor mais comum entre os chamados lidos. "Urgente" já está no tipo `Emergency` |
| Parent e Requester | o padrão, quando todos os chamados lidos com o campo preenchido têm o mesmo valor; sem acordo, deixe vazio e cite no relatório |
| Refinement | o texto da skill `colibri-refinar-tarefa`, no modo proposta |
| Story Points | o número da Sugestão de Story Points do Refinement |

O chamado é visível para o time todo. Tire da descrição senhas, tokens, connection strings e dados pessoais de clientes que aparecem na thread ou nos logs.

## Criar

1. Monte a proposta com todos os campos, menos o Refinement e os Story Points.
2. Mostre a proposta e **Pergunte**: criar o chamado (recomendada); usar uma chave que já existe; parar. Quando a versão precisa ser criada, inclua na mesma chamada a pergunta de versão do passo 2 da skill. Auto: crie.
3. Crie com `createJiraIssue`: projeto, `issueType: "Emergency"`, `summary`, `description`, `assignee` e `assignToSprint: "active"`. Os outros campos ficam para a seção Preencher. Se a resposta traz a chave com `sprintAssignment.assigned: false`, o chamado existe: não crie de novo.

**Saída:** 1 chamado com tipo, resumo, descrição, assignee e sprint.

## Preencher

1. Peça o Refinement à skill `colibri-refinar-tarefa`, no modo proposta.
2. Grave os campos vazios com 1 chamada `editJiraIssue`. O assignee vai no parâmetro `assignee`. Os outros vão em `fields`, no formato que o esquema da ferramenta pede. No conector v2, é uma lista: `[{"id": "customfield_10057", "value": 2}, {"id": "fixVersions", "value": [{"name": "PIS 1.8.2"}]}]`. A aprovação da criação, ou a do hotfix, cobre o Refinement.
3. Ponha a sprint, se ela está vazia.
4. Leia o chamado de novo, com os campos da tabela em `fields`, e confira cada um. Uma chamada sem erro não prova a gravação. Se o Jira recusa 1 campo, grave os outros e cite o campo recusado no relatório.

**Saída:** campos conferidos por leitura, e os vazios ou recusados anotados.
