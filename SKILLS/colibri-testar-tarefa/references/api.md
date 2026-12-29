# Casos de API e serviço

## Endereços

As portas valem para a instalação padrão. A seção `[Portas]` de `C:/Sistema Colibri/master/config/ncrmaster.cfg` tem as portas desta máquina: leia só essa seção, porque o arquivo também guarda senhas.

| Serviço | Porta | Contrato e saúde | Pasta de log |
|---|---|---|---|
| CIS (`colibri_server`) | 4300 | `../../colibri-cis-testes/SKILL.md`, Referência do ambiente | `ColibriServer` |
| PIS (`colibri_pis`) | 5001 | `/openapi/v1.json`, `/openapi/v2.json`, `/healthz` | `Pos.Integration.Service` |
| DConnect (`colibri_dconnect`) | 5600 | `/openapi/v1.json` (pede autenticação), `/healthz` | `DConnect` |
| Outros | `[Portas]` | tente `/openapi/v1.json` e `/healthz` | a pasta com o nome do serviço |

No PIS, o header `X-API-Version` escolhe a versão da API. Sem ele, vale a `1.0`.

## Autenticação

No CIS e no PIS, use as credenciais de teste da skill `colibri-cis-testes`. Quando o caso depende de quem faz a chamada (funcionário com turno aberto, sem permissão), peça no plano 1 credencial por perfil. Se um serviço responde `401` fora do previsto, **pergunte** a credencial. Para um login real, crie na pasta da execução um script que pede usuário e senha com `Read-Host -AsSecureString`, faz as chamadas e grava só as respostas. O usuário roda esse script no terminal dele, e a senha não passa pela conversa.

A rota `/v1/aplicativo/info/` do CIS devolve a string de conexão com a senha do banco. Extraia só `dados.app` e `dados.conexao.banco` no próprio comando, sem mostrar o corpo.

## Banco de dados

- **SQL Server:** `sqlcmd -E`, com o servidor e o banco que `-Acao Status` mostra.
- **PostgreSQL do Colibri:** o serviço `colibri_embedded_pgsql`, na porta `pgsql` de `[Portas]` (4500 por padrão). A máquina pode ter outros PostgreSQL: confira a porta. Use `psql -w` com o acesso que o usuário deixou pronto (`pgpass.conf` ou `PGPASSWORD`). Sem acesso, peça no plano. Se ele não vem, a conferência usa a API e o log, ou o caso é **Bloqueado**.

## Como testar

1. Monte a requisição pelo contrato do serviço instalado, não pelo código: uma diferença entre o contrato e o roteiro já é um achado.
2. Confira 3 coisas: o status e o corpo da resposta; o efeito, por uma consulta `GET` ou `SELECT`; e o log.
3. Num `POST` ou `PUT`, repita a mesma requisição e confira se o efeito duplicou.
4. Grave a requisição e a resposta em `<id do caso>/requisicao.http`.

## Delivery

Os pedidos de iFood, OpenDelivery e UaiRango vêm do DeliveryMock (pacote `DMock`, serviço `colibri_d_mock`). Antes do caso, confira:

1. O serviço está no ar, na porta `d-mock` de `[Portas]`.
2. A tela do mock tem o cenário do caso. Se não tem, veja se o plano precisa de uma versão maior do `DMock`.
3. Há uma loja ativa no Dashboard do DConnect, e as chamadas dela aparecem no tráfego que o mock mostra. Sem chamadas no mock, a loja aponta para a plataforma real: pare o caso.

Se um item falha e o usuário não consegue resolver, o caso é **Bloqueado**.
