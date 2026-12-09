# Arquitetura & Guia de Evolução — Rádio Batista Silva

## 1. Estrutura do Aplicativo (`01_APLICATIVO_CLIENTE/lib/`)
- `core/design_system/tokens/`: Paleta oficial (`#078CEB`, `#0075D9`, `#071A3A`, `#003D83`, `#FFFFFF`, `#F5F7FA`, `#64748B`, `#EF3340`), escala tipográfica Inter/Manrope com `tabularFigures()`, espaçamentos múltiplos de 4px e tokens de motion.
- `core/design_system/components/`:
  - `RadioBrandLogo`: Logomarca vetorial oficial (versão vertical e compacta, claro e escuro).
  - `EditorialIllustration`: **Slots reservados para imagens reais**. Hoje renderiza ilustrações vetoriais via `CustomPainter`; ao fornecer `imageUrl` (ou trocar por `Image.asset`), substitui automaticamente sem alterar o layout.
- `core/providers/audio_player_provider.dart`: Controlador global único de áudio (Rádio ao vivo + Podcasts). Preparado para receber `just_audio` + `audio_service` + `audio_session` assim que a URL pública do AzuraCast for provisionada.
- `core/router/app_router.dart`: Navegação declarativa com `go_router` (`StatefulShellRoute.indexedStack` preservando estado entre as 4 abas e mantendo o Mini Player persistente).

## 2. Substituição Futura das Imagens Ilustrativas
1. Coloque as imagens definitivas em `01_APLICATIVO_CLIENTE/assets/images/` (e registre no `pubspec.yaml`) ou forneça URLs via API.
2. Nos modelos `PodcastEpisode` e `NewsArticle` (`lib/core/domain/models.dart`), preencha o campo `imageUrl` — o widget `EditorialIllustration` fará a transição automaticamente.

## 3. Integração Futura com APIs Reais
- **Streaming 24h:** AzuraCast (`/api/nowplaying/...` + stream HTTPS público).
- **Notícias:** WordPress REST API (`https://www.blogbatistasilva.com/wp-json/wp/v2/`).
- **Podcasts:** Importação RSS via backend com cache e controle de duplicidade.
