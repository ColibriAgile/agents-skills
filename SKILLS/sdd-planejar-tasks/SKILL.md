---
name: sdd-planejar-tasks
description: Tasks SDD quando é preciso decompor PRD e TechSpec em um DAG executável; não implementa a feature.
argument-hint: --prd nome-da-feature [--atualizar]
---

# Planejar tasks SDD

1. Em uso avulso, leia integralmente `references/repositorio-git.md` da skill `sdd-orquestrar-fluxo` e faça a conferência do repositório antes de ler o código ou gravar. Resolva `tasks/prd-[slug]/`. Quando `snapshot-contexto.md` existir ali, carregue-o antes pelo ramo Carregar da skill `sdd-snapshot`. Exija e leia `prd.md` e `techspec.md`, nessa ordem, uma vez por versão, e depois os que existirem entre `historias.md`, `contrato-publico.md`, `mapa-ui.md` e `testes.md`. Depois inventarie `tasks.md`, `task_*.md` e `done/task_*.md`. Reutilize plano existente sem sobrescrever; para atualização autorizada, preserve IDs, handoffs e tasks concluídas.
   **Saída:** fontes e estado reconciliados; links quebrados ou IDs conflitantes bloqueiam apenas a atualização afetada.
2. Extraia em uma passagem obrigações, decisões, componentes, riscos e testes. Preserve IDs; para fontes legadas, atribua IDs locais e seção de origem. Mapeie cada item a entrega e evidência, ou pendência que altere escopo/aceite.
   **Saída:** inventário completo e rastreável, incluindo limites fora de escopo.
3. Use fatias verticais: um resultado revisável, implementação e testes na mesma task. A primeira task, ou a primeira depois da fundação, entrega o problema motivador do PRD de ponta a ponta. Com `testes.md`, cada `TC` pertence a exatamente uma task, que o cita em `Verificação`. Separe fundação apenas quando desbloquear múltiplas entregas ou permitir migração independente. Modele dependências acíclicas e colisões de arquivos/contratos; numere novas tasks após o maior ID na raiz e em `done/`. As tasks rodam uma por vez numa única sessão escritora, salvo as raias de uma execução paralela decidida pelo humano: dimensione cada uma para caber numa sessão com folga para exploração, testes e revisão, e nomeie em `Contexto a recuperar sob demanda` as poucas fontes de que uma sessão nova precisa.
   Com `nivel: sdd-egm` no checkpoint, cada arquivo de task vem do `Plano de implementação detalhado` da TechSpec, e cada linha do plano cabe em alguma task; arquivo que falta no plano volta à TechSpec, não entra direto na task.
   **Saída:** todo item não pendente tem task; toda task tem origem, limites, dependências e verificação; nenhum `TC` sem task nem em duas tasks.
4. Aplique o perfil da TechSpec. Em desktop C#/.NET, omita E2E inclusive local e registre a exclusão; mantenha unitários, integração pertinente e roteiro manual para aceite visual. Em repositórios mistos, classifique por projeto. Para outros alvos, E2E somente quando pertinente ao contrato.
   Prefira validação local que comprove o comportamento. Um fake não comprova semântica do serviço real: preserve lacunas. Registre ambiente necessário e autorização existente; se faltar decisão indispensável, mantenha a obrigação pendente e prepare as tasks independentes.
   **Saída:** comandos reais e pré-requisitos conhecidos; nenhuma obrigação desapareceu para baratear testes.
5. Ao gerar contratos, leia integralmente [assets/tasks.template.md](assets/tasks.template.md) e [assets/task.template.md](assets/task.template.md). Grave o rascunho revisável antes de pedir HIL. Use `tasks.md` como fonte do DAG, links e estado; copie apenas invariantes curtos nas tasks e referencie detalhes da TechSpec. Depois de gravar o rascunho, informe o plano conforme `references/relatorio-progresso.md` da skill `sdd-orquestrar-tasks`.
   **Saída:** manifesto e tasks existem; links resolvem; IDs únicos; nenhum placeholder fora do handoff inicial.
6. Julgue o paralelismo quando o plano tem três tasks ou mais e o nível não é `sdd-enxuto`: leia integralmente [references/paralelismo.md](references/paralelismo.md) e siga-a. Nos demais planos, grave na seção `Paralelismo` de `tasks.md` a recomendação `sequencial` com esse motivo.
   **Saída:** seção `Paralelismo` gravada com recomendação e evidência; `Decisão: pendente` quando a recomendação é `paralelo`, `Decisão: sequencial (recomendação)` nos demais casos.
7. Confira cobertura, rastreabilidade, DAG, atomicidade, comandos, ambiente e idempotência. Apresente o plano com riscos e pendências e, quando a recomendação for `paralelo`, as raias, o caminho crítico contra o total e o custo, como decisão separada do humano. Devolva ao HIL do orquestrador; em uso avulso, obtenha aprovação antes da implementação apenas se ela ainda não estiver autorizada, e faça a pausa de sessão desse protocolo com `sdd-orquestrar-tasks` como próximo passo.
   **Saída:** plano pronto para execução no escopo aprovado ou bloqueios associados a IDs concretos.

Se uma fonte mudar durante o planejamento, reconcilie o inventário e invalide apenas os derivados afetados. Falta de PRD/TechSpec direciona à skill criadora correspondente. Estado mutável fica depois das fontes; leia somente o código necessário para resolver caminhos ou comandos.
