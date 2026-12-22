# SpoolIQ Desktop

Aplicativo desktop (macOS e Windows) do SpoolIQ, para gerenciar orçamentos de
impressão 3D de ponta a ponta: quadro kanban, editor com preço calculado em
tempo real, clientes, catálogo e estoque de filamentos, presets, configurações
da empresa, assinatura e painel administrativo da plataforma.

Construído em Flutter sobre o design system **Forma** (tema `forma_theme_spooliq`)
e a API SpoolIQ (`https://api.spooliq.com/v1`).

## Requisitos

- Flutter 3.47.6 via [fvm](https://fvm.app) (`.fvmrc`)
- Token de leitura do pub privado do Forma:
  `dart pub token add https://pub.rodolfodebonis.com.br` (no CI: secret `PUB_TOKEN`)
- macOS: Xcode 16+. Windows: Visual Studio 2022 com "Desktop development with C++"

## Rodando

```sh
fvm flutter pub get

# macOS (flavors: development, staging, production)
fvm flutter run -d macos --flavor development -t lib/main_development.dart

# Windows (sem flavors nativos; o entry point define o ambiente)
fvm flutter run -d windows -t lib/main_development.dart
```

| Flavor | API padrão |
|---|---|
| development | `http://localhost:8080/v1` (rode o backend `../spooliq`) |
| staging | `https://api.spooliq.stg.rb.lab/v1` |
| production | `https://api.spooliq.com/v1` |

Overrides via `--dart-define`: `API_BASE_URL`, `PUBLIC_BUDGET_BASE_URL`,
`SENTRY_DSN` (sem DSN o Sentry fica desligado).

## Atalhos

| Atalho | Ação |
|---|---|
| ⌘K / Ctrl+K | Paleta de comandos (navegar, buscar orçamentos e clientes, ações) |
| ⌘N / Ctrl+N | Novo orçamento |
| ⌘S / Ctrl+S | Salvar no editor de orçamento |
| Esc | Fecha diálogos, painéis e menus |

## Qualidade

```sh
fvm flutter analyze
fvm flutter test
```

Arquitetura e convenções: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md).

## Build de distribuição

```sh
fvm flutter build macos --release --flavor production -t lib/main_production.dart
fvm flutter build windows --release -t lib/main_production.dart
```

O CI (`.github/workflows/ci.yml`) roda analyze/test e gera os artefatos de macOS
e Windows. Segredos: `PUB_TOKEN` (pub privado) e `SENTRY_DSN` (opcional).

Nas tags `v*`, o CI assina e notariza o app do macOS. O certificado vem do repositório
privado `apple-signing` (fastlane match), e os segredos ficam no ambiente `release` do GitHub:
`MATCH_PASSWORD`, `MATCH_GIT_PRIVATE_KEY`, `APPLE_API_KEY_P8`, `APPLE_API_KEY_ID` e
`APPLE_API_ISSUER_ID`. Nos PRs, o app sai com assinatura ad-hoc.
