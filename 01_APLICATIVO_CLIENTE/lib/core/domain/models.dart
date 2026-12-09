enum RadioStreamStatus {
  disconnected,
  connecting,
  loading,
  playing,
  paused,
  reconnecting,
  error,
}

enum AudioSourceType {
  liveRadio,
  podcastEpisode,
}

enum IllustrationSlotType {
  studioMicrophone,
  podcastConversaBoa,
  podcastBastidores,
  podcastDebate,
  podcastMusic,
  newsCityscape,
  newsInfrastructure,
  newsSports,
  newsPolitics,
  newsBusiness,
}

class PodcastEpisode {
  const PodcastEpisode({
    required this.id,
    required this.programName,
    required this.title,
    required this.description,
    required this.host,
    required this.category,
    required this.publishedDate,
    required this.durationMinutes,
    required this.illustration,
    this.imageUrl,
    this.isFeatured = false,
    this.downloadAllowed = true,
    this.fileSizeMb = 24.6,
  });

  final String id;
  final String programName;
  final String title;
  final String description;
  final String host;
  final String category;
  final String publishedDate;
  final int durationMinutes;
  final IllustrationSlotType illustration;
  /// Reserved slot for future real cover image URL/asset.
  final String? imageUrl;
  final bool isFeatured;
  final bool downloadAllowed;
  final double fileSizeMb;

  String get formattedDuration => '$durationMinutes min';
  Duration get totalDuration => Duration(minutes: durationMinutes);
}

class NewsArticle {
  const NewsArticle({
    required this.id,
    required this.title,
    required this.summary,
    required this.content,
    required this.category,
    required this.publishedDate,
    required this.viewsLabel,
    required this.sourceName,
    required this.originalUrl,
    required this.illustration,
    this.imageUrl,
    this.isFeatured = false,
  });

  final String id;
  final String title;
  final String summary;
  final List<String> content;
  final String category;
  final String publishedDate;
  final String viewsLabel;
  final String sourceName;
  final String originalUrl;
  final IllustrationSlotType illustration;
  /// Reserved slot for future WordPress featured image URL.
  final String? imageUrl;
  final bool isFeatured;
}

enum ProgramStatus {
  live,
  scheduled,
  recorded,
}

class ScheduleProgram {
  const ScheduleProgram({
    required this.id,
    required this.dayOfWeek,
    required this.timeRange,
    required this.title,
    required this.description,
    required this.host,
    required this.status,
  });

  final String id;
  final String dayOfWeek;
  final String timeRange;
  final String title;
  final String description;
  final String host;
  final ProgramStatus status;
}

class AppNotificationItem {
  const AppNotificationItem({
    required this.id,
    required this.title,
    required this.message,
    required this.timeAgo,
    required this.routeTarget,
    this.isRead = false,
  });

  final String id;
  final String title;
  final String message;
  final String timeAgo;
  final String routeTarget;
  final bool isRead;
}
