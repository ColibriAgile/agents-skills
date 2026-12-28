# Casos de POS e outros programas Windows

O padrão destes casos é **Assistido**. Eles só são automáticos quando a sessão tem uma ferramenta de controle do computador (computer use) e o usuário autorizou o uso no programa.

Primeiro, procure um caminho sem tela: a regra do caso pode estar numa rota do CIS ou do PIS, num script do banco ou na abertura do programa. Teste esse caminho como automático e deixe para a pessoa só a parte da tela.

## Como conduzir um caso assistido

1. Prepare tudo antes de chamar a pessoa: massa de dados, configuração e permissões.
2. Mostre 1 caso por vez: a ação em passos curtos, com o nome dos botões, e o que observar.
3. Espere a pessoa dizer que terminou ou o que viu.
4. Confira o resultado sem depender só do relato: o log no intervalo do caso, as linhas gravadas no banco e a consulta pela API.
5. Se o relato e o log divergem, o caso é **Falhou**, com os 2 lados na evidência.

## Logs

| Programa | Pasta |
|---|---|
| POS | `colibriPOS` |
| Back Office | `colibriBackOffice` |
| Plugins | `Plugins.Manager`, `Plugin.Payment`, `plugin.fiscal`, `Plugin.DConnect` |

Se o caso diz "o log não mostra o erro X", confira também que o log tem linhas no intervalo: um log vazio não prova nada.

## TEF e nota fiscal

- **TEF:** confira o ambiente de homologação e o cartão de teste com a pessoa. Anote o NSU de cada transação.
- **Venda de teste:** encerrar uma venda no POS pode emitir a nota sozinho. Antes da primeira venda, confira com o usuário o ambiente fiscal e para onde os serviços do item 4 do passo 2 enviam os dados: a restauração do banco não desfaz uma nota nem um envio.
- **Nota fiscal:** confira homologação (`tpAmb` 2) no XML da primeira nota antes de emitir as outras.
