---
name: maestro-para-teste
description: 'Passa uma tarefa do Maestro (projeto REST do Jira, repositórios r4-*) para teste: valida a tarefa, envia as branches da sessão e entrega os links de PR para a develop, confirma o merge e a publicação em DEV, comenta o roteiro para o QA e move a tarefa para Ready to test.'
argument-hint: '[REST-123] [@usuário a mencionar no comentário]'
disable-model-invocation: true
---

# Maestro: para teste

A skill entrega ao QA uma tarefa publicada em DEV. O merge na `develop` depende da revisão de outra pessoa, por isso a skill costuma rodar 2 vezes: a 1ª termina com os PRs abertos, a 2ª continua depois do merge. Cada passo confere o que já está feito e segue do ponto certo.

Uma falha num passo para a skill: os passos seguintes ficam sem fazer, e o relatório (passo 7) diz onde a skill parou e o que falta para rodar de novo.

## Constantes

| Item | Valor |
|---|---|
| Site Atlassian | `colibri.atlassian.net` (o `cloudId` aceita o hostname) |
| Projeto do Jira | `REST` |
| Status de saída | `Ready to test` |
| Campo Sprint | `customfield_10020` |
| Campo Story Points | `customfield_10057` |
| Campo Product | `customfield_10620`; o valor usual é `R4 \| Colibri Nuvem` (id `12148`) |
| Campo Reviewed by | `customfield_10852` |
| Bitbucket | `https://bitbucket.org/rssolutions/<slug>` |
| APIs em DEV | `https://api.cbo40.dev.colibri.com.br<prefixo>` |
| Web em DEV | `https://maestro.dev.colibri.com.br`, publicada pelo Amplify |

O `<slug>` é o nome do repositório em `git remote get-url origin`. O nome da pasta do clone pode ser outro.

| Slug | Componente do Jira | Prefixo da API em DEV |
|---|---|---|
| `r4-core` | `core` | vazio |
| `r4-catalog` | `catalog` | `/catalogo` |
| `r4-config` | `config` | `/configuracoes` |
| `r4-operation` | `operation` | `/operacao` |
| `r4-sync` | `sync` | `/sincronizacao` |
| `r4-database` | `database` | sem API: o pipeline da `develop` aplica as migrações em DEV |
| `r4-libs` | o do módulo que usa a mudança | sem deploy: chega a DEV pelo submódulo `libs` de cada módulo |

Num repositório fora da tabela, leia o prefixo no código ou na documentação dele e confirme com `GET <prefixo>/health`. Sem confirmação, **pergunte**.

Os IDs dos outros campos ficam só nas skills do mesmo bundle. Antes do passo 1, leia a tabela Constantes de cada uma:

- Release title e Release notes: `../colibri-notas-release/SKILL.md`.
- Refinement: `../colibri-refinar-tarefa/SKILL.md`.

As operações `listJiraIssueTransitions`, `getJiraBoardSprintData`, `getJiraProjectVersions` e `listJiraProjectComponents` rodam pelo `executeRead` do MCP do Atlassian.

## Argumentos

- **Chave da tarefa** (`REST-123`): opcional. Sem ela, procure a chave no contexto da sessão, no nome da branch e nos commits locais. Sem chave nesses lugares, **pergunte**.
- **Usuário a mencionar**: opcional. Com ele, o comentário do passo 5 menciona esse usuário.

## Passo 1: Validar a tarefa

1. Leia a tarefa com `getJiraIssue`, `view: "evidence"` e `fields` com `status`, `resolution`, `assignee`, `fixVersions`, `components`, `parent`, `project`, os campos da tabela Constantes, Refinement, Release title e Release notes. Um campo que vem só com o `id`, sem `value`, está vazio.
2. Leia o usuário atual com `atlassianUserInfo`.
3. Confira o status:

   | Status | O que fazer |
   |---|---|
   | `In progress`, `Ready to review`, `In review`, `Ready to test` | continue |
   | `Closed` | mostre a resolução e **pergunte** se a skill reabre a tarefa (a transição `Reopen` leva a `In progress`) |
   | outro | mostre o status e pare |

4. Confira cada item. O fluxo do Jira recusa a passagem para `Ready to test` sem os itens marcados com ●:

   | Item | Correto quando |
   |---|---|
   | Assignee | é o usuário atual |
   | Versão ● | `fixVersions` tem 1 versão ou mais, sem `released: true` |
   | Componente ● | `components` tem o componente de cada repositório que a tarefa mudou |
   | Épico ● | `parent` preenchido |
   | Sprint ● | o campo Sprint tem uma sprint com `state: active` |
   | Story Points ● | preenchido |
   | Product ● | preenchido |
   | Release title, Release notes e Refinement | preenchidos |

