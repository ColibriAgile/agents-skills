# Casos de POS e outros programas Windows

Primeiro, procure um caminho sem tela: a regra do caso pode estar numa rota do CIS ou do PIS, num script do banco ou na abertura do programa. Teste esse caminho como automático.

## Tela sem mouse nem teclado

A pessoa continua a usar a máquina durante os testes. Numa tela Windows (Delphi, Windows Forms), a skill age sem mover o cursor, sem enviar teclas e sem tirar o foco da janela em uso. O programa pode ficar minimizado.

- **Ler:** use a UI Automation pelo PowerShell (`System.Windows.Automation`) para achar a janela e os controles e ler os nomes, os valores e o `NativeWindowHandle`. A leitura não muda o foco.
- **Agir:** envie mensagens de janela ao handle do controle: `WM_SETTEXT` para um texto, `BM_CLICK` para um botão ou uma caixa de marcação. Use `PostMessage` quando o clique abre uma janela modal, porque o `SendMessage` só volta quando ela fecha.
- **Fora:** os padrões de ação da UI Automation (`Invoke`, `Toggle`, `SetValue`) tiram o foco da janela em uso. As ferramentas que controlam o mouse ou o teclado (computer use, Windows MCP, `SendKeys`, `SendInput`) e as chamadas que trazem a janela para a frente só entram com um pedido explícito do usuário.
- **Conferir:** depois da primeira ação em cada programa, confira que a janela em primeiro plano (`GetForegroundWindow`) é a mesma de antes. Se ela mudou, pare de agir nesse programa.
- **Evidência:** os valores lidos nos controles, o log e o banco. Uma captura de tela só entra com a janela visível.

A parte do caso que estas mensagens não alcançam é **Assistida**: um controle sem handle (`TSpeedButton`, `TLabel`, grade de terceiros), um gesto de mouse ou um equipamento.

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
