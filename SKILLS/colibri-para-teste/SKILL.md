---
name: colibri-para-teste
description: 'Passa uma tarefa do Jira para teste ao final da sessão: valida a tarefa, confere a versão do pacote com a do Jira, envia o código, dispara o build, comenta com o link do pacote e move a tarefa para Ready to test.'
argument-hint: '[CHAVE-123] [@usuário a mencionar no comentário]'
disable-model-invocation: true
---

# Para teste

A skill fecha a sessão e entrega a tarefa ao QA. Uma falha num passo para a skill: os passos seguintes ficam sem fazer, e o relatório diz onde a skill parou.

## Constantes

Os passos citam estes itens pelo nome. Os valores ficam só aqui.

| Item | Valor |
|---|---|
| Site Atlassian | `colibri.atlassian.net` (o `cloudId` aceita o hostname) |
| Status de entrada | `In Progress` ou `Ready to test` |
| Status de saída | `Ready to test` |
| Campo Sprint | `customfield_10020` |

Os IDs dos outros campos ficam só nas skills do mesmo bundle. Antes do passo 1, leia a tabela Constantes de cada uma:

- Release title e Release notes: `../colibri-notas-release/SKILL.md`.
- Refinement: `../colibri-refinar-tarefa/SKILL.md`.

As operações `listJiraIssueTransitions`, `getJiraBoardSprintData`, `getJiraProjectVersions` e `listJiraProjectComponents` rodam pelo `executeRead` do MCP do Atlassian.

## Argumentos

- **Chave da tarefa** (`ABC-123`): opcional. Sem ela, procure a chave no contexto da sessão, no nome da branch e nas mensagens dos commits locais. Sem chave nesses lugares, **pergunte**.
- **Usuário a mencionar**: opcional. Com ele, o comentário do passo 7 menciona esse usuário. Sem ele, o comentário fica sem menção.

## Passo 1: Validar a tarefa

1. Leia a tarefa com `getJiraIssue`, `view: "evidence"` e `fields` com `status`, `assignee`, `fixVersions`, `components`, `project`, Sprint, Refinement, Release title e Release notes. Um campo que vem só com o `id`, sem `value`, está vazio. Um campo que não vem na resposta não existe no projeto: o item dele não se aplica.
2. Leia o usuário atual com `atlassianUserInfo`.
3. Confira cada item:

   | Item | Correto quando |
   |---|---|
   | Status | é um status de entrada |
   | Assignee | é o usuário atual |
   | Versão | `fixVersions` tem 1 versão ou mais, sem `released: true` |
   | Componente | `components` tem 1 componente ou mais |
   | Sprint | o campo Sprint tem uma sprint com `state: active` |
   | Release title | preenchido |
   | Release notes | preenchido |
   | Refinement | preenchido |

4. Se o status está errado, mostre o status atual e pare.
5. Para cada outro item errado, monte uma proposta:
   - **Assignee:** o usuário atual. Mostre o assignee atual e o proposto.
   - **Versão:** as versões `unreleased` do projeto (`getJiraProjectVersions`). Proponha a versão mais usada pelas tarefas recentes do mesmo componente: `searchJiraIssuesUsingJql` com `project = <projeto> AND component = "<componente>" AND fixVersion in unreleasedVersions() ORDER BY updated DESC`, `fields: ["fixVersions"]`.
   - **Componente:** os componentes do projeto (`listJiraProjectComponents`). Proponha o componente que corresponde ao repositório da sessão.
   - **Sprint:** a sprint ativa do board da tarefa (`getJiraBoardSprintData` com `projectKeyOrId` e `includeIssues: false`; o `boardId` de uma sprint antiga da tarefa evita ambiguidade).
   - **Release title e Release notes:** os textos da skill `colibri-campos-release`, no modo proposta. Envie à skill um resumo do que a sessão mudou. A proposta tem os 2 campos, também quando só 1 está vazio.
   - **Refinement:** o texto da skill `colibri-refinar-tarefa`, no modo proposta.
