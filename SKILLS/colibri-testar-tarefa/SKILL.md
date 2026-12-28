---
name: colibri-testar-tarefa
description: 'Testa no Colibri local as tarefas do Jira que esperam o QA: lê critérios de aceite e roteiro, instala os pacotes, executa os casos que dão para automatizar em APIs, telas web e POS, guarda a evidência de cada um e deixa para o QA só o que exige uma pessoa.'
argument-hint: '[CHAVE-123 ...] [URL do Master]'
disable-model-invocation: true
---

# Testar tarefa

A skill leva uma ou mais tarefas do Jira do roteiro de teste ao veredito. Todo veredito tem **evidência**: algo observado no pacote instalado durante esta execução. Ler o código ou passar nos testes do repositório não é evidência.

`<pasta-da-skill>` é a pasta deste `SKILL.md`. As pastas `../colibri-*` são skills do mesmo bundle.

## Constantes

| Item | Valor |
|---|---|
| Site Atlassian | `colibri.atlassian.net` (o `cloudId` aceita o hostname) |
| Status esperado | `Ready to test` (a tela em português mostra `Ok p/ teste`) |
| Campo Refinement | o ID está nas Constantes de `../colibri-refinar-tarefa/SKILL.md` |
| URL do Master padrão | `http://localhost:4000` |
| Instalação | `C:/Sistema Colibri` |
| Pasta da execução | `~/colibri-qa/<aaaa-mm-dd_hhmm>/` |
| Marca dos dados criados | `QA-<chave>` |
| Script do Master | `pwsh <pasta-da-skill>/../colibri-testar-pacote/scripts/aplicar-pacote.ps1` (**mutating**; com `-Conferir`, **read-only**) |
| Script de snapshot | `pwsh <pasta-da-skill>/../colibri-cis-testes/scripts/Invoke-CisSnapshot.ps1 -Nome <banco>_qa_tarefa` (**mutating**; com `-Acao Status`, **read-only**) |
| Script de logs | `pwsh <pasta-da-skill>/scripts/coletar-logs.ps1` (**read-only**) |

## Argumentos

- **Chaves:** 1 ou mais. Sem chave, use a tarefa da sessão (branch, commits). Sem tarefa na sessão, liste as tarefas no status esperado, agrupadas por componente, e **pergunte** quais testar. Tarefas do mesmo pacote rendem mais juntas: a instalação é uma só.
- **URL do Master:** um argumento que começa com `http`.

## Classes de caso

| Classe | Quando |
|---|---|
| **Automático** | A skill faz a ação e observa o resultado. |
| **Assistido** | Uma pessoa faz a ação (tocar no POS, passar um cartão), e a skill confere o resultado no log, no banco ou na API. |
| **Manual** | Só uma pessoa pode julgar o resultado: papel impresso, som, aparência, equipamento físico. |

Escolha a primeira classe da tabela que serve ao caso.

## Vereditos

| Veredito | Quando |
|---|---|
| **Passou** | A evidência mostra o resultado esperado. |
| **Falhou** | A evidência mostra outro resultado, em 1 das tentativas ou mais. |
| **Bloqueado** | Faltou uma condição: pacote, credencial, serviço, massa de dados. Cite qual. |
| **Pendente** | Caso manual, ou assistido que ninguém executou. |

Um caso que falha e passa na repetição leva a nota "intermitente".

## Passo 1: Ler as tarefas

Para cada chave:

1. Leia com `getJiraIssue` e `view: "evidence"` o resumo, a descrição, o tipo, o status, os componentes, os `issuelinks` e o Refinement.
2. Leia todos os comentários com `listJiraIssueComments`, por página, até `isLast`. Guarde os pacotes, as versões, os links, as instruções de preparo e "O que testar". Quando 2 comentários divergem, vale o mais recente.
3. Se a tarefa já voltou do teste, guarde cada falha que o QA relatou.
4. Se o status não é o esperado, avise no plano do passo 2. O dev pode testar antes da entrega.

*Pronto quando:* cada tarefa tem os critérios de aceite, o roteiro e os pacotes lidos, ou o plano cita o que falta.

## Passo 2: Montar e aprovar o plano

