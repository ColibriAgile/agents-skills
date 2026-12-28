---
name: colibri-testar-tarefa
description: 'Testa no Colibri local as tarefas do Jira em Ready to test ou In test, ou em In Progress com pacote fechado: move a tarefa para In test, monta os casos pelos critérios de aceite e pelo roteiro, instala os pacotes, executa o que dá para automatizar em APIs, telas web e programas Windows, guarda a evidência de cada caso e deixa para o QA só o que exige uma pessoa.'
argument-hint: '[CHAVE-123 ...] [URL do Master]'
disable-model-invocation: true
---

# Testar tarefa

A skill leva uma ou mais tarefas do Jira do roteiro de teste ao veredito. Todo veredito tem **evidência**: algo observado no pacote instalado durante esta execução. Ler o código ou passar nos testes do repositório não é evidência.

No código e no GitHub, a skill só lê: ela consulta commits e execuções e baixa artefatos. Fechar o pacote, fazer commit ou push e corrigir o código ficam com o dev.

`<pasta-da-skill>` é a pasta deste `SKILL.md`. As pastas `../colibri-*` são skills do mesmo bundle.

## Constantes

| Item | Valor |
|---|---|
| Site Atlassian | `colibri.atlassian.net` (o `cloudId` aceita o hostname) |
| Status de entrada | `Ready to test` (a tela em português mostra `Ok p/ teste`) ou `In test` |
| Status de teste | `In test` |
| Campo Refinement | o ID está nas Constantes de `../colibri-refinar-tarefa/SKILL.md` |
| URL do Master padrão | `http://localhost:4000` |
| Instalação | `C:/Sistema Colibri` |
| Pasta da execução | `~/colibri-qa/<aaaa-mm-dd_hhmm>/` |
| Marca dos dados criados | `QA-<chave>` |
| Script do Master | `pwsh <pasta-da-skill>/../colibri-testar-pacote/scripts/aplicar-pacote.ps1` (**mutating**; com `-Conferir`, **read-only**) |
| Script de snapshot | `pwsh <pasta-da-skill>/../colibri-cis-testes/scripts/Invoke-CisSnapshot.ps1 -Nome <banco>_qa_tarefa` (**mutating**; com `-Acao Status`, **read-only**) |
| Script de logs | `pwsh <pasta-da-skill>/scripts/coletar-logs.ps1` (**read-only**) |

## Argumentos

- **Chaves:** 1 ou mais. Sem chave, use a tarefa da sessão (branch, commits). Sem tarefa na sessão, liste as tarefas em `Ready to test`, agrupadas por componente, e **pergunte** quais testar.
- **URL do Master:** um argumento que começa com `http`.

## Classes de caso

| Classe | Quando |
|---|---|
| **Automático** | A skill faz a ação e observa o resultado. |
| **Assistido** | Uma pessoa faz a ação (tocar no POS, passar um cartão, usar o app no aparelho), e a skill confere o resultado no log, no banco ou na API. |
| **Manual** | Só uma pessoa pode julgar o resultado: papel impresso, som, aparência, equipamento físico. |

Escolha a primeira classe da tabela que serve ao caso. Numa tela Windows, a skill age sem mouse nem teclado (`references/desktop.md`): a parte que ela não alcança assim é assistida.

## Vereditos

| Veredito | Quando |
|---|---|
| **Passou** | A evidência mostra o resultado esperado. |
| **Falhou** | A evidência mostra outro resultado, em 1 das tentativas ou mais. |
| **Bloqueado** | Faltou uma condição: pacote, credencial, serviço, massa de dados. Cite qual. |
| **Pendente** | Caso manual, ou assistido que ninguém executou. |

Um caso que falha e passa na repetição leva a nota "intermitente".

Cada critério de aceite recebe o resultado dos casos que o verificam: **atendido** se todos passaram, **não atendido** se 1 ou mais falharam, **não verificado** nos outros estados.

## Versão do pacote