6. Mostre todas as propostas numa só mensagem e **pergunte** quais a skill grava.
7. Grave as propostas aprovadas:
   - Sprint: `transitionJiraIssue` com `sprintId`, sem `transitionId`.
   - Os outros itens: 1 chamada `editJiraIssue`, com `assignee`, `fixVersions`, `components` e os campos de release e Refinement em `fields`.
8. Se o usuário recusa uma proposta, guarde o item como **pendência** e **pergunte** se a skill continua com a pendência.

*Pronto quando:* o status é um status de entrada, e cada outro item está correto, gravado ou aceito como pendência.

## Passo 2: Conferir a versão do pacote

O pacote sai com a versão do Jira. O build lê os 3 primeiros números da versão no `versao.ini` do commit enviado, e o 4º número vem da execução. Por isso a conferência acontece antes do push.

1. Pule o passo se a tarefa não tem `fixVersions` (a Versão ficou como pendência no passo 1). Guarde o motivo para o relatório.
2. Procure os `versao.ini` em `_build/`, `.build/` e nas subpastas delas (ex.: `.build/app/`, `_build/scripts/`). Os `versao.ini` em `_lib/` e nos submódulos são versões de bibliotecas: eles ficam fora.
3. De cada `versao.ini`, leia a seção `[versaoinfo]`: `MajorVersion.MinorVersion.Release`. Cada `versao.ini` é um pacote. Com mais de 1, o nome do pacote vem da subpasta e do campo `nome` do `manifesto.server` em `pacote/`, ao lado do `versao.ini`.
4. Ligue cada versão de `fixVersions` ao `versao.ini` do mesmo produto. O nome da versão tem o produto e 2 ou 3 números (ex.: `POS 11.2`, `POS Scripts 2.9.2`). Se a ligação é ambígua, **pergunte**. Uma versão sem `versao.ini` do produto fica só para a conferência do passo 6.
5. Compare só os números que o nome da versão tem: `POS 11.2` compara `MajorVersion` e `MinorVersion`.
6. Se um pacote tem diferença, mostre a versão do Jira e a do `versao.ini` de cada pacote e **pergunte**:
   - **Gravar a versão do Jira no `versao.ini`.** É a recomendada quando o Jira é maior. Com 2 números no nome, grave `X.Y.0`. Altere só as 3 chaves e mantenha a codificação e as quebras de linha do arquivo. O commit do passo 4 leva a alteração.
   - **Corrigir a versão no Jira.** É a recomendada quando o Jira é menor: o `versao.ini` menor gera um pacote mais antigo que os pacotes já publicados. Mostre as versões `unreleased` do produto (`getJiraProjectVersions`), grave a escolhida com `editJiraIssue` e compare de novo.
   - **Parar.**

   A skill só continua com as versões iguais.

*Pronto quando:* cada pacote ligado a uma versão do Jira tem o `versao.ini` igual a ela, e a versão conferida de cada pacote está guardada; ou o passo foi pulado com o motivo guardado.

## Passo 3: Decidir o destino da branch

1. Leia a branch atual com `git branch --show-current`. A branch principal é `main` ou `master`, a que existe no `origin`.
2. Se a branch atual é a principal, vá ao passo 4.
3. Se não é, **pergunte**:
   - **Merge e apagar:** merge da branch na principal, push da principal e remoção da branch local e da remota.
   - **Push da branch:** push só da branch atual.

*Pronto quando:* a branch de destino do push é conhecida.

## Passo 4: Commit e push

