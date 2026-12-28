# Casos de tela web

Use a ferramenta de navegador da sessão (Claude in Chrome, Playwright). Sem uma, os casos de tela web são **Assistidos**.

Os endereços valem para a instalação padrão. A porta de cada serviço nesta máquina está na seção `[Portas]`: veja Endereços em `api.md`.

| Tela | Endereço padrão |
|---|---|
| Master | `http://localhost:4000` |
| DConnect (Dashboard) | `http://localhost:5600` |
| KDS | `http://localhost:6500` |
| Totem | `http://localhost:6700` |
| Menu | `http://localhost:6800` |

1. Se a tela pede login, peça ao usuário para entrar.
2. Recarregue sem cache antes do primeiro caso: o navegador pode mostrar a versão anterior ao pacote.
3. Faça a ação pela tela, como o usuário final. Chamar a API no lugar do clique testa outra coisa.
4. Confira o resultado na tela, o console, as requisições com status 4xx ou 5xx e o dado gravado, depois de recarregar a página.
5. Capture a tela antes e depois, e leia cada captura antes do veredito.
6. Se a mudança é visual, repita na largura em que o produto é usado e nos temas claro e escuro que ele tem.
