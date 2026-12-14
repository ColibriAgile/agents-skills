# Repositório Git

Quatro regras de Git do SDD: a conferência do repositório antes da primeira gravação, o versionamento inicial das specs antes da primeira task, a inclusão de todos os artefatos das specs em todo commit parcial e a remoção das specs concluídas somente após o último commit de conclusão. Só a sessão que conversa com o usuário as executa. Explorador, revisor delegado, Goldfish e executor de raia não as executam: eles não perguntam ao usuário, e o executor segue o contrato do worktree em `references/execucao-paralela.md` da skill `sdd-orquestrar-tasks`.

As perguntas seguem a tool de perguntas do host (`AskUserQuestion` no Claude Code), com a opção recomendada primeiro, ou pergunta textual com as mesmas opções. Perguntas da mesma conferência vão juntas numa só chamada. Com `mode: auto` no checkpoint, ou `--modo auto` na invocação antes de existir checkpoint, nenhuma pergunta é feita: vale a coluna "Modo auto" de cada tabela, e cada escolha vai para o log de decisões como `AUTO-NN`.

## Conferir o repositório

Rode uma vez por sessão, antes da primeira gravação no repositório: artefato, checkpoint, log de triagem ou código. Sob `sdd-orquestrar-fluxo`, o passo 1 do fluxo a executa antes de `sdd-triar`, e as skills de etapa que ele executa não a repetem. Sem Git, pule esta seção: o fluxo registra os limites de escopo.

1. **Levantar.** Rode:

   ```bash
   git status --porcelain=v2 --branch
   git remote
   ```

   A branch principal é a de `git symbolic-ref -q --short refs/remotes/origin/HEAD` (ex.: `origin/master`); sem essa referência, é `main` ou `master`, a que existir em `origin`. Com remoto, rode `git fetch` no remoto do upstream (`origin` sem upstream): é a única ação de rede sem pergunta. Fetch que falha (rede, credencial) não bloqueia: registre `remoto não conferido` e siga com o estado local. O cabeçalho `# branch.ab +A -B` do status, relido depois do fetch, dá os commits à frente (`A`) e atrás (`B`) do upstream; sem `# branch.upstream`, a branch não tem upstream.
   **Saída:** branch atual ou HEAD destacado, branch principal, upstream, commits à frente e atrás, e mudanças não commitadas.
2. **Classificar.** Branch de feature é a que começa com `feature/`, `feat/`, `fix/`, `bugfix/`, `hotfix/` ou `sdd/`, ou que segue a convenção de branch das instruções locais. Na branch de feature, informe também quantos commits ela está atrás de `origin/[principal]`, sem integrar nada. Siga a primeira linha que vale:

   | Situação | Pergunta (recomendada primeiro) | Modo auto |
   | --- | --- | --- |
   | Implementação da feature já iniciada (`task` em `done/`, handoff preenchido ou checkpoint em `implementacao`, `revisao`, `correcoes` ou `aceite`), árvore limpa e só atrás do upstream | Atualizar (`git pull --ff-only`, recomendada quando os commits trazem progresso parcial da feature de outra máquina); seguir na versão local. Mostre `git log --oneline HEAD..@{upstream}` e alerte que commits alheios à feature invalidam evidência de testes e revisão | Seguir na versão local |
   | Implementação da feature já iniciada (demais situações: em dia, à frente, divergente ou com mudanças locais) | Nenhuma: informe o estado. Trocar de branch ou atualizar agora invalida evidência de testes e revisão pelas regras de invalidação do fluxo | Igual |
   | HEAD destacado | Ir para a branch principal atualizada (`git switch [principal]` e `git pull --ff-only`); criar uma branch neste commit (`git switch -c [nome]`); seguir no HEAD destacado | Seguir no HEAD destacado |
   | Branch que não é a principal nem de feature | Ir para a branch principal atualizada; seguir nesta branch. Recomende a primeira só com a árvore limpa | Seguir nesta branch |
   | À frente e atrás do upstream | Integrar por rebase (`git pull --rebase`); seguir sem integrar. Com mudanças não commitadas, só a segunda | Seguir sem integrar |
   | Só atrás do upstream | Atualizar (`git pull --ff-only`); seguir na versão local | Atualizar, só com a árvore limpa |
   | Só à frente do upstream | Seguir e enviar depois; enviar agora (`git push`). Mostre os commits de `git log --oneline @{upstream}..HEAD` | Seguir; o envio fica pendente para o HIL 3 |
   | Sem upstream | Nenhuma: informe. O versionamento das specs cria o upstream | Igual |
   | Em dia | Nenhuma | Igual |

   Mudança não commitada nunca é descartada nem guardada em `stash`. `git switch` e `git pull --ff-only` recusam a operação sem perder nada quando ela sobrescreveria uma mudança local: informe a recusa e mantenha o estado atual. Conflito no rebase segue a regra de conflito do passo 8 da skill `commit`.
   **Saída:** repositório na base que o usuário escolheu, ou no estado atual com a divergência informada.
