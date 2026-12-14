# Contrato público — [nome da feature]

A superfície que um consumidor usa, escrita **como se a feature já estivesse em produção**. Congela o que se envia e o que se recebe antes do interior ser projetado: a TechSpec é desenhada para servir este contrato, e `testes.md` usa estes exemplos nos casos de integração e E2E.

## Regras

- **Como em produção.** Nomes, valores e saídas reais. Valor ainda não decidido é pergunta de design, nunca `<a definir>`.
- **Nada do interior.** Sem classe, tabela, pacote ou arquitetura: isso mora na TechSpec. Aqui fica só o que o consumidor escreve e o que ele vê.
- **Exemplo em par.** O que se envia e o que volta. Requisição sem resposta, comando sem saída ou arquivo sem o efeito observado é meio exemplo.
- **Teste de qualidade.** Colado na documentação como página de uso, um consumidor novo consegue usar sem perguntar nada.

Mantenha só as seções cuja superfície a feature tem e apague as outras.

## Caminho principal

[A menor sequência real, do zero ao valor central da feature, como uma transcrição: o que se envia, o que volta.]

## API HTTP

[Por rota: método, caminho, corpo enviado e corpo devolvido com valores realistas e o status do sucesso e de cada falha documentada.]

## Eventos e mensagens

[Por evento: nome, quando é publicado, payload completo de exemplo e o que o consumidor pode supor sobre ordem e repetição.]

## Arquivos e configuração

[O arquivo final completo, onde ele fica e quem o lê; cada chave com valor padrão e efeito observável.]

## Linha de comando

[Por comando: a chamada, a saída para pessoas, a saída estruturada e o código de saída, incluindo as chamadas com falha que o usuário vai encontrar.]

## Erros

| Condição | O que o consumidor recebe (mensagem, código, formato) | Ação indicada |
| --- | --- | --- |
| [condição] | `[valor exato]` | [o que fazer] |

## Compatibilidade

| Item alterado | Classe | Regra |
| --- | --- | --- |
| [campo, rota, chave] | dado persistido / superfície pública / código interno | [migração sem perda \| convivência com a versão anterior e prazo de remoção \| troca direta] |
