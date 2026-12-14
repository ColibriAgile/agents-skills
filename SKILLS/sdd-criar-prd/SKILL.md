---
name: sdd-criar-prd
description: PRD SDD quando solicitado criar ou atualizar requisitos de produto; não define arquitetura nem tasks.
argument-hint: --prompt "descrição da feature" [--atualizar]
---

# Criar PRD SDD

1. Em uso avulso, leia integralmente `references/repositorio-git.md` da skill `sdd-orquestrar-fluxo` e faça a conferência do repositório antes de ler o código ou gravar. Extraia problema, resultado e slug do pedido. Resolva `tasks/prd-[slug]/prd.md`; se existir, reutilize sem sobrescrever. Atualize apenas quando autorizado; preserve IDs inalterados. Quando `tasks/prd-[slug]/snapshot-contexto.md` existir, carregue-o pelo ramo Carregar da skill `sdd-snapshot` antes de ler fontes. Com `brief.md` aprovado na pasta, leia integralmente `references/reconciliacao-brief.md` da skill `sdd-explorar-conceito` e siga-a: o brief é a primeira fonte do PRD, suas alternativas de produto vão para `Alternativas descartadas`, e a reconciliação acontece antes do passo 4.
   **Saída:** destino e operação inequívocos; solicite apenas a informação ausente que impeça identificá-los.
2. Inventarie usuários, jornadas, métricas, RF, RNF, restrições, dependências, acessibilidade e fora de escopo. Consulte evidência local antes de pesquisar regras públicas ou integrações em fontes primárias; artefatos de outras features em `tasks/prd-*` não são evidência do comportamento atual, que está no código, e não são editados aqui; envie exploradores somente leitura só quando a evidência local se espalhar por muitos arquivos. Registre origem e diferencie fato, premissa e decisão de produto; pergunte apenas sobre lacunas que mudem escopo ou aceite, no formato de [references/perguntas.md](references/perguntas.md), lido integralmente antes da primeira pergunta.
   **Saída:** cada obrigação tem evidência ou premissa explícita; decisões bloqueantes estão identificadas.
3. Ao redigir, leia integralmente [assets/prd.template.md](assets/prd.template.md). Use IDs estáveis `RF-01`, `RNF-01`, `US-01` e aceite observável. Mantenha arquitetura e sequenciamento na TechSpec. Registre restrições de stack fornecidas sem presumir que todo repositório seja desktop. Com chamado do Jira associado (`jira` do checkpoint ou chave do pedido), preencha a linha `Chamado` do template; sem chamado, remova-a. Versão alvo decidida pela conferência de versão de `references/chamado-jira.md` da skill `sdd-orquestrar-fluxo` entra em `Restrições e dependências`.
   Grave as histórias em `tasks/prd-[slug]/historias.md` a partir de [assets/historias.template.md](assets/historias.template.md), lido integralmente: cada `US-NN` com critérios `AC-N` e bordas `EC-N`, depois de sondar a história pela varredura de bordas do template. No PRD, `Histórias e jornadas` vira o índice desse arquivo e o aceite de cada `RF` cita os `US-NN.AC-N` que o comprovam, sem repeti-los. Com `nivel: sdd-enxuto` no checkpoint, as histórias ficam na tabela do PRD e `historias.md` não é criado.
   **Saída:** todas as seções aplicáveis preenchidas; IDs únicos; nenhum requisito sem aceite; toda história com ao menos um `AC` e com as dez classes da varredura sondadas.
4. Grave somente o PRD e `historias.md` e reporte caminho, pendências e obrigações adicionadas, alteradas ou removidas. Aponte derivados a revalidar sem editá-los. No fluxo orquestrado, devolva o artefato para HIL de produto; autorização anterior vale para o escopo que ela cobre. Em uso avulso, faça a pausa de sessão desse protocolo com `sdd-criar-techspec` como próximo passo.
   **Saída:** PRD revisável em disco; divergências de fontes e IDs conflitantes resolvidos ou explicitamente pendentes.

Leia cada fonte uma vez por versão; use links para evidências extensas. Em atualização, preserve seções inalteradas para reduzir diff e contexto.
