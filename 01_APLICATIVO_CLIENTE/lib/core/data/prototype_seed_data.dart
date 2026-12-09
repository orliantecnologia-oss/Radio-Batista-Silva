import '../domain/models.dart';

/// Realistic PT-BR prototype data aligned with the PRD & reference screens.
/// Future API adapters (AzuraCast, WordPress REST, RSS) will replace these lists.
abstract final class PrototypeSeedData {
  static const List<String> podcastCategories = [
    'Todos',
    'Notícias',
    'Debates',
    'Música',
    'Especiais',
  ];

  static const List<String> newsCategories = [
    'Política',
    'Cotidiano',
    'Negócios',
    'Esporte',
  ];

  static const List<PodcastEpisode> episodes = [
    PodcastEpisode(
      id: 'ep-conversa-boa-01',
      programName: 'Conversa Boa',
      title: 'Conversa Boa',
      description:
          'Entrevistas diretas, análise dos fatos do dia e diálogo aberto com lideranças e moradores da região — sem censura.',
      host: 'Batista Silva & Convidados',
      category: 'Debates',
      publishedDate: '05/12/2026',
      durationMinutes: 28,
      illustration: IllustrationSlotType.podcastConversaBoa,
      isFeatured: true,
      fileSizeMb: 26.4,
    ),
    PodcastEpisode(
      id: 'ep-bastidores-01',
      programName: 'Bastidores da Notícia',
      title: 'Bastidores da Notícia',
      description:
          'O que acontece por trás das manchetes políticas e policiais da semana, com apuração independente do Blog Batista Silva.',
      host: 'Redação Batista Silva',
      category: 'Notícias',
      publishedDate: '04/12/2026',
      durationMinutes: 32,
      illustration: IllustrationSlotType.podcastBastidores,
      fileSizeMb: 29.8,
    ),
    PodcastEpisode(
      id: 'ep-debates-cidade-02',
      programName: 'Voz da Cidade',
      title: 'Desafios da Mobilidade e Saúde Regional',
      description:
          'Debate especial sobre infraestrutura urbana, atendimento público e prioridades para o próximo semestre.',
      host: 'Batista Silva',
      category: 'Debates',
      publishedDate: '02/12/2026',
      durationMinutes: 41,
      illustration: IllustrationSlotType.podcastDebate,
      fileSizeMb: 38.2,
    ),
    PodcastEpisode(
      id: 'ep-musica-conexoes-03',
      programName: 'Conexão Musical',
      title: 'Clássicos e Acústicos da Tarde',
      description:
          'Seleção especial da programação musical da Rádio Batista Silva com histórias de grandes compositores.',
      host: 'Equipe Musical RBS',
      category: 'Música',
      publishedDate: '01/12/2026',
      durationMinutes: 45,
      illustration: IllustrationSlotType.podcastMusic,
      fileSizeMb: 41.5,
    ),
    PodcastEpisode(
      id: 'ep-especial-retrospectiva-04',
      programName: 'Especial Sem Censura',
      title: 'Retrospectiva das Grandes Reportagens',
      description:
          'Os momentos mais marcantes da cobertura jornalística independente ao longo do ano.',
      host: 'Batista Silva',
      category: 'Especiais',
      publishedDate: '29/11/2026',
      durationMinutes: 36,
      illustration: IllustrationSlotType.studioMicrophone,
      fileSizeMb: 33.1,
    ),
  ];