3. **Registrar.** Sob o fluxo, grave em `workflow.md` a branch, a principal, à frente e atrás, a ação feita e a resposta do usuário; o `git_base` do passo 1 do fluxo é lido depois desta conferência. Em uso avulso, informe o resultado em uma linha.
   **Saída:** estado do repositório registrado antes da primeira gravação.

## Versionar as specs

Rode com as specs da feature completas e aprovadas, antes da primeira task: sob o fluxo, depois de registrar a aprovação do HIL 2 e a decisão de paralelismo; com recorte, uma vez por recorte, no HIL 2 dele. Em uso avulso, `sdd-orquestrar-tasks` e `sdd-executar-task` a executam antes da primeira task da feature.

1. **Levantar.** Com `git check-ignore -q tasks/prd-[slug]/`, a pasta é ignorada: informe e pule esta seção. Liste as mudanças de `git status --porcelain -- tasks/prd-[slug]/ tasks/triagem-log.jsonl`; com recorte, inclua as pastas `tasks/prd-[prefixo]-*` dos recortes irmãos que o fluxo gravou; quando alterados por `sdd-planejar-auditoria`, inclua `.audits/architectural-analysis-*.destinos.md`. Sem mudança, confira só se há commits da feature à frente do upstream. Nada além desses caminhos entra no commit: mudanças preexistentes ficam como estão.
   **Saída:** arquivos a commitar, branch e remoto de destino.
2. **Perguntar.** Mostre os arquivos, a branch e o remoto. Quando a branch atual é a principal, diga que o push vai direto para ela. Opções:

   | Opção | Efeito | Modo auto |
   | --- | --- | --- |
   | Commit e push (Recomendada) | Passos 3 e 4 | Não escolhida: commit e push sem humano não são decisões do modo auto. O versionamento fica pendente para o HIL 3 |
   | Só commit local | Passo 3 | |
   | Não versionar agora | Registre a escolha e siga | |

   Sem arquivos a commitar e com commits à frente, as opções são "Push" e "Não enviar agora".
3. **Commitar.** Rode `git add --` com os caminhos do passo 1 que mudaram. Escreva a mensagem no idioma e no estilo de `git log`, com título como `docs(sdd): specs de [slug] ([CHAVE do Jira])` e bullets com PRD, TechSpec e número de tasks. Os hooks rodam: nunca use `--no-verify`. Confira o título com `git log -1 --format=%s`.
   **Saída:** commit com só os caminhos do passo 1 e título conferido.
4. **Enviar.** Rode `git push`, ou `git push -u origin [branch]` sem upstream. Push rejeitado segue as regras do passo 8 da skill `commit`: rebase quando não for fast-forward, e parada com a saída reportada em permissão, hook de servidor ou branch protegida.
   **Saída:** branch no remoto com o commit das specs, ou a recusa do push reportada com a saída do Git.
5. **Registrar.** Grave a escolha e os hashes em `workflow.md` sob o fluxo, ou informe-os em uma linha em uso avulso. Sem código da feature escrito, grave o `HEAD` final, depois do push e de um eventual rebase, em `git_base`: a revisão compara só a implementação.
   **Saída:** specs commitadas e enviadas, só commitadas ou com a recusa registrada; nenhum arquivo fora dos caminhos do passo 1 no commit.

## Commits parciais

Vale em **todo commit parcial** de uma feature SDD em andamento (planejamento, implementação, revisão ou correções) — seja commit local autorizado pela execução paralela (`execucao-paralela.md`), seja commit solicitado pelo usuário para salvar progresso entre sessões ou continuar em outra máquina.