1. Se `git status --porcelain` mostra alterações, faça o commit na branch atual. O título e o idioma seguem o `git log -8 --format=%s`. A mensagem é conventional commit, com 1 linha em branco entre o título e os bullets. Os hooks rodam sempre: um hook com falha para a skill.
2. Com **Push da branch:** `git push`. Sem upstream, `git push -u origin <branch>`.
3. Com **Merge e apagar:**
   1. `git fetch origin`, `git switch <principal>` e `git pull --ff-only`.
   2. `git merge <branch>`. Se o merge tem conflito, faça `git merge --abort`, volte para a branch e pare.
   3. Leia de novo os `versao.ini` do passo 2. Se o merge mudou um valor conferido, mostre a diferença e **pergunte** com as opções do item 6 do passo 2. A correção do `versao.ini` entra num commit na principal.
   4. `git push`.
   5. `git branch -d <branch>` e `git push origin --delete <branch>`. Se o `-d` recusa, mostre `git log <principal>..<branch>` e **pergunte**. A resposta `remote ref does not exist` quer dizer que a branch remota já não existe.
4. Se o push é recusado por não ser fast-forward, faça `git pull --rebase` e o push de novo. Se o rebase tem conflito, faça `git rebase --abort` e pare. Outra recusa (permissão, branch protegida): mostre a saída e pare.
5. Guarde o SHA enviado: `git rev-parse HEAD`.

*Pronto quando:* `git status -sb` mostra a branch de destino sem commits à frente do `origin`.

## Passo 5: Disparar o build

1. Leia `.github/workflows/*.yml`. Os candidatos são os workflows de build com `workflow_dispatch` ou com `on.push` para a branch de destino. Ignore deploy, limpeza e análise.
2. Se há mais de 1 candidato, **pergunte** qual é o build da tarefa.
3. Se o workflow tem `on.push` para a branch de destino, o push já disparou o build. Procure a execução com `gh run list --workflow <arquivo> --commit <SHA> --json databaseId,url,status`. A execução leva alguns segundos para aparecer: repita a busca a cada 10 segundos, por até 2 minutos. Cada execução nova aumenta o 4º número da versão do pacote, por isso a skill usa esta execução e não dispara outra.
4. Se o workflow não tem `on.push` para a branch, ou a busca do item 3 termina sem execução, dispare: `gh workflow run <arquivo> --ref <branch de destino>`. O disparo exige `workflow_dispatch` no workflow. Depois, repita a busca do item 3 até a execução aparecer.
5. Espere o fim com `gh run watch <id> --exit-status`. Os runners podem ficar na fila: rode a espera em segundo plano ou repita a espera até o fim da execução.
6. Se a execução falha:
   - Leia `gh run view <id> --log-failed`.
   - Se a falha é do runner (`MSB4166`, `SDK Resolver Failure`, runner perdido), rode `gh run rerun <id> --failed` 1 vez e espere de novo.
   - Outra falha: mostre o erro e pare. A tarefa fica sem comentário e no mesmo status.

*Pronto quando:* a execução do SHA enviado terminou com `success`, e o id e a URL dela estão guardados.

## Passo 6: Obter o link do pacote

1. Leia os artefatos da execução: `gh api repos/{owner}/{repo}/actions/runs/<id>/artifacts --jq '.artifacts[] | {id, name, expires_at}'`. O `gh` completa `{owner}` e `{repo}` com o repositório atual.
2. O link de cada artefato é `https://github.com/<owner>/<repo>/actions/runs/<id>/artifacts/<artifact id>`. A versão do pacote está no nome do artefato (por exemplo `col-POS_master_11_2_0_159.zip` → `11.2.0.159`).
3. Se a execução não tem artefato, procure:
   - um release do SHA enviado: para cada tag de `gh release list --limit 5`, compare `git rev-list -n 1 <tag>` com o SHA (faça `git fetch --tags` antes). O link é o `url` de `gh release view <tag> --json url`;
   - uma página publicada: o `id` do deployment em `gh api "repos/{owner}/{repo}/deployments?sha=<SHA>"`. O link é o `environment_url` do primeiro item de `gh api repos/{owner}/{repo}/deployments/<id>/statuses`.