5. Para cada item errado, monte uma proposta:
   - **Assignee:** o usuário atual. Mostre o atual e o proposto.
   - **Versão:** a versão `unreleased` (`getJiraProjectVersions`) do módulo do componente (ex.: `sync` → `Sync 0.1`).
   - **Componente:** o da tabela de repositórios.
   - **Épico:** o épico das tarefas recentes do mesmo componente (`searchJiraIssuesUsingJql`, `fields: ["parent"]`).
   - **Sprint:** a sprint ativa do board da tarefa (`getJiraBoardSprintData` com `includeIssues: false`; use o `boardId` de uma sprint anterior da tarefa, se houver).
   - **Story Points:** a sugestão que está no Refinement. Sem sugestão, **pergunte**.
   - **Product:** o valor usual da tabela Constantes.
   - **Release title e Release notes:** os textos da skill `colibri-campos-release`, no modo proposta, com um resumo do que a tarefa mudou.
   - **Refinement:** o texto da skill `colibri-refinar-tarefa`, no modo proposta.
6. Mostre todas as propostas numa só mensagem e **pergunte** quais a skill grava. Grave as aprovadas: a sprint com `transitionJiraIssue` (`sprint`, sem transição) e os outros itens numa só chamada `editJiraIssue`.
7. Um item recusado sem ● vira **pendência**. Um item recusado com ● impede o passo 6: diga isso e **pergunte** se a skill continua até o comentário.

*Pronto quando:* o status permite continuar, e cada item está correto, gravado ou aceito como pendência.

## Passo 2: Levantar repositórios, branches e roteiro

1. Liste os **repositórios da tarefa**: o atual, cada um em que a sessão editou arquivo ou fez commit, e cada um que a tarefa cita (PR, dependência, `r4-database` ou `r4-libs`). Rode `git fetch origin` em cada um.
2. Em cada repositório, ache as **branches da tarefa**: `feature/<CHAVE>` e `<CHAVE>` (com ou sem sufixo), a branch atual quando não é `develop` nem `main`, e as branches que a sessão criou. Use `git branch -a` e `git worktree list`. Uma branch sem prova de que é da tarefa: **pergunte**.
3. Ache também o que **já entrou** na `develop`: `git log origin/develop --first-parent --merges -E --grep "<CHAVE>([^0-9]|$)"`. O título do merge traz o número do PR (`Merged in feature/REST-553 (pull request #46)` ou `Mesclado em …`). A branch pode já não existir.
4. Classifique cada branch:
   - **mesclada:** o merge dela está na `origin/develop` e `git log origin/develop..<branch>` vem vazio. Guarde o número do PR e o SHA do merge.
   - **pendente:** tem commit fora da `origin/develop` ou alteração sem commit.
5. Leia as mudanças da tarefa: `git diff <SHA do merge>^1 <SHA do merge>` para as mescladas e `git diff origin/develop...<branch>` para as pendentes. Guarde:
   - as **partes** alteradas: API, web, migrações ou submódulo `libs`;
   - as **rotas e os campos** de contrato novos ou alterados;
   - as **variáveis de ambiente novas**: diferenças em `api/.env.example` e `web/.env.example`, e `NEXT_PUBLIC_*` novas no código.
6. Escreva o **roteiro de teste**: 1 item por comportamento alterado, ligado aos critérios de aceite. Marque os itens que nenhum teste automatizado executado na sessão cobre.

*Pronto quando:* cada repositório da tarefa tem as branches classificadas, as partes alteradas, o contrato e as variáveis novas listados, e o roteiro cobre cada critério de aceite.

## Passo 3: Enviar as branches e levar ao merge

Sem branch pendente em nenhum repositório, vá ao passo 4.