1. Escreva os casos, nesta ordem: falhas que o QA já relatou, itens do roteiro, critérios de aceite sem item no roteiro, e as bordas da mudança (valor limite, entrada inválida, sem permissão, repetição). Num defeito, o primeiro caso é a reprodução original.
2. Dê a cada caso: id, tarefa, origem, preparo, ação, resultado esperado, classe e a evidência que decide. Se nenhuma fonte diz o resultado esperado, **pergunte**: um resultado deduzido do código só confirma o próprio código. Um critério que pede só testes automatizados não vira caso: ele vai para a linha do item 6 do passo 5.
3. Um caso que chega a um serviço externo (TEF, SEFAZ, plataforma de delivery, nuvem) só é automático ou assistido em homologação ou com simulador, e com a configuração conferida. Um caso sem uma condição que ninguém consegue criar agora já entra no plano como **Bloqueado**, com o que falta.
4. Levante o ambiente, só com leitura: `-Conferir` no Master, as versões instaladas (`GET <Master>/api/pacotes/`, campo `dados`), `-Acao Status` no snapshot e os serviços que enviam dados para fora e estão no ar (`colibri_cloud_client`, `colibri_cbo_connect`, `colibri_nota_fiscal`, `colibri_dconnect`, `ColibriMenuAgente`, `AsuraColibriSync`).
5. Mostre numa só mensagem e **pergunte** se a skill executa:
   - os casos por classe, e os bloqueados com o que falta;
   - o que a skill precisa receber: credenciais de cada perfil que os casos usam, acesso ao PostgreSQL, massa de dados;
   - os serviços a parar ou reiniciar, com os comandos para o usuário rodar num prompt elevado;
   - cada pacote, com a versão instalada e a versão a instalar. Se 2 tarefas pedem o mesmo pacote, use a maior versão. Se a instalada é maior que a pedida, a recomendação é manter a instalada. Inclua os pacotes de que ele depende: leia `dependencias` no `manifesto.server` do commit do build, porque o comentário da tarefa pode não citar todos;
   - o servidor e o banco que os testes alteram, para o usuário confirmar que é um banco de teste;
   - os serviços do item 4 no ar: os dados de teste podem sair por eles;
   - o aviso de que a restauração do passo 6 desfaz tudo o que qualquer pessoa gravar neste banco durante os testes.

*Pronto quando:* cada item do roteiro e cada critério de aceite tem 1 caso ou mais, ou é um critério de testes automatizados, e o usuário aprovou o plano.

## Passo 3: Instalar os pacotes

Antes do item 1, anote a hora: ela é a **hora zero**. O log anterior a ela mostra o ruído do ambiente sem efeito dos testes.

1. Pule os pacotes que já estão na versão do plano.
2. Baixe cada pacote com `gh run download <id da execução> -R <owner>/<repo> --name <artefato> --dir <pasta da execução>/pacotes/<artefato>`. Se o `gh` não tem acesso ou o artefato expirou, **pergunte** o caminho do arquivo.
3. Leia `GET <Master>/api/updater/`. Cada item de `updaters` é um ColibriLauncher aberto, que pode impedir a instalação (`atualizacao_tempo_excedido_updaters`). Peça ao usuário para fechar o POS, os outros programas do Colibri e o Launcher dessas máquinas, e espere a lista ficar vazia.
4. Aplique cada `.cmpkg` ou `.zip` com o script do Master e `-Arquivo`, primeiro as dependências. O erro `pacote_nao_atualizavel_dependencia` mostra um pacote fora do plano: ache o build dele, mostre o que ele muda e **pergunte** antes de instalar. Os códigos de saída estão no passo 6 de `../colibri-testar-pacote/SKILL.md`.
5. Se a tarefa não tem pacote e a alteração está só no repositório local, peça ao usuário para rodar `/colibri-testar-pacote` e espere.
6. Leia de novo as versões no Master. Se uma versão é diferente da do plano, os casos dela ficam **Bloqueados**.

*Pronto quando:* o Master mostra a versão do plano como `completo` para cada pacote, ou os casos do pacote estão bloqueados.

## Passo 4: Proteger os dados

O snapshot vem depois da instalação: restaurar um snapshot anterior desfaria as migrações do pacote.

