# PotyRetiradasApp — Documentação Técnica

## Visão Geral

Aplicativo mobile/web desenvolvido em **Flutter** para o gerenciamento de retiradas mensais de produtos por colaboradores. O sistema permite que operadores registrem e acompanhem retiradas de produtos configurados por período (ano/mês), organizados por unidade e colaborador.

A aplicação se comunica com uma API REST hospedada em:
```
https://potyretiradasapi.bebidaspoty.com.br/api
```

---

## Tecnologias e Dependências

| Pacote | Versão | Finalidade |
|---|---|---|
| `flutter` | SDK | Framework principal |
| `get` | ^4.7.3 | Gerenciamento de estado e navegação (GetX) |
| `dio` | ^5.9.2 | Cliente HTTP para consumo da API |
| `shared_preferences` | ^2.5.5 | Persistência local de dados (token, sessão) |
| `package_info_plus` | ^10.1.0 | Leitura da versão do app |
| `image_picker` | ^1.2.2 | Seleção de imagens |
| `flutter_native_splash` | ^2.4.7 | Tela de splash nativa |
| `flutter_launcher_icons` | ^0.14.4 | Geração de ícones do app |
| `flutter_localizations` | SDK | Localização (pt-BR) |

---

## Estrutura de Pastas

```
lib/
├── main.dart                        # Ponto de entrada da aplicação
├── routes/
│   ├── app_routes.dart              # Constantes de rotas
│   └── app_pages.dart               # Mapeamento de rotas → páginas + controllers
├── data/
│   ├── helpers/
│   │   └── api_helper.dart          # Wrapper genérico para chamadas HTTP
│   ├── models/                      # Modelos de dados (entidades)
│   └── services/                    # Serviços de acesso à API e armazenamento local
└── ui/
    ├── core/
    │   └── themes/
    │       └── app_themes.dart      # Tema visual do app (AppTheme.main)
    └── pages/                       # Telas da aplicação (page + controller por módulo)
        ├── login/
        ├── home/
        ├── retiradas/
        ├── colaboradores/
        ├── usuarios/
        ├── produtos/
        ├── tipos/
        ├── unidades/
        └── configuracoes_mensais/
```

---

## Fluxo de Inicialização (`main.dart`)

1. O app verifica se existe um `accessToken` salvo localmente via `Prefs`.
2. Se o token existir, a rota inicial é `/home`; caso contrário, `/login`.
3. O `GetMaterialApp` é configurado com localização `pt-BR`, tema customizado e todas as páginas registradas.

---

## Autenticação

### Fluxo de Login
- O usuário informa **usuário** e **senha** na `LoginPage`.
- O `LoginController` chama `AutenticacaoService.autenticar()`.
- Caso sucesso, os dados do usuário (token, nome, login, unidadeId, flag de administrador e expiração) são salvos localmente via `Prefs` e o app navega para `/home`.
- Erros são exibidos como `SnackBar` na parte inferior da tela.

### Fluxo de Logout
- `AutenticacaoService.deslogar()` limpa todos os dados do `SharedPreferences`.
- O app redireciona para `/login`.

### Renovação automática de sessão
- O interceptor do `ApiService` detecta respostas `401 Unauthorized`.
- Ao receber um 401, todos os dados locais são apagados e o usuário é redirecionado para o login automaticamente.

---

## Camada de Dados

### `ApiService`

Centraliza a instância do `Dio` com:
- **Base URL**: `https://potyretiradasapi.bebidaspoty.com.br/api`
- **Timeout**: 60 segundos (conexão, recebimento e envio)
- **Interceptor de request**: injeta o `Bearer token` em todos os headers.
- **Interceptor de error**: trata 401 com logout automático.

### `ApiHelper`

Wrapper genérico e tipado para todas as chamadas HTTP. Retorna um `ResponseModel<T>` que pode ser:
- `Success<T>`: contém o dado deserializado.
- `Failure<T>`: contém mensagem de erro e código de status HTTP.

A lógica de extração de mensagem de erro trata os campos `mensagem`, `message` e `Resposta` da resposta da API, além dos status 401, 403 e 500.

### `Prefs`

Abstração sobre `SharedPreferences` para leitura e escrita de `String`, `bool` e `int`. Campos armazenados:

| Chave | Tipo | Conteúdo |
|---|---|---|
| `accessToken` | String | JWT de autenticação |
| `usuarioId` | String | ID do usuário logado |
| `nome` | String | Nome do usuário |
| `login` | String | Login do usuário |
| `administrador` | bool | Flag de permissão de administrador |
| `unidadeId` | int | ID da unidade vinculada ao usuário |
| `expiraEm` | String | Data de expiração do token (ISO 8601) |

---

## Modelos de Dados

| Modelo | Descrição |
|---|---|
| `AutenticacaoModel` | Resposta do login: token, expiração e dados do usuário |
| `UsuarioAutenticadoModel` | Sub-modelo do usuário dentro de `AutenticacaoModel` |
| `ColaboradorModel` | Entidade colaborador (CRUD completo) |
| `ProdutoModel` | Entidade produto (CRUD completo) |
| `UnidadeModel` | Entidade unidade (CRUD completo) |
| `TipoModel` | Entidade tipo de produto (CRUD completo) |
| `UsuarioModel` | Entidade usuário do sistema (CRUD completo) |
| `RetiradaMensalModel` | Retirada mensal criada |
| `CriarRetiradaMensalModel` | Payload de criação de retirada |
| `ProdutoRetiradaRequestModel` | Produto + quantidade dentro de uma retirada |
| `HistoricoRetiradaModel` | Retirada com lista de produtos para exibição no histórico |
| `ProdutoHistoricoRetiradaModel` | Sub-modelo de produto no histórico |
| `ProdutoConfiguradoMesModel` | Produto disponível para retirada no mês/unidade |
| `ConfiguracaoMensalProdutoModel` | Configuração mensal de produto (CRUD completo) |
| `ResponseModel<T>` | Sealed class com `Success<T>` e `Failure<T>` |