1. Em cada branch pendente com alterações em `git status --porcelain`, faça o commit na própria branch (na worktree dela, se houver). Só entram arquivos da tarefa: mostre os outros no relatório. A mensagem segue o `AGENTS.md` do repositório; sem regra lá, siga `git log -8 --format=%s`. Os hooks rodam sempre: um hook com falha para a skill.
2. Alterações da tarefa feitas direto na `develop` ou na `main` vão para uma branch nova: `git switch -c feature/<CHAVE>`.
3. Se `git log <branch>..origin/develop` mostra commits, confira o conflito com `git merge-tree --write-tree origin/develop <branch>`. Com conflito, mostre os arquivos e **pergunte** como resolver.
4. Envie: `git push -u origin <branch>`. A `develop` e a `main` recebem mudança só por PR. Se o push é recusado, mostre a saída e pare.
5. Monte o link de cada PR: `https://bitbucket.org/rssolutions/<slug>/pull-requests/new?source=<branch>&dest=develop`, com um título no padrão dos commits do repositório e uma descrição curta (o que muda, como testar, variáveis novas). Se o PR da branch já existe, o push já o atualizou: peça o link dele em vez de propor outro. Peça ao usuário para marcar "Close source branch" no PR: o merge já apaga a branch remota.
6. Diga a **ordem de merge** quando há mais de 1 repositório: `r4-libs`, `r4-database`, as APIs de que outras dependem, os outros módulos. Um módulo que usa mudança do `r4-libs` precisa do submódulo `libs` apontado para um commit que está na `develop` do `r4-libs`.
7. Se a tarefa está em `In progress`, mova para `Ready to review` como no passo 6.
8. Pare aqui. O relatório traz os links, a ordem de merge e o pedido para rodar `/maestro-para-teste <CHAVE>` depois dos merges.

*Pronto quando:* não há branch pendente, ou todas foram enviadas e a skill parou com os links dos PRs.

## Passo 4: Confirmar a publicação em DEV

O merge na `develop` dispara o pipeline do Bitbucket, que publica a API ou as migrações. A sessão não lê o Bitbucket, por isso a prova vem do próprio ambiente. Confira cada parte alterada:

- **API:** a prova é o contrato publicado.
  1. `GET <API em DEV>/health` responde 200. Isso prova só que a API está no ar, em qualquer versão.
  2. Procure no OpenAPI uma rota ou um campo que **só existe com esta mudança**:
     `curl -s <API em DEV>/docs/openapi.json | jq '.paths["/v1/…"] | keys'`
  3. Confirme com um `GET` sem login numa rota nova: 401 ou 403 é rota publicada; 404 é rota ausente. Use só `GET`: a conferência não altera dados em DEV.
  4. Se a API tem `/health/ready`, ele responde 200 com o banco `up`.
  5. Mudança sem diferença no contrato (regra interna, correção): o ambiente não prova a versão. Vale a confirmação do item **Pipeline**.
- **Migrações (`r4-database`):** confirmação do item **Pipeline**. As migrações precisam terminar antes do teste da API que depende delas.
- **Web:** confirmação do usuário de que o build da `develop` terminou no Amplify, no commit do merge ou depois dele. A etapa "Validate … Front" do Bitbucket não publica a web.
- **`r4-libs`:** está publicado quando a `develop` de cada módulo que usa a mudança aponta para um commit que a contém: `git ls-tree origin/develop libs` no módulo e `git merge-base --is-ancestor <SHA do merge> <gitlink>` no `r4-libs`.
- **Variáveis de ambiente novas:** o pipeline só troca a imagem e não cria variável. **Pergunte** se cada uma foi cadastrada em DEV pela infra (API) ou no Amplify, antes do build (web).

**Pipeline:** dê ao usuário o link `https://bitbucket.org/rssolutions/<slug>/pipelines` e o SHA do merge, e **pergunte** se o deploy da `develop` nesse commit, ou num posterior, terminou com sucesso. Uma etapa `Skipped` não publicou nada: o passo tem `condition.changesets` e só roda quando o merge muda os caminhos listados no `bitbucket-pipelines.yml`.

Junte as confirmações de todos os repositórios numa só pergunta.

Se o OpenAPI ainda não mostra a mudança, repita a consulta a cada 30 segundos, por até 5 minutos, em segundo plano. Depois disso, dê o link do pipeline e pare: a tarefa fica no mesmo status, sem comentário.

*Pronto quando:* cada parte alterada tem prova do ambiente ou confirmação do usuário, e a origem de cada uma está guardada.

## Passo 5: Comentar na tarefa

