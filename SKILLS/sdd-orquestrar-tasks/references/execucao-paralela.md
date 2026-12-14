# Execução paralela por raias

Vale quando a seção `Paralelismo` de `tasks.md` traz `Decisão: paralelo` dada pelo humano. Cada raia roda num worktree próprio com um **executor**: subagente de contexto novo que implementa as tasks da raia e as commita na branch dela. O executor é a terceira exceção à regra de exploradores somente leitura, ao lado do revisor delegado e do Goldfish. A sessão coordenadora continua dona do manifesto, dos movimentos, da integração, da revisão de cada task e de toda conversa com o usuário.

A decisão `paralelo` autoriza: commits locais na branch da feature e nas branches das raias, e worktrees numa pasta irmã do repositório. Ela não autoriza push, merge em outra branch nem apagar trabalho não integrado.

## Regras que valem em todas as fases

- **Fase corrente.** As fases correm nesta ordem: fundação, raias, fecho. Onde este arquivo manda executar tasks "pelos passos 3 a 7 do `SKILL.md`", o passo 3 seleciona só tasks do grupo da fase corrente, e "a próxima task elegível" do passo 7 é a próxima desse grupo. Esgotado o grupo, volte a este arquivo.
- **Toda task aprovada vira commit.** Task de fundação ou de fecho é commitada pela sessão coordenadora logo depois do movimento para `done/` e antes da pausa de sessão do passo 7: atualize primeiro `done/`, `tasks.md`, `workflow.md`, `checkpoint.json` (e `snapshot-contexto.md` quando a fronteira for pausar) e commite os arquivos listados no handoff **junto com todos os artefatos das specs em `tasks/prd-[slug]/`** (e logs em `tasks/` alterados, sem remover specs), conforme `## Commits parciais` de `references/repositorio-git.md` da skill `sdd-orquestrar-fluxo`, com mensagem `feat([slug]): TXX — [título]` e trailer `SDD-Task: [slug]/TXX`. Assim, código não commitado no checkout principal é sempre a task em andamento desta sessão, e nunca trabalho de uma fase anterior.
- **Contadores persistidos.** `Devoluções` e `Conflitos` ficam na seção `Paralelismo` e são atualizados no momento em que acontecem, porque o log do passo 8 os lê depois de pausas e retomadas.

## Conferir antes de começar

Cada item que falha devolve a execução ao modo sequencial do `SKILL.md`, com o motivo em `Problemas e soluções` e `Decisão: sequencial (pré-condição: [item])` na seção `Paralelismo`:

- A branch atual não é a padrão do repositório. Na branch padrão, crie a que a decisão nomeou; sem nome na decisão, use `sdd/[slug]` (`git switch -c sdd/[slug]`).
- Antes da primeira task, `git status --porcelain` não mostra mudança em código de produção ou de teste; artefatos de `tasks/` não contam.
- O host lança subagente de contexto novo que escreve arquivos e roda build e testes. Subagente que herda a conversa (no Claude Code, `fork`) não é executor.

Registre o commit atual como `git_base` da feature antes da primeira task, se o chamador ainda não o registrou: a revisão usa esse commit como `--base`.

## 1. Fundação

Execute as tasks do grupo Fundação nesta sessão, pelos passos 3 a 7 do `SKILL.md`. Depois da última, grave o commit atual em `Base das raias` da seção `Paralelismo`. Sem tasks de fundação, a base é o commit atual.

**Concluído quando:** toda task de fundação está em `done/` com commit, e `Base das raias` está gravada.

## 2. Abrir as raias

Para cada raia, a partir da base:

```bash
git worktree add -b sdd-raia/[slug]/[raia] ../[repo]-wt/[slug]-[raia] [base das raias]
```

O worktree fica fora do repositório, numa pasta irmã: dentro dele, a pasta apareceria no `git status` do checkout principal e contaminaria a conferência da revisão delegada. O prefixo `sdd-raia/` evita choque com uma branch `sdd/[slug]`. Confira com `git worktree list` e grave caminho e branch de cada raia na seção `Paralelismo`.

**Concluído quando:** cada raia tem worktree e branch próprios na base, e `git status --porcelain` do checkout principal não mudou.

## 3. Despachar

Lance um executor por raia, em paralelo, até três ao mesmo tempo. Envie só dados, nesta ordem:

- caminho absoluto do checkout principal, do worktree da raia e da pasta da feature, e o slug;
- a branch da raia e a base das raias;
- caminho resolvido de `sdd-executar-task/SKILL.md`;
- caminhos absolutos, no checkout principal, das tasks da raia, na ordem de execução;
- o `Alcance` da raia, copiado da seção `Paralelismo`;
- o contrato abaixo e o formato de retorno.

