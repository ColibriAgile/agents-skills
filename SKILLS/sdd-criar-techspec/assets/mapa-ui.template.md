# Mapa de UI — [nome da feature]

Toda superfície visual que a feature toca: onde ela está hoje, o que muda, quais estados existem e de que componentes ela é feita. É inventário, não desenho: congela a superfície antes do interior ser projetado, serve de roteiro ao protótipo e à conferência visual, e `testes.md` tira dele as jornadas de interface.

## Restrições de desenho

- Design system e tokens: [arquivos fonte reais do projeto; em frontend Colibri, o kit e o perfil adotados pelo `colibri-design-kit`]
- Interface verdadeira: desconhecido aparece como desconhecido, pendente não aparece como pronto, e recurso que o sistema não oferece fica ausente, não desabilitado.
- Texto de tela: [guia de redação ou padrão existente que as mensagens seguem]

## Superfícies

| # | Superfície | Tipo | Mudança central | Histórias |
| --- | --- | --- | --- | --- |
| S1 | [tela, diálogo, painel ou componente] | nova/modificada | [mudança em uma linha] | US-01, US-02 |

### S1. [nome]

- **Hoje:** [comportamento atual com `caminho:linha`; omita em superfície nova]
- **Mudança:** [o que a feature faz nela]
- **Estados:** [cada estado, vindo dos `AC` e `EC` citados por ID: vazio, carregando, erro, sem permissão, volume alto]
- **Referência visual:** [`caminho do protótipo ou da imagem` | `nenhuma`]

## Plano de componentes

Componha com o que existe. Antes de nomear um componente novo, confira o inventário do projeto e justifique cada primitivo novo contra ele.

| Componente | Novo ou existente | Composto de | Usado em |
| --- | --- | --- | --- |
| `[nome/caminho]` | [estado] | [primitivos] | S1 |

## Sinais e estados

| Estado ou sinal | Primitivo e token existentes |
| --- | --- |
| [erro de validação] | `[componente + token]` |