1. Monte o comentário em HTML:

   ```html
   <p>MENÇÃO</p>
   <h2>Entrega para o QA</h2>
   <p>Publicado em DEV e conferido em dd/mm/aaaa.</p>
   <table><thead><tr><th><p>Repositório</p></th><th><p>PR</p></th><th><p>Commit</p></th><th><p>O que mudou</p></th><th><p>Publicação em DEV</p></th></tr></thead>
   <tbody><tr><td><p>r4-sync</p></td><td><p><a href="LINK">#46</a></p></td><td><p>337e2ed</p></td><td><p>API</p></td><td><p>Rotas novas no ar</p></td></tr></tbody></table>
   <h2>O que testar</h2>
   <ol><li><p>…</p></li></ol>
   <h2>Pontos de atenção</h2>
   <ul><li><p>…</p></li></ul>
   ```

   - **Menção:** `<span data-type="mention" data-user-id="<accountId>">@<displayName></span>`, só com o argumento de usuário; sem ele, tire o parágrafo. Ache o `accountId` com `searchJiraIssuesUsingJql`: `assignee = "<nome>" OR reporter = "<nome>" ORDER BY updated DESC`, `fields: ["assignee", "reporter"]`, `view: "full"`, `maxResults: 1`. Sem resultado, ou com mais de 1 usuário possível, **pergunte** o nome completo.
   - **PR:** `https://bitbucket.org/rssolutions/<slug>/pull-requests/<número>`.
   - **Publicação em DEV:** a prova do passo 4. Quando a origem é o usuário, escreva "Confirmado por <nome>".
   - **O que testar:** o roteiro do passo 2. Cada item tem a ação do QA e o resultado esperado, com a tela ou a rota e os dados de que o QA precisa (perfil, contexto de grupo, rede ou loja).
   - **Pontos de atenção:** o que nenhum teste executado cobriu, as pendências e as variáveis de ambiente. Sem conteúdo, tire a seção.
   - O comentário leva só dados fictícios ou de teste: senha, token e dado real de cliente ficam fora.
2. Leia os comentários da tarefa. Se já existe uma "Entrega para o QA" do usuário atual com os mesmos commits, atualize esse comentário. Com commits novos, publique outro.
3. Publique com `addOrEditJiraIssueComment`, `contentFormat: "html"`.

*Pronto quando:* o Jira retornou o id do comentário.

## Passo 6: Mover a tarefa

O fluxo do projeto não tem atalho: `In progress` → `Ready to review` → `In review` → `Ready to test`.

1. A cada mudança, leia `listJiraIssueTransitions` e escolha a transição pelo **status de destino**. O fluxo tem nomes repetidos (`To test`, `Reopen`): use o id.
2. A passagem `Ready to review` → `In review` grava em Reviewed by o usuário que a executa. Se a tarefa ainda está antes de `In review`, **pergunte** antes:
   - **O revisor move a tarefa.** É a recomendada quando outra pessoa revisou o PR. A skill deixa a tarefa em `Ready to review` e para; o relatório diz o que falta.
   - **A skill move**, com o usuário atual como revisor.
3. De `In review`, mova para `Ready to test`.
4. Se o Jira recusa uma transição, mostre a mensagem, os campos ● vazios e as transições disponíveis, e pare.

*Pronto quando:* a resposta do Jira mostra `Ready to test`, ou a tarefa espera o revisor por escolha do usuário.

## Passo 7: Limpar e relatar

1. Só para branches mescladas: `git worktree remove <pasta>` e `git branch -d <branch>`, a partir do clone principal. Se o Git recusa, mostre o motivo e deixe como está.
2. Apague **sempre** a branch remota de cada branch mesclada na `develop`, sem perguntar: o teste usa o código da `develop`, e a branch não tem mais função. Isso vale também quando a tarefa ficou em `Ready to review` à espera do revisor. Em cada repositório da tarefa:
   1. Rode `git fetch --prune origin`. Se `origin/<branch>` não existe mais, o merge já a apagou.
   2. Confirme que todos os commits dela estão na `develop`: `git merge-base --is-ancestor origin/<branch> origin/develop`. Com commit fora da `develop`, mantenha a branch, mostre os commits e diga que falta um PR.
   3. Apague com `git push --force-with-lease=<branch>:<SHA de origin/<branch>> origin --delete <branch>`: o Git recusa se alguém enviou um commit depois da conferência. A `develop` e a `main` nunca são apagadas.
3. Num clone que está na `develop` com a árvore limpa, `git pull --ff-only`.
4. Informe ao usuário:
   - a chave, o status final e o próximo passo, com o responsável;
   - os campos gravados e as pendências aceitas;
   - para cada repositório: branches, PR, SHA do merge e a prova da publicação, com a origem (ambiente ou usuário);
   - as variáveis de ambiente novas e a situação de cada uma;
   - as branches locais, as branches remotas e as worktrees removidas, as que ficaram e o motivo, e os arquivos sem commit que ficaram fora;
   - o link do comentário;
   - o passo em que a skill parou, se parou.

*Pronto quando:* nenhuma branch mesclada na `develop` continua no remoto, ou o relatório diz por que ela ficou, e o relatório tem cada item que se aplica à execução.