  static const List<NewsArticle> articles = [
    NewsArticle(
      id: 'news-featured-01',
      title: 'As principais notícias, sem censura',
      summary:
          'Acompanhe a cobertura completa dos fatos que impactam nossa região, com apuração direta e independência editorial.',
      content: [
        'O portal Blog Batista Silva, agora integrado em tempo real ao aplicativo oficial da Rádio Batista Silva — SEM CENSURA, amplia sua cobertura diária com boletins jornalísticos, análises políticas e serviços de utilidade pública.',
        'A redação acompanha de perto as principais pautas do município e do estado, ouvindo moradores, especialistas e autoridades para entregar informação verificada com agilidade.',
        'Além das matérias publicadas no portal, os ouvintes podem acompanhar os desdobramentos ao vivo na programação 24 horas da rádio e nos episódios semanais de podcast.',
      ],
      category: 'Política',
      publishedDate: '05/12/2026',
      viewsLabel: '12.5k',
      sourceName: 'Blog Batista Silva',
      originalUrl: 'https://www.blogbatistasilva.com',
      illustration: IllustrationSlotType.newsCityscape,
      isFeatured: true,
    ),
    NewsArticle(
      id: 'news-obras-02',
      title: 'Obras avançam e melhoram a cidade',
      summary:
          'Frentes de pavimentação, drenagem e revitalização de vias principais entram em nova etapa nesta semana.',
      content: [
        'As equipes de infraestrutura intensificaram o cronograma de melhorias viárias em pontos estratégicos do centro e dos bairros mais populosos.',
        'Moradores relatam maior fluidez no trânsito e melhoria no acesso ao transporte coletivo após a conclusão dos primeiros trechos.',
        'A Rádio Batista Silva segue fiscalizando e trazendo atualizações diárias sobre prazos e impactos no trânsito local.',
      ],
      category: 'Política',
      publishedDate: '04/12/2026',
      viewsLabel: '8.7k',
      sourceName: 'Blog Batista Silva',
      originalUrl: 'https://www.blogbatistasilva.com',
      illustration: IllustrationSlotType.newsInfrastructure,
    ),
    NewsArticle(
      id: 'news-esporte-03',
      title: 'Esporte movimenta a Paraíba neste fim de semana',
      summary:
          'Torneios regionais, corrida de rua e campeonatos de base reúnem atletas e famílias paraibanas em programação aberta.',
      content: [
        'O calendário esportivo da Paraíba ganha força neste fim de semana com disputas em diversas modalidades e participação recorde de equipes locais.',
        'A organização confirmou estrutura de apoio ao público, hidratação e transmissão dos resultados nos boletins da Rádio Batista Silva.',
      ],
      category: 'Esporte',
      publishedDate: '03/12/2026',
      viewsLabel: '6.1k',
      sourceName: 'Blog Batista Silva',
      originalUrl: 'https://www.blogbatistasilva.com',
      illustration: IllustrationSlotType.newsSports,
    ),
    NewsArticle(
      id: 'news-cotidiano-04',
      title: 'Atendimento itinerante leva serviços aos bairros',
      summary:
          'Ação reúne emissão de documentos, orientação ao consumidor e atendimentos básicos de saúde durante toda a semana.',
      content: [
        'A unidade móvel de atendimento percorre cinco regiões da cidade para facilitar o acesso da população a serviços essenciais sem necessidade de longos deslocamentos.',
        'Os atendimentos acontecem das 8h às 16h, com distribuição de senhas no local.',
      ],
      category: 'Cotidiano',
      publishedDate: '02/12/2026',
      viewsLabel: '5.4k',
      sourceName: 'Blog Batista Silva',
      originalUrl: 'https://www.blogbatistasilva.com',
      illustration: IllustrationSlotType.newsCityscape,
    ),
    NewsArticle(
      id: 'news-negocios-05',
      title: 'Comércio local projeta alta nas vendas de fim de ano',
      summary:
          'Lojistas ampliam horário de funcionamento e apostam em campanhas regionais para fortalecer a economia.',
      content: [
        'Representantes do setor comercial apontam otimismo para o fechamento do trimestre, impulsionado pela geração de empregos temporários e novas parcerias locais.',
        'Campanhas de valorização do comércio da cidade também contam com apoio de divulgação na Rádio Batista Silva.',
      ],
      category: 'Negócios',
      publishedDate: '01/12/2026',
      viewsLabel: '4.9k',
      sourceName: 'Blog Batista Silva',
      originalUrl: 'https://www.blogbatistasilva.com',
      illustration: IllustrationSlotType.newsBusiness,
    ),
  ];

  static const List<ScheduleProgram> schedule = [
    ScheduleProgram(
      id: 'sch-1',
      dayOfWeek: 'Seg',
      timeRange: '06:00 - 08:00',
      title: 'Despertar Batista Silva',
      description: 'Primeiras notícias do dia, trânsito, previsão do tempo e música.',
      host: 'Automação 24h & Boletins',
      status: ProgramStatus.recorded,
    ),
    ScheduleProgram(
      id: 'sch-2',
      dayOfWeek: 'Seg',
      timeRange: '08:00 - 11:00',
      title: 'Rádio Batista Silva — Sem Censura',
      description: 'Jornalismo ao vivo, entrevistas, participação popular e análise dos fatos.',
      host: 'Batista Silva',
      status: ProgramStatus.live,
    ),
    ScheduleProgram(
      id: 'sch-3',
      dayOfWeek: 'Seg',
      timeRange: '11:00 - 14:00',
      title: 'Conexão Musical',
      description: 'Programação musical contínua com vinhetas e informativos rápidos.',
      host: 'Programação 24h',
      status: ProgramStatus.scheduled,
    ),
    ScheduleProgram(
      id: 'sch-4',
      dayOfWeek: 'Seg',
      timeRange: '14:00 - 17:00',
      title: 'Conversa Boa',
      description: 'Bate-papo descontraído com convidados especiais e pautas da comunidade.',
      host: 'Batista Silva & Convidados',
      status: ProgramStatus.recorded,
    ),
    ScheduleProgram(
      id: 'sch-5',
      dayOfWeek: 'Seg',
      timeRange: '17:00 - 20:00',
      title: 'Bastidores da Notícia',
      description: 'Resumo completo do dia com os destaques do Blog Batista Silva.',
      host: 'Redação Batista Silva',
      status: ProgramStatus.live,
    ),
    ScheduleProgram(
      id: 'sch-6',
      dayOfWeek: 'Seg',
      timeRange: '20:00 - 06:00',
      title: 'Madrugada Sem Censura',
      description: 'Seleção musical automatizada 24 horas no servidor AzuraCast.',
      host: 'Automação 24h',
      status: ProgramStatus.scheduled,
    ),
  ];

  static const List<AppNotificationItem> notifications = [
    AppNotificationItem(
      id: 'not-1',
      title: 'Ao vivo agora: Rádio Batista Silva',
      message: 'Acompanhe a transmissão 24 horas sem censura direto pelo app.',
      timeAgo: 'Agora',
      routeTarget: '/radio',
    ),
    AppNotificationItem(
      id: 'not-2',
      title: 'Novo episódio de Conversa Boa',
      message: 'Episódio de 05/12/2026 já está disponível para ouvir e baixar.',
      timeAgo: 'Há 2h',
      routeTarget: '/podcasts',
    ),
    AppNotificationItem(
      id: 'not-3',
      title: 'Destaque no Blog Batista Silva',
      message: 'Obras avançam e melhoram a cidade — confira a matéria completa.',
      timeAgo: 'Ontem',
      routeTarget: '/news',
      isRead: true,
    ),
  ];
}
