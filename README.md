# Rádio Batista Silva — SEM CENSURA (Protótipo Flutter Web & Android APK)

Protótipo funcional fiel ao Design System e às 6 telas de referência da **Rádio Batista Silva — SEM CENSURA** (integrada ao portal editorial **Blog Batista Silva**).

## Estrutura do Projeto
- `01_APLICATIVO_CLIENTE/` — Aplicativo Flutter 3.x (Android & Web) com Riverpod + GoRouter + Design System centralizado.
- `03_PAINEL_ADMIN_BACKEND/` — `ADMIN_ROADMAP.md` preparado para evolução futura (Supabase/PostgreSQL + AzuraCast + WordPress + RSS).
- `04_DOCUMENTACAO/` — `ARCHITECTURE.md` com guia de evolução e substituição das imagens ilustrativas.
- `APKS_COMPILADOS/` — Artefatos compilados (Android `.apk` Release e `web/`).

## Como executar localmente
```bash
cd 01_APLICATIVO_CLIENTE
flutter pub get
flutter run -d chrome
```