Não envie conversa, resumos, snapshot nem avaliação de prontidão. Ao despachar, grave `início` na linha de cada task da raia em `Estado` do manifesto e o estado `em execução` da raia. Sob `sdd-orquestrar-fluxo`, grave o checkpoint com `safe_to_stop: false` e um item `active_work` por raia, `{kind: "executor", handle, owner, scope: "raia/[raia]", state: "em-execucao"}`, preenchendo `handle` assim que o host o devolver. Informe as tasks despachadas como `active`, com a raia em `group`, conforme [relatorio-progresso.md](relatorio-progresso.md).

### Contrato do executor

Este contrato vence `sdd-executar-task` onde os dois divergem.

- Antes de qualquer edição, confirme o worktree: `git -C [worktree] rev-parse --show-toplevel` devolve o caminho recebido e `git -C [worktree] branch --show-current` devolve a branch da raia. Divergência encerra o trabalho com o fato reportado.
- O shell começa no checkout principal e não guarda `cd` entre chamadas. Por isso todo comando git é `git -C [worktree] …`, e todo comando de build, teste ou perfil de qualidade leva o caminho do worktree no próprio comando. Comando rodado no checkout principal verifica código que a raia não mudou.
- Execute `sdd-executar-task` em cada task da raia, na ordem recebida. Todo código fica dentro do worktree da raia. Os artefatos SDD são lidos pelo caminho absoluto do checkout principal, porque podem não existir no worktree. O snapshot não é carregado.
- Dependência numa task da mesma raia está satisfeita quando a branch tem o commit `SDD-Task` dela; dependência de fundação já está na base. A task anterior continua na raiz, e não em `done/`, até a integração.
- Grave somente: código dentro do `Alcance` da raia, no worktree; e as subtarefas e o `## Handoff` das próprias tasks, no caminho absoluto do checkout principal. Manifesto, outras tasks, checkpoint, snapshot, `workflow.md`, código do checkout principal e outros worktrees ficam como estão.
- Commite cada task depois que as verificações dela passarem, com `git -C [worktree] add` e `git -C [worktree] commit`: `feat([slug]): TXX — [título]`, com o trailer `SDD-Task: [slug]/TXX`. Sem push, merge, rebase, troca de branch ou `stash`.
- As subtarefas e o `## Handoff` ficam no checkout principal, fora dos commits internos da branch temporária da raia (para evitar colisão entre raias simultâneas), e entram no commit da branch da feature ao integrar a raia na seção 5; o hash do commit de cada task vai no retorno, e a sessão coordenadora o registra.
- Comando de verificação prescrito que já falha na base, por causa fora do `Alcance`, não bloqueia a task: registre a falha preexistente no handoff, rode um comando equivalente que exercite os mesmos testes e informe os dois no retorno.
- Arquivo que build ou teste gera e que não entra no commit é apagado um a um antes do retorno, de modo que `git -C [worktree] status --porcelain` termine vazio.
- O que depende de outra raia é programado contra o contrato congelado, com dados fictícios, e cada item simulado vai ao handoff com o que falta para ligá-lo de verdade.
- Task que exige mudar arquivo fora do `Alcance` para sem deixar resto: desfaça as edições dela em arquivos rastreados com `git -C [worktree] restore -- [arquivos]`, apague um a um os arquivos novos que ela criou, e confirme com `git -C [worktree] status --porcelain` vazio. `git clean` não é usado: no checkout principal ele apagaria a pasta da feature. Registre no handoff `bloqueada` com o arquivo e o motivo, e siga pelas tasks da raia que não dependem dela.
- Sem pergunta ao usuário, sem pausa de sessão e sem relatório de progresso. Explorador somente leitura só se o host permitir a este subagente.
- Siga até todas as tasks da raia estarem concluídas ou bloqueadas. Retorne, por task: `concluida` ou `bloqueada`, commit, comandos com resultado e itens simulados.

### Enquanto os executores rodam

A sessão coordenadora não edita código nem roda build ou testes no checkout principal: a base tem de continuar a mesma. Aguarde o estado terminal de cada um pelo handle; timeout de observação não é término.

**Concluído quando:** todo executor chegou a estado terminal confirmado.

## 4. Receber cada raia

1. Leia os commits da raia: `git log [base das raias]..sdd-raia/[slug]/[raia] --grep "SDD-Task: [slug]/"`. O commit vence o texto de retorno: task sem commit não foi concluída.
2. Confira o alcance: `git -C [worktree] diff --name-only [base das raias]..HEAD` contra o `Alcance` da raia. Arquivo fora dele é achado a julgar antes de integrar.
3. Aplique a cada task a revisão do passo 6 do `SKILL.md`, sobre o diff da task e com os comandos do perfil de qualidade rodados no worktree. A correção, aqui, é do executor, não desta sessão.
4. Devolva os defeitos ao executor da raia, com os achados e as evidências: continue o mesmo subagente quando o host permitir (no Claude Code, `SendMessage`); senão, lance um executor novo no mesmo worktree com as tasks e os achados. Atualize `active_work` e some um em `Devoluções` a cada devolução. Receba de novo por esta seção.
5. Task com duas devoluções sem progresso, ou que o executor registrou `bloqueada`, volta à execução sequencial no fecho, junto com as tasks da raia que dependem dela. Bloqueio que pede mudança de escopo ou de contrato vai antes ao usuário, como desvio, com as alternativas.