1. **Estabilizar os artefatos antes do stage.** Antes de rodar `git add`, garanta que todo o estado retomável esteja gravado em disco sem exploradores nem processos pendentes: task aprovada movida para `done/` (ou progresso parcial e pendências registrados no `## Handoff` da task em andamento), `tasks.md` atualizado (`Estado`, links, `início`/`fim`, `Paralelismo`, `Problemas e soluções`), `workflow.md`, `checkpoint.json` (sem `checkpoint.json.tmp` restante), `decisoes-autonomas.md` quando existir, revisões já gravadas (`codereview_*/`, `designreview_*/`, `conceito_*/`) e `snapshot-contexto.md` gravado via `sdd-snapshot` quando o commit encerrar a sessão ou anteceder troca de máquina.
   **Saída:** nenhum arquivo temporário pendente e todo o progresso da feature persistido em disco.
2. **Incluir todos os artefatos das specs junto com o código.** Cheque `git check-ignore -q tasks/prd-[slug]/`: se a pasta estiver ignorada, avise que os artefatos não acompanharão o commit para outra máquina (não use `git add -f` sem pedido explícito). Caso contrário, adicione ao stage, junto com os arquivos de código e testes da entrega parcial, **toda a pasta `tasks/prd-[slug]/`** (PRD, `historias.md`, `brief.md`, `conceito_*/`, `designreview_*/`, TechSpec, `contrato-publico.md`, `mapa-ui.md`, `testes.md`, `tasks.md`, `task_*.md`, `done/`, `codereview_*/`, `workflow.md`, `checkpoint.json`, `checkpoint.previous.json`, `decisoes-autonomas.md`, `snapshot-contexto.md` e anexos da feature, exceto `*.tmp`) e os arquivos auxiliares em `tasks/` ou `.audits/` alterados pela feature (`tasks/triagem-log.jsonl`, `tasks/paralelismo-log.jsonl`, recortes irmãos `tasks/prd-[prefixo]-*`, `.audits/architectural-analysis-*.destinos.md`). Mantenha fora do commit mudanças preexistentes alheias à feature, salvo escolha explícita do usuário. Preserve `tasks/prd-[slug]/` integralmente: nenhum artefato da feature é removido em commit parcial.
   **Saída:** stage com o código/testes parciais e toda a pasta `tasks/prd-[slug]/` (mais auxiliares da feature alterados), sem exclusão de specs.
3. **Commitar e, se autorizado, enviar.** Commite no idioma e padrão do `git log` (ou pela skill `commit`, quando acionada pelo usuário), sem `--no-verify`, e confira o título com `git log -1 --format=%s`. Envie com `git push` (ou `git push -u origin [branch]` sem upstream) somente com autorização do usuário — o push é o que permite retomar de outra máquina. Fora da execução paralela já autorizada pelo humano, commit e push exigem autorização do usuário (no modo auto não ocorrem sem autorização explícita no pedido).
   **Saída:** commit parcial com código e specs gravado no histórico e, se autorizado, enviado ao remoto.

## Conclusão e remoção das specs

Vale ao concluir a feature (HIL 3 aprovado ou aceite automático no modo auto, com `checkpoint.json` marcado `concluido` e `snapshot-contexto.md` marcado `encerrado`).

1. **Último commit de conclusão (com as specs).** O commit final de conclusão inclui o código restante e **todos os artefatos finais de `tasks/prd-[slug]/`** (`done/`, `tasks.md`, última `codereview_[num]/`, `workflow.md` com aceite do HIL 3, `checkpoint.json` `concluido`, `snapshot-contexto.md` `encerrado` e `tasks/paralelismo-log.jsonl` atualizado). Mesmo quando todo o código já entrou em commits parciais anteriores, commite primeiro essas atualizações finais das specs antes de qualquer remoção, para que todo o ciclo fique registrado no histórico do Git.
   **Saída:** histórico do Git com um commit final contendo a feature concluída e suas specs em estado final.
2. **Remoção em commit separado posterior.** Somente depois do último commit de conclusão, e com escolha do usuário pela skill `commit`, promova as candidatas a ADR não recusadas para `docs/adr/` e remova `tasks/prd-[slug]/` em commit próprio (`chore(sdd): remove artefatos de features concluídas`), citando o hash curto do commit de conclusão para recuperação futura pelo histórico.
   **Saída:** remoção registrada em commit separado posterior ao commit de conclusão, mantendo todo o histórico das specs preservado.
