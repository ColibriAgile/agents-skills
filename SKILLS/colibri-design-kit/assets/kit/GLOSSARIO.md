# Glossário do Design Kit

Nome de cada elemento visual da linha Colibri, com a classe do kit. Para ver cada um desenhado, abra [`glossario.html`](glossario.html) no navegador (usa os CSS desta pasta, com botões de tema claro e escuro). Termos próprios de uma aplicação ficam no repositório dela. As regras completas estão no `DESIGN.md` do kit (seções 6, 7 e 9).

Regra de ouro: use o nome da coluna **Termo** e, na dúvida, cite a **Classe**.

## Etiquetas e marcas

| Termo | Classe | Use para | Evite chamar de |
|---|---|---|---|
| **Etiqueta** (tag) | `.cm-tag` + `--success`, `--warning`, `--danger`, `--muted`, `--solid` | Estado curto, módulo, chave, local. | pílula, label, badge, chip |
| **Etiqueta de novidade na lateral** | `.cm-nav__badge.cm-nav__badge--new` | Destacar item recém-lançado no menu lateral (ex.: "Novo"), só enquanto for novidade; texto em `--cm-font`, sem caixa alta | pílula, badge, chip |
| Opção sim/não | `.cm-tag` com `bi-check-circle-fill`; `.cm-tag--off` com `bi-x-circle` | Mostrar opção ligada ou desligada de um registro | — |
| Etiqueta-filtro | `.cm-tag-filter` (`.is-active`) | Contagem que também filtra a lista | — |
| Selo | `.ct-tag` (perfil Operação) | Mesmo papel da etiqueta nas telas de toque. Só existe no perfil Operação; o admin usa a etiqueta | — |

## Botões

| Termo | Classe | Use para | Evite chamar de |
|---|---|---|---|
| **Botão** | `.cm-btn`, `--primary`, `--sm` | Ação da página | — |
| Grupo de botões | `.cm-btn-group` (`--compact` + `.cm-btn--toggle` para alternar) | Botões com moldura lado a lado; o principal na ponta direita, sem ícone | botões soltos com espaço |
| Botão de ícone (ação de linha) | `.cm-icon-btn` (`--danger`) | Ação na linha: só ícone, com `title` e `aria-label` | — |
| Ação destrutiva secundária | `.cm-btn--danger-text` | Excluir o item de dentro do diálogo de edição, à esquerda | — |

## Avisos e estados

| Termo | Classe | Use para | Evite chamar de |
|---|---|---|---|
| **Aviso** | `.cm-notice` (`--success`, `--warning`, `--danger`) | Situação ou conexão, sem bloquear | alerta |
| **Alerta** | `.cm-alert` | Erro que bloqueia, com a causa e o próximo passo | aviso |
| Vazio | `.cm-empty` | Lista ou painel sem dados: ícone e uma frase | — |
| Carregamento | `bi-arrow-repeat cm-spin`; modal global "Aguarde..." | Espera de dados | — |
| Notificação | PNotify (`Notificacao.sucesso/erro`) | Mensagem curta no canto superior direito; lugar do "Desfazer" | toast |

## Camadas

| Termo | Classe | Use para | Evite chamar de |
|---|---|---|---|
| **Diálogo** | `.cm-dialog` (no Angular: `.modal` adaptado) | Pergunta ou formulário curto; confirmar exclusão | popup, modal |
| **Diálogo do POS** | Avalonia: janela que herda de `DialogoPos` (`Window.dialogo-pos`), da `_lib` | Diálogo próprio de um plugin ou aplicação sobre o POS, com mouse, teclado e toque (perfil Operação, seção 9). Sem desenho no `glossario.html`, que só mostra o CSS | tela, form, popup |
| Dica de atalho | Avalonia: `BotaoAtalho` (`TextBlock.dica-atalho`) | A tecla de atalho na linha do texto do botão ("Procurar F3") | — |
| **Painel lateral** (gaveta) | `.cm-drawer` (`.is-open`) | Conteúdo que desliza da direita | — |
| Menu suspenso | `.cm-menu` (`.cm-menu__title`, `.cm-menu__sep`) | Lista de ações abertas por um botão | dropdown |

## Contêineres

| Termo | Classe | Use para | Evite chamar de |
|---|---|---|---|
| **Painel** | `.cm-panel` (`.cm-panel.cm-form`) | Quadro com moldura que agrupa formulário ou tabela | — (não é o painel lateral) |
| **Cartão** | `.cm-card` / `.cm-cards` | Resumo na página inicial: ícone, título, etiqueta, valor | card (`.cp-card` é do KDS) |
| Cartão de resumo | `.cm-tile` | Um pedido no Kanban do painel de operação | — |
| Barra de ferramentas | `.cm-toolbar` (`.cm-toolbar__end`) | Primeira linha da página: busca ou contexto, aviso e ações | — |
| Seção | `.cm-section__head` (`__title`, `__count`, `__tools`) | Título de bloco com contagem e ferramentas | — |

## Tabelas e listas

| Termo | Classe | Use para | Evite chamar de |
|---|---|---|---|
| **Tabela** | `.cm-table` (`--cm-cols`; `__head`, `__item`, `__row`, `.cm-cell--end`) | Lista de registros em colunas | grid |
| Ordenação | `.cm-sort` | Cabeçalho que ordena, com uma só seta | — |
| Alça de arrasto | `.cm-drag-handle` | Único ponto que arrasta a linha | — |
| Seta de detalhes | `.cm-disclosure` | Abrir ou fechar o detalhe da linha | — |

## Formulários

| Termo | Classe | Use para | Evite chamar de |
|---|---|---|---|
| **Campo** | `.cm-field` (`__label`, `.cm-input`, `__error`) | Rótulo visível, controle e erro | label (é só o rótulo) |
| Campo com unidade | `.cm-input-group` + `.cm-input-addon` | Campo unido a botão, prefixo ou sufixo | — |
| **Chave liga/desliga** | `.cm-switch` | Ligar ou desligar recurso ou item, com "Sim"/"Não" | caixa de seleção |
| Caixa de seleção | `.cm-check` | Escolher itens, marcar opções, aceitar termo | — |
| Opções exclusivas | `.cm-choices` / `.cm-choice` | Uma opção entre poucas, com descrição | — |

## Termos a evitar

- **Pílula:** não é componente. É uma forma proibida para botões, abas e selos (`DESIGN.md`, seção 9). A etiqueta comum já tem canto de 10 px. Única exceção: a tag de alérgeno do perfil Produção.
- **Label:** só o rótulo de um campo. **Badge** e **chip** não existem: é a etiqueta.
- **Popup, modal, toast:** diga diálogo, painel lateral ou notificação. `confirm()` e `alert()` do navegador não são permitidos.
- **Painel:** sem outra palavra, é o `.cm-panel`. Para o que desliza da direita, diga painel lateral ou gaveta.