Quando a tarefa tem `fixVersions`, o pacote testado precisa ter a versão do Jira.

- Ligue cada pacote à versão do Jira do mesmo produto: o nome da versão tem o produto e 2 ou 3 números (`POS 11.2`, `POS Scripts 2.9.2`). Se a ligação é ambígua, **pergunte**. Um pacote sem versão do Jira do produto dele, como uma dependência, fica sem conferência.
- Compare o número maior, o menor e o release. O 4º número é o build e fica fora da comparação. Se o nome da versão do Jira tem só 2 números, compare esses 2.
- A versão conferida é a que a skill testa: a versão a instalar, ou a instalada quando o plano a mantém.
- Com diferença, os casos do pacote ficam **Bloqueados**, e a diferença vai para as pendências. Corrigir o pacote ou a versão no Jira fica com o dev.
- Uma tarefa sem `fixVersions` fica sem conferência, e o relatório cita isso.

## Passo 1: Ler as tarefas

Para cada chave:

1. Leia com `getJiraIssue` e `view: "evidence"` o resumo, a descrição, o tipo, o status, os componentes, as `fixVersions`, os `issuelinks` e o Refinement.
2. Se o status não é um status de entrada nem `In Progress`, a tarefa sai da execução.
3. Leia todos os comentários com `listJiraIssueComments`, por página, até `isLast`. Guarde os pacotes, as versões, os links, as instruções de preparo e "O que testar". Quando 2 comentários divergem, vale o mais recente.
4. Se a tarefa já voltou do teste, guarde cada falha que o QA relatou.
5. Numere os critérios de aceite (`CA-1`, `CA-2`…) na ordem da seção Critérios de Aceite do Refinement. Se o Refinement não tem a seção, use os critérios da descrição. Se um comentário contradiz um critério, o critério vale como está escrito, e o plano mostra a divergência.
6. Uma tarefa sem critério de aceite e sem roteiro sai da execução: nenhuma fonte diz o resultado esperado.
7. Para cada tarefa em `In Progress`, leia `references/entrega.md` inteira e siga-a: a skill confere os requisitos de entrega, entre eles o pacote fechado, e **pergunta** se move a tarefa para `Ready to test`. Sem pacote fechado ou sem autorização, a tarefa sai da execução.

Se nenhuma tarefa fica na execução, mostre o motivo de cada saída e pare.

*Pronto quando:* cada tarefa que fica está num status de entrada, com os critérios de aceite numerados, o roteiro e os pacotes lidos, ou com a falta anotada para o plano; e cada tarefa que saiu tem o motivo anotado.

## Passo 2: Montar e aprovar o plano