---

## Serviços

| Serviço | Endpoints principais |
|---|---|
| `AutenticacaoService` | `POST /auth/login`, logout local |
| `ColaboradorService` | `GET /colaboradores`, `POST`, `PUT /:id`, `DELETE /:id` |
| `ProdutoService` | `GET /produtos`, `POST`, `PUT /:id`, `DELETE /:id` |
| `UnidadeService` | `GET /unidades`, `POST`, `PUT /:id`, `DELETE /:id` |
| `TipoService` | `GET /tipos`, `POST`, `PUT /:id`, `DELETE /:id` |
| `UsuarioService` | `GET /usuarios`, `POST`, `PUT /:id`, `DELETE /:id` |
| `RetiradaMensalService` | `GET /retiradas-mensais/ano-mes/:anoMes`, `POST /retiradas-mensais`, produtos configurados por unidade/mês |
| `ConfiguracaoMensalProdutoService` | `GET /configuracoes-mensais-produtos`, `POST`, `PUT /:id`, `DELETE /:id` |

---

## Navegação e Rotas

O app usa **GetX** para navegação. Todas as rotas são strings constantes definidas em `AppRoutes` e mapeadas em `AppPages`.

| Rota | Página | Controller |
|---|---|---|
| `/login` | `LoginPage` | `LoginController` |
| `/home` | `HomePage` | `HomeController` |
| `/retiradas/nova` | `NovaRetiradaPage` | `NovaRetiradaController` |
| `/retiradas/historico` | `HistoricoRetiradasPage` | `HistoricoRetiradasController` |
| `/unidades` | `UnidadesPage` | `UnidadesController` |
| `/unidades/form` | `UnidadeFormPage` | — |
| `/colaboradores` | `ColaboradoresPage` | `ColaboradoresController` |
| `/colaboradores/form` | `ColaboradorFormPage` | — |
| `/usuarios` | `UsuariosPage` | `UsuariosController` |
| `/usuarios/form` | `UsuarioFormPage` | — |
| `/produtos` | `ProdutosPage` | `ProdutosController` |
| `/produtos/form` | `ProdutoFormPage` | — |
| `/tipos` | `TiposPage` | `TiposController` |
| `/tipos/form` | `TipoFormPage` | — |
| `/configuracoes-mensais` | `ConfiguracoesMensaisPage` | `ConfiguracoesMensaisController` |
| `/configuracoes-mensais/form` | `ConfiguracaoMensalFormPage` | — |

Os controllers são registrados com `Get.lazyPut`, ou seja, instanciados apenas quando a página é acessada.

---

## Módulo de Retiradas

### Nova Retirada (`/retiradas/nova`)
1. Ao abrir, o controller carrega: dados do usuário logado (unidade, nome), lista de colaboradores, tipos de produto e produtos configurados para o mês/unidade atual.
2. O operador seleciona um **colaborador** (com busca por texto) e define as **quantidades** de cada produto disponível.
3. O formulário envia um `POST /retiradas-mensais` com o modelo `CriarRetiradaMensalModel`.

### Histórico de Retiradas (`/retiradas/historico`)
- Lista as retiradas do mês/ano selecionado via `GET /retiradas-mensais/ano-mes/:anoMes`.
- Cada entrada exibe colaborador, data/hora, operador, produtos e quantidades.

---

## Tela Home

- Exibe o nome e login do usuário logado.
- Carrega o resumo de retiradas do mês atual da unidade do usuário.
- Mostra:
  - Quantidade total de retiradas no mês.
  - Quantidade total de itens retirados.
  - Resumo agrupado por produto (acumulando quantidades de todas as retiradas).
- Usuários com flag `administrador = true` têm acesso a funcionalidades extras de gestão.

---

## Configurações Mensais de Produtos

Permite que administradores definam quais produtos e quantidades estão disponíveis para retirada em cada unidade durante um determinado mês (`anoMes` no formato `YYYYMM`).

---

## Padrão de Desenvolvimento

- **Arquitetura**: MVC com GetX (Model + Controller + View por página).
- **Estado reativo**: uso de `.obs` para variáveis reativas e `Obx` / `Rx*` nas views.
- **Tratamento de erros**: todos os erros HTTP passam por `ApiHelper`, que retorna `Failure<T>` com mensagem legível. Os controllers exibem os erros via `Get.snackbar`.
- **Sem geração de código**: o projeto não usa `json_serializable` ou `freezed`; todos os `fromJson`/`toJson` são escritos manualmente.
- **Localização**: configurado para `pt-BR` com delegates do Material, Widgets e Cupertino.

---

## Versão e Build

- Versão atual: `1.1.0` (conforme `pubspec.yaml`)
- SDK Dart mínimo: `^3.10.0`
- A versão é lida em tempo de execução via `PackageInfo.fromPlatform()` e exibida na tela de login.