4. Se nenhum link existe, **pergunte** ao usuário o link do pacote.
5. Se a tarefa tem `fixVersions`, confira a versão de cada pacote. Ligue o pacote à versão do Jira do mesmo produto, como no item 4 do passo 2. Compare só os números que o nome da versão tem. Esta conferência é a única para os repositórios sem `versao.ini`.
6. Se uma versão é diferente, mostre o pacote, a versão do pacote e a versão do Jira, e pare. A tarefa fica sem comentário e no mesmo status.

*Pronto quando:* há 1 link ou mais, cada um com o nome do pacote, a versão e a data de validade quando o link é um artefato; e cada pacote ligado a uma versão do Jira tem os números dela.

## Passo 7: Comentar na tarefa

1. Monte o comentário em HTML, no formato dos comentários "Pacotes para o QA":

   ```html
   <p>MENÇÃO</p>
   <h2>Pacotes para o QA</h2>
   <p>O build passou em dd/mm/aaaa. Os links expiram em <strong>dd/mm/aaaa</strong>.</p>
   <table><thead><tr><th><p>Pacote</p></th><th><p>Versão</p></th><th><p>Branch</p></th><th><p>Download</p></th></tr></thead>
   <tbody><tr><td><p>…</p></td><td><p>…</p></td><td><p>…</p></td><td><p><a href="LINK">NOME</a></p></td></tr></tbody></table>
   <h2>O que testar</h2>
   <ol><li><p>…</p></li></ol>
   ```

   - **Menção:** só com o argumento de usuário. Não use `lookupJiraAccountId`: no site, ele devolve vazio mesmo para usuários que existem. Ache o `accountId` pela JQL, que resolve o nome de exibição:
     1. `searchJiraIssuesUsingJql` com `assignee = "<nome>" OR reporter = "<nome>" ORDER BY updated DESC`, `fields: ["assignee", "reporter"]`, `view: "full"` e `maxResults: 1`. Use o `accountId` e o `displayName` do campo que tem o nome.
     2. Se a JQL dá erro de usuário desconhecido ou não traz tarefa, repita com o nome completo. O argumento pode ser só o primeiro nome (`Renato` → `Renato Vieira`).
     3. Se ainda não acha, ou se o nome casa com mais de 1 usuário, **pergunte** o nome completo ou o e-mail.

     A menção é `<span data-type="mention" data-user-id="<accountId>">@<displayName></span>`. Sem o argumento, tire o parágrafo da menção.
   - **Validade:** a frase sai quando o link não é um artefato.
   - **O que testar:** 1 item por comportamento que a sessão mudou, ligado aos critérios de aceite da tarefa. Escreva cada item como uma ação do QA e o resultado esperado.
2. Publique com `addOrEditJiraIssueComment`, `contentFormat: "html"`.

*Pronto quando:* o Jira retornou o `commentId`.

## Passo 8: Mover para Ready to test

1. Se a tarefa já está no status de saída, vá ao passo 9.
2. Leia as transições com `listJiraIssueTransitions`. Escolha a transição que leva ao status de saída. O nome da transição pode ser diferente do nome do status.
3. Chame `transitionJiraIssue` com o `transitionId`.
4. Se nenhuma transição leva ao status de saída, mostre as transições disponíveis e pare.

*Pronto quando:* a resposta de `transitionJiraIssue` mostra o status de saída, ou a tarefa já estava nele.

## Passo 9: Relatório

Informe ao usuário:

- a chave da tarefa e o status final;
- os campos gravados no passo 1 e as pendências aceitas;
- a versão do Jira e a versão de cada pacote, com o resultado da conferência: igual, `versao.ini` corrigido, Jira corrigido ou passo pulado com o motivo;
- a branch enviada, o SHA e, com merge, as branches removidas;
- a URL da execução do build;
- os links dos pacotes;
- o link do comentário;
- o passo em que a skill parou, se parou.

*Pronto quando:* o relatório tem cada item que se aplica à execução.