1. Escreva os casos, nesta ordem: falhas que o QA já relatou, itens do roteiro, critérios de aceite sem item no roteiro, e as bordas da mudança (valor limite, entrada inválida, sem permissão, repetição). Num defeito, o primeiro caso é a reprodução original.
2. Dê a cada caso: id, tarefa, origem, os critérios de aceite que ele verifica, preparo, ação, resultado esperado, classe e a evidência que decide. Se nenhuma fonte diz o resultado esperado, **pergunte**: um resultado deduzido do código só confirma o próprio código. Um critério que pede só testes automatizados não vira caso: o resultado dele vem dos testes automatizados do passo 5.
3. Um caso que chega a um serviço externo (TEF, SEFAZ, plataforma de delivery, nuvem) só é automático ou assistido em homologação ou com simulador, e com a configuração conferida. Um caso sem uma condição que ninguém consegue criar agora já entra no plano como **Bloqueado**, com o que falta.
4. Levante o ambiente, só com leitura: `-Conferir` no Master, as versões instaladas (`GET <Master>/api/pacotes/`, campo `dados`), `-Acao Status` no snapshot e os serviços que enviam dados para fora e estão no ar (`colibri_cloud_client`, `colibri_cbo_connect`, `colibri_nota_fiscal`, `colibri_dconnect`, `ColibriMenuAgente`, `AsuraColibriSync`).
5. Mostre numa só mensagem e **pergunte** se a skill executa:
   - as tarefas que saíram no passo 1, com o motivo, e as tarefas que a skill move para `In test` depois da aprovação;
   - cada critério de aceite com os casos que o verificam, as divergências do passo 1 e as tarefas sem critério de aceite;
   - os casos por classe, e os bloqueados com o que falta;
   - o que a skill precisa receber: o pacote de uma tarefa que não cita nenhum, credenciais de cada perfil que os casos usam, acesso ao PostgreSQL, massa de dados;
   - os serviços a parar ou reiniciar, com os comandos para o usuário rodar num prompt elevado;
   - cada pacote, com a versão instalada, a versão a instalar, a versão do Jira e o resultado da conferência de Versão do pacote. Se 2 tarefas pedem o mesmo pacote, use a maior versão. Se a instalada é maior que a pedida só no build, a recomendação é manter a instalada. Inclua os pacotes de que ele depende: leia `dependencias` no `manifesto.server` do commit do build, porque o comentário da tarefa pode não citar todos;
   - o servidor e o banco que os testes alteram, para o usuário confirmar que é um banco de teste;
   - os serviços do item 4 no ar: os dados de teste podem sair por eles;
   - o aviso de que a restauração do passo 6 desfaz tudo o que qualquer pessoa gravar neste banco durante os testes.
6. Depois da aprovação, mova cada tarefa em `Ready to test` para o status de teste: `transitionJiraIssue` com `targetStatus: {"name": "In test"}`. Confira o status devolvido. Se o Jira recusa, mostre o erro e **pergunte** se a skill testa a tarefa no status atual.

*Pronto quando:* cada item do roteiro e cada critério de aceite tem 1 caso ou mais, ou é um critério de testes automatizados; o usuário aprovou o plano; e cada tarefa está em `In test`, ou o usuário aceitou o status atual.

## Passo 3: Instalar os pacotes

Antes do item 1, anote a hora: ela é a **hora zero** do passo 5.

1. Pule os pacotes que já estão na versão do plano.
2. Baixe cada pacote com `gh run download <id da execução> -R <owner>/<repo> --name <artefato> --dir <pasta da execução>/pacotes/<artefato>`. Se o `gh` não tem acesso ou o artefato expirou, **pergunte** o caminho do arquivo.
3. Leia `GET <Master>/api/updater/`. Cada item de `updaters` é um ColibriLauncher aberto, que pode impedir a instalação (`atualizacao_tempo_excedido_updaters`). Peça ao usuário para fechar o POS, os outros programas do Colibri e o Launcher dessas máquinas, e espere a lista ficar vazia.
4. Aplique cada `.cmpkg` ou `.zip` com o script do Master e `-Arquivo`, primeiro as dependências. O erro `pacote_nao_atualizavel_dependencia` mostra um pacote fora do plano: ache o build dele, mostre o que ele muda e **pergunte** antes de instalar. Os códigos de saída estão no passo 6 de `../colibri-testar-pacote/SKILL.md`.
5. Um artefato que o Master não instala (instalador, APK) fica com a pessoa: mostre a pasta do arquivo, peça a instalação e confira a versão instalada antes dos casos dele.
6. Leia de novo as versões no Master. Se uma versão é diferente da do plano, os casos dela ficam **Bloqueados**.

*Pronto quando:* o Master mostra a versão do plano como `completo` para cada pacote, cada artefato fora do Master tem a versão conferida, ou os casos do pacote estão bloqueados.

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
4. Num caso assistido, prepare a massa de dados, a configuração e as permissões antes de chamar a pessoa. Mostre 1 caso por vez: os passos, com o nome dos botões, e o que observar. Se o relato da pessoa diverge do log, do banco ou da API, o caso é **Falhou**, com os 2 lados na evidência.
5. Depois de cada caso, rode o script de logs com `-Inicio`, `-Fim`, `-Pasta <pastas de log dos serviços do caso>`, `-Base <1 hora antes da hora zero>` e `-BaseFim <hora zero>`. O script tira da lista as mensagens que o ambiente já gravava antes dos testes. Um arquivo com 0 entradas no intervalo não prova a ausência de erro. Classifique cada mensagem nova:
   - **Esperada:** o registro da recusa que o próprio caso provoca (um `400` ou `401` previsto). Não muda o veredito.
   - **Ligada à ação:** outro erro causado pelo caso. O caso falha, mesmo com o resultado certo na tela.
   - **Sem ligação:** vai para o relatório.
