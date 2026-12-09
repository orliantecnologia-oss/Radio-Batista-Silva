# Roadmap de Evolução — Backend, Banco de Dados & Painel Administrativo
**Projeto:** Rádio Batista Silva — SEM CENSURA  
**Status Atual:** Protótipo Mobile (Android APK) & Web aprovado para apresentação ao lead.

Quando o cliente aprovar o protótipo, esta pasta (`03_PAINEL_ADMIN_BACKEND/`) receberá a infraestrutura completa sem precisar reescrever o aplicativo Flutter:

## 1. Backend & Banco de Dados (`supabase/`)
- **Plataforma recomendada:** Supabase + PostgreSQL com Row Level Security (RLS) e Edge Functions.
- **Tabelas previstas (PRD Seção 15):**
  - `administrators` & `roles_permissions` (Superadministrador, Editor, Operador de rádio, Editor de podcasts, Comercial)
  - `radio_config` (nome, slogan, logo_url, stream_url pública do AzuraCast, status)
  - `rss_feeds`, `programs` & `episodes` (sincronização automática periódica com controle de duplicidade por `guid`)
  - `synced_news` (cache editorial da API REST do WordPress `blogbatistasilva.com/wp-json/wp/v2/`)
  - `banners`, `advertisers_campaigns`, `notifications` (FCM) e `usage_events` (LGPD)

## 2. Painel Administrativo Web
- **Stack recomendada:** Next.js (App Router) + React + TypeScript + Tailwind CSS + `shadcn/ui` + TanStack Table + Recharts + React Hook Form + Zod + `@supabase/ssr`.
- **Módulos:** Dashboard ao vivo, Status AzuraCast, Gestão de Feeds RSS, Destaques de Notícias, Banners & Patrocínios, Notificações Push e Logs de Auditoria.