**Concluído quando:** cada task da raia está aprovada com commit, ou destinada ao fecho com a causa registrada, e `git -C [worktree] status --porcelain` está vazio.

## 5. Integrar

Uma raia por vez, no checkout principal:

1. Grave na seção `Paralelismo` de `tasks.md` a raia como `integrando [commit de topo]`.
2. Rode o squash da branch da raia (até o último commit aprovado quando alguma task foi destinada ao fecho, não do topo):

   ```bash
   git merge --squash sdd-raia/[slug]/[raia]
   ```

   Conflito é sinal de que o recorte errou a premissa de arquivos disjuntos: resolva-o aqui preservando os dois lados, registre em `Problemas e soluções` e some um em `Conflitos`. Conflito cuja solução pede escolha de design vai ao usuário como desvio, com as alternativas; `git reset --merge` desfaz o merge enquanto a decisão não vem.
3. Rode build e testes do conjunto integrado, serializados. Falha aqui é defeito de integração: corrija no checkout principal e some um em `Conflitos`; falha que pede escolha de design vai ao usuário como desvio. Siga somente com a validação passando.
4. Aplique o passo 7 do `SKILL.md` a cada task integrada (mover para `done/` com handoff, atualizar `tasks.md` — links, `Estado`, `fim` e `Paralelismo` para `integrada (raia [commit de topo])` —, atualizar `workflow.md`, `checkpoint.json` e `snapshot-contexto.md` quando a fronteira atingir o limiar de pausa, e reportar progresso).
5. Faça stage do código integrado **e de todos os artefatos das specs da feature** conforme `## Commits parciais` de `references/repositorio-git.md` da skill `sdd-orquestrar-fluxo` e commite:

   ```bash
   git commit -m "feat([slug]): raia [raia] (TXX, TYY)" -m "SDD-Raia: [slug]/[raia]"
   ```

   Se precisar de commit posterior de correção de integração, use o trailer `SDD-Raia: [slug]/[raia]` e inclua nele também os artefatos das specs atualizados.
6. Remova o worktree e a branch da raia (`git worktree remove [caminho]`, `git branch -D sdd-raia/[slug]/[raia]`) só quando as duas valem: o topo da branch da raia é o commit gravado em `integrando`, e `git -C [worktree] status --porcelain` está vazio. Sem isso, preserve os dois e informe o que restou.
7. Faça a pausa de sessão de [continuidade-sessao.md](continuidade-sessao.md), com a próxima raia a integrar ou o fecho como próximo passo. Se a pausa gravar novo snapshot ou checkpoint após o commit e o usuário quiser salvar para continuar em outra máquina, commite essas atualizações por `## Commits parciais`.

**Concluído quando:** toda raia tem um commit com `SDD-Raia: [slug]/[raia]` contendo código e specs, validação passando e nenhum worktree de raia totalmente integrada resta.

## 6. Fecho

Execute nesta sessão, pelos passos 3 a 7 do `SKILL.md`, as tasks do grupo Fecho e as destinadas a ele na seção 4. Todo item que um handoff registrou como simulado é ligado de verdade por uma task de fecho ou comprovado na validação do conjunto integrado; o que sobrar é pendência nomeada, não conclusão. Depois siga ao passo 8 do `SKILL.md`. A sessão coordenadora integrou o código e conta como autora (`autoria_codigo: sim`): a revisão global é delegada como no modo sequencial, com `git_base` como `--base`.

## Retomar

Com `Decisão: paralelo` e trabalho em curso, reconcilie antes de despachar qualquer coisa. A conferência de worktree limpo de "Conferir antes de começar" vale só antes da primeira task, não na retomada.

| Evidência | Estado | Ação |
| --- | --- | --- |
| `Base das raias` vazia e tasks de fundação pendentes | Fundação em curso | Seguir a seção 1; código não commitado é da task de fundação em andamento |
| Commit com `SDD-Raia: [slug]/[raia]` na branch da feature | Raia integrada, mesmo sem worktree | Seguir dos itens 6 e 7 da seção 5 (remoção do worktree/branch e pausa); nunca integrar a mesma raia duas vezes |
| Branch com commits `SDD-Task` depois da base, sem commit de raia, e nenhum executor em execução | Raia entregue | Receber (seção 4) |
| Executor em `active_work` sem término confirmado | Raia incerta | Conferir o handle. Só com término confirmado, ler os commits e `git -C [worktree] status --porcelain`; mudança não commitada fica como está, e um executor novo é lançado no mesmo worktree com as tasks sem commit, avisado dela |
| `Base das raias` gravada, sem branch nem worktree da raia | Raia não aberta | Abrir (seção 2) a partir da `Base das raias` |
