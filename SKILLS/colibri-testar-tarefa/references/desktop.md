# Casos de POS e outros programas Windows

O padrão destes casos é **Assistido**. Eles só são automáticos quando a sessão tem uma ferramenta de controle do computador (computer use) e o usuário autorizou o uso no programa.

Primeiro, procure um caminho sem tela: a regra do caso pode estar numa rota do CIS ou do PIS, num script do banco ou na abertura do programa. Teste esse caminho como automático e deixe para a pessoa só a parte da tela.

## Versão em execução

O pacote `completo` no Master não prova que o terminal abriu a versão nova. Antes do primeiro caso de cada programa, confira a versão que está aberta: a entrada `Version Info` (`FileVersion`) que o programa grava no log quando abre, ou `(Get-Item <exe>).VersionInfo.FileVersion`. Se a versão é diferente da do plano, peça para fechar e abrir o programa. Se ela continua diferente, os casos do programa ficam **Bloqueados**.

## Logs

| Programa | Pasta |
|---|---|
| POS | `colibriPOS` |
| Back Office | `colibriBackOffice` |
| Plugins | `Plugins.Manager`, `Plugin.Payment`, `plugin.fiscal`, `Plugin.DConnect` |

## TEF e nota fiscal

- **TEF:** confira o ambiente de homologação e o cartão de teste com a pessoa. Anote o NSU de cada transação.
- **Venda de teste:** encerrar uma venda no POS pode emitir a nota sozinho. Antes da primeira venda, confira com o usuário o ambiente fiscal e para onde os serviços do item 4 do passo 2 enviam os dados: a restauração do banco não desfaz uma nota nem um envio.
- **Nota fiscal:** confira homologação (`tpAmb` 2) no XML da primeira nota antes de emitir as outras.
