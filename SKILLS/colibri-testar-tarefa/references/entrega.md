# Tarefa em `In Progress`

A skill confere se a tarefa pode ir para teste e **pergunta** antes de mover. Aqui ela só lê: os campos do Jira, o código e o GitHub ficam como estão. O que falta fica com o dev.

## Requisitos de entrega

Leia com `getJiraIssue`, `view: "evidence"` e `fields` com `fixVersions`, `components`, `customfield_10020` (Sprint), `customfield_10088` (Release title), `customfield_10089` (Release notes) e o campo Refinement. Um campo que vem só com o `id`, sem `value`, está vazio. Um campo que não vem na resposta não existe no projeto: o requisito dele não se aplica.

| Requisito | Atendido quando |
|---|---|
| Pacote fechado | veja a seção abaixo |
| Critérios de aceite | o passo 1 achou 1 critério ou mais |
| Versão | `fixVersions` tem 1 versão ou mais, sem `released: true` |
| Componente | `components` tem 1 componente ou mais |
| Sprint | o campo Sprint tem uma sprint com `state: active` |
| Release title | preenchido |
| Release notes | preenchido |
| Refinement | preenchido |

## Pacote fechado

O pacote está fechado quando uma execução de build do GitHub terminou com `success`, o artefato do pacote não expirou e o commit da execução contém o último commit da tarefa. Confira em cada repositório da tarefa:

1. Ache os commits da tarefa: `gh search commits "<CHAVE>" --owner ColibriAgile --json sha,repository,commit`. Guarde o commit mais recente de cada repositório. A busca só vê a branch principal: sem resultado, a alteração ainda não está na principal, e o pacote não está fechado.
2. Ache a execução: o link `actions/runs/<id>` de um comentário da tarefa. Sem link, use a execução de build com `success` mais recente da principal: `gh run list -R <owner>/<repo> --branch <principal> --status success --json databaseId,workflowName,headSha,createdAt`. Ignore os workflows de teste, notificação e limpeza.
3. Confira a execução: `gh run view <id> -R <owner>/<repo> --json conclusion,headSha,headBranch`.
4. Confira que ela contém o commit da tarefa: `gh api repos/<owner>/<repo>/compare/<commit da tarefa>...<headSha> --jq .status` responde `ahead` ou `identical`. O build pode ser de um commit posterior ao da tarefa, por isso a busca por commit exato não serve.
5. Confira o artefato: `gh api repos/<owner>/<repo>/actions/runs/<id>/artifacts --jq '.artifacts[] | {name, expired, expires_at}'`. O pacote é o artefato `col-<nome>_<branch>_<versão>.zip`, com `expired: false`.
6. Confira a versão do artefato com a regra Versão do pacote do `SKILL.md`.

Guarde de cada pacote: o nome, a versão, a execução e a validade. Eles entram no plano do passo 2, porque a tarefa pode não ter o comentário dos pacotes.

## Perguntar e mover

1. Mostre numa só mensagem, por tarefa, cada requisito como atendido ou com o que falta, e cada pacote achado.
2. Sem pacote fechado, ou com o pacote numa versão diferente da do Jira, a tarefa sai da execução. Diga a causa: commit fora da principal, build sem `success`, artefato expirado, execução sem o commit da tarefa ou versão diferente.
3. Com pacote fechado, **pergunte** se a skill move a tarefa para `Ready to test`. Os outros requisitos em falta ficam à vista na pergunta: o usuário decide com eles.
4. Se o usuário autoriza, chame `transitionJiraIssue` com `targetStatus: {"name": "Ready to test"}` e confira o status devolvido. Os requisitos em falta entram nas pendências do passo 7.
5. Se o usuário não autoriza, ou o Jira recusa a transição, a tarefa sai da execução.