1. Crie o snapshot do banco do POS com `-Acao Criar`. Se ele já existe ou há snapshots de terceiros, siga as regras do passo 3 de `../colibri-cis-testes/SKILL.md`.
2. O snapshot cobre só o banco do POS. Para dados em outro banco SQL Server, crie outro com `-Banco <banco> -Nome <banco>_qa_tarefa`. Para PostgreSQL ou SQLite, crie registros novos com a marca `QA-<chave>` e guarde como desfazer cada um. Se um caso precisa alterar um registro que já existe, guarde o valor antigo.
3. Um token ou uma autorização que o serviço renova fica fora da lista: o valor antigo já não vale. O desfazer é refazer o vínculo pela tela, e o plano avisa isso ao usuário.

*Pronto quando:* cada banco que um caso altera tem snapshot ou uma lista de registros a desfazer.

## Passo 5: Executar os casos

1. Antes do primeiro caso de cada tipo, leia a referência inteira:
   - API ou serviço: `references/api.md`;
   - tela web: `references/web.md`;
   - POS, Back Office ou outro programa Windows: `references/desktop.md`.
2. Rode primeiro os automáticos, depois os assistidos numa só sequência, para a pessoa ser chamada 1 vez. Um caso que espera um evento lento (renovação de token, tarefa agendada) começa primeiro e espera em segundo plano, enquanto os outros rodam. Se a configuração de teste permite um intervalo menor, use-o e cite isso na evidência.
3. Em cada caso, anote a hora de início e de fim, faça a ação e grave a evidência em `<pasta da execução>/<id do caso>/`.
4. Depois de cada caso, rode o script de logs com `-Inicio`, `-Fim`, `-Pasta <pastas de log dos serviços do caso>`, `-Base <1 hora antes da hora zero>` e `-BaseFim <hora zero>`. O script tira da lista as mensagens que o ambiente já gravava antes dos testes. Classifique cada mensagem nova:
   - **Esperada:** o registro da recusa que o próprio caso provoca (um `400` ou `401` previsto). Não muda o veredito.
   - **Ligada à ação:** outro erro causado pelo caso. O caso falha, mesmo com o resultado certo na tela.
   - **Sem ligação:** vai para o relatório.
5. Se o caso falha, repita 1 vez com dados novos. Depois registre os passos mínimos, o esperado, o observado e o trecho do log, e siga para o próximo caso. A correção fica com o dev.
6. Com o repositório da tarefa aberto na sessão, rode também os testes automatizados dos projetos alterados. O resultado vai numa linha própria do relatório.

Na evidência, troque senhas, tokens, chaves, CPF e dados de cartão por `***`.

*Pronto quando:* cada caso do plano tem 1 veredito, e cada **Passou** e **Falhou** aponta para um arquivo de evidência.

## Passo 6: Restaurar

Faça este passo também quando a execução para no meio.

1. Se um caso alterou dados, rode `-Acao Restaurar` e depois `-Acao Remover`. Se não, só `-Acao Remover`. Se a restauração falha, siga o passo 6 de `../colibri-cis-testes/SKILL.md`.
2. Desfaça os registros da lista do passo 4 e as configurações que os casos mudaram.
3. Confira que os serviços dos pacotes testados respondem. Os pacotes ficam na versão testada.

*Pronto quando:* `-Acao Status` não mostra snapshot desta skill, e cada item não desfeito está no relatório.

## Passo 7: Relatar e comentar

1. Grave `<pasta da execução>/relatorio.md` com os casos, os vereditos, as evidências, os erros de log sem ligação e o estado final do ambiente.
2. Para cada tarefa, monte um comentário em HTML:

   ```html
   <h2>Teste assistido por IA</h2>
   <p>Data, pacotes e versões testadas. N passaram, N falharam, N bloqueados, N pendentes.</p>
   <table><thead><tr><th><p>Caso</p></th><th><p>Resultado</p></th><th><p>Evidência</p></th></tr></thead><tbody>…</tbody></table>
   <h2>Falhas</h2><p>Passos, esperado, observado e trecho do log.</p>
   <h2>Falta testar</h2><ol><li><p>Ação e resultado esperado.</p></li></ol>
   ```

   A coluna Evidência descreve o que foi observado (`HTTP 409, "turno já fechado"`), porque o Jira não abre a pasta local. Uma seção vazia sai.
3. Mostre os comentários e **pergunte** quais publicar. Publique os aprovados com `addOrEditJiraIssueComment` e `contentFormat: "html"`. O status da tarefa fica com o QA.
4. Feche no chat com: o resultado por tarefa, as falhas, a lista do que o QA ainda precisa fazer e o caminho do relatório.

*Pronto quando:* o relatório existe, e cada comentário foi publicado ou recusado.