6. Se o caso falha, repita 1 vez com dados novos. Depois registre os passos mínimos, o esperado, o observado e o trecho do log, e siga para o próximo caso. A correção fica com o dev.
7. Com o repositório da tarefa aberto na sessão, rode também os testes automatizados dos projetos alterados. O resultado vai numa linha própria do relatório.

Na evidência, troque senhas, tokens, chaves, CPF e dados de cartão por `***`.

*Pronto quando:* cada caso do plano tem 1 veredito, e cada **Passou** e **Falhou** aponta para um arquivo de evidência.

## Passo 6: Restaurar

Faça este passo também quando a execução para no meio.

1. Se um caso alterou dados, peça para fechar os programas abertos nos casos, porque a restauração derruba as conexões com o banco. Depois rode `-Acao Restaurar` e `-Acao Remover`. Se nenhum caso alterou dados, rode só `-Acao Remover`. Se a restauração falha, siga o passo 6 de `../colibri-cis-testes/SKILL.md`.
2. Desfaça os registros da lista do passo 4 e as configurações que os casos mudaram.
3. Confira que os serviços dos pacotes testados respondem. Os pacotes ficam na versão testada.

*Pronto quando:* `-Acao Status` não mostra snapshot desta skill, e cada item não desfeito está no relatório.

## Passo 7: Relatar e comentar

1. Grave `<pasta da execução>/relatorio.md` com os pacotes testados e a conferência de versão de cada um, o resultado de cada critério de aceite, os casos, os vereditos, as evidências, os erros de log sem ligação, o estado final do ambiente e as **pendências**: cada caso **Pendente** (ação e resultado esperado), cada caso **Bloqueado** (o que falta), cada requisito de entrega em falta e cada item que o passo 6 não desfez.
2. Para cada tarefa, monte um comentário em HTML:

   ```html
   <h2>Teste assistido por IA</h2>
   <p>Data, pacotes e versões testadas, com a versão do Jira de cada pacote. N passaram, N falharam, N bloqueados, N pendentes.</p>
   <h2>Critérios de aceite</h2>
   <table><thead><tr><th><p>Critério</p></th><th><p>Resultado</p></th><th><p>Casos</p></th></tr></thead><tbody>…</tbody></table>
   <h2>Casos</h2>
   <table><thead><tr><th><p>Caso</p></th><th><p>Resultado</p></th><th><p>Evidência</p></th></tr></thead><tbody>…</tbody></table>
   <h2>Falhas</h2><p>Passos, esperado, observado e trecho do log.</p>
   <h2>Pendências</h2><ol><li><p>Caso pendente: ação e resultado esperado. Caso bloqueado ou requisito de entrega: o que falta.</p></li></ol>
   ```

   A coluna Critério traz o número e o texto do critério. A coluna Evidência descreve o que foi observado (`HTTP 409, "turno já fechado"`), porque o Jira não abre a pasta local. Uma seção vazia sai.
3. Mostre os comentários e **pergunte** quais publicar. Publique os aprovados com `addOrEditJiraIssueComment` e `contentFormat: "html"`. A tarefa fica em `In test`: aprovar ou devolver é decisão do QA.
4. Feche no chat com: o resultado por tarefa e por critério de aceite, as falhas, as pendências, o status de cada tarefa e o caminho do relatório.

*Pronto quando:* o relatório existe, e cada comentário foi publicado ou recusado.
