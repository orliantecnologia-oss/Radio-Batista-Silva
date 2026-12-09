import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/models.dart';

class AudioPlayerState {
  const AudioPlayerState({
    required this.sourceType,
    required this.status,
    required this.isMiniPlayerVisible,
    required this.currentTitle,
    required this.currentSubtitle,
    required this.isRadioFavorited,
    required this.playbackSpeed,
    required this.position,
    required this.duration,
    this.activeEpisode,
    this.downloadedEpisodeIds = const <String>{},
    this.downloadingEpisodeIds = const <String>{},
  });

  factory AudioPlayerState.initial() => const AudioPlayerState(
        sourceType: AudioSourceType.liveRadio,
        status: RadioStreamStatus.paused,
        isMiniPlayerVisible: true,
        currentTitle: 'Rádio Batista Silva',
        currentSubtitle: 'Transmissão 24 horas',
        isRadioFavorited: false,
        playbackSpeed: 1.0,
        position: Duration.zero,
        duration: Duration(minutes: 28),
      );

  final AudioSourceType sourceType;
  final RadioStreamStatus status;
  final bool isMiniPlayerVisible;
  final String currentTitle;
  final String currentSubtitle;
  final bool isRadioFavorited;
  final double playbackSpeed;
  final Duration position;
  final Duration duration;
  final PodcastEpisode? activeEpisode;
  final Set<String> downloadedEpisodeIds;
  final Set<String> downloadingEpisodeIds;

  bool get isPlaying => status == RadioStreamStatus.playing;
  bool get isLoading =>
      status == RadioStreamStatus.connecting ||
      status == RadioStreamStatus.loading ||
      status == RadioStreamStatus.reconnecting;

  String get statusLabel {
    switch (status) {
      case RadioStreamStatus.disconnected:
        return 'Desconectado';
      case RadioStreamStatus.connecting:
        return 'Conectando...';
      case RadioStreamStatus.loading:
        return 'Carregando áudio...';
      case RadioStreamStatus.playing:
        return sourceType == AudioSourceType.liveRadio
            ? 'Programação ao vivo'
            : 'Reproduzindo episódio';
      case RadioStreamStatus.paused:
        return sourceType == AudioSourceType.liveRadio
            ? 'Transmissão 24 horas'
            : 'Pausado';
      case RadioStreamStatus.reconnecting:
        return 'Reconectando...';
      case RadioStreamStatus.error:
        return 'Erro de transmissão';
    }
  }

  AudioPlayerState copyWith({
    AudioSourceType? sourceType,
    RadioStreamStatus? status,
    bool? isMiniPlayerVisible,
    String? currentTitle,
    String? currentSubtitle,
    bool? isRadioFavorited,
    double? playbackSpeed,
    Duration? position,
    Duration? duration,
    PodcastEpisode? activeEpisode,
    bool clearActiveEpisode = false,
    Set<String>? downloadedEpisodeIds,
    Set<String>? downloadingEpisodeIds,
  }) {
    return AudioPlayerState(
      sourceType: sourceType ?? this.sourceType,
      status: status ?? this.status,
      isMiniPlayerVisible: isMiniPlayerVisible ?? this.isMiniPlayerVisible,
      currentTitle: currentTitle ?? this.currentTitle,
      currentSubtitle: currentSubtitle ?? this.currentSubtitle,
      isRadioFavorited: isRadioFavorited ?? this.isRadioFavorited,
      playbackSpeed: playbackSpeed ?? this.playbackSpeed,
      position: position ?? this.position,
      duration: duration ?? this.duration,
      activeEpisode:
          clearActiveEpisode ? null : (activeEpisode ?? this.activeEpisode),
      downloadedEpisodeIds: downloadedEpisodeIds ?? this.downloadedEpisodeIds,
      downloadingEpisodeIds:
          downloadingEpisodeIds ?? this.downloadingEpisodeIds,
    );
  }
}

/// Global audio state controller.
/// Designed with a clean interface so `just_audio` + `audio_service` + AzuraCast
/// can be plugged in directly when the live stream URL is provisioned.
class AudioPlayerNotifier extends Notifier<AudioPlayerState> {
  static const _prefsDownloadsKey = 'rbs_downloaded_episodes';
  static const _prefsFavoriteKey = 'rbs_radio_favorite';
  static const _demoStreamAsset = 'audio/radio_stream_demo.mp3';

  final AudioPlayer _player = AudioPlayer();
  Timer? _progressTimer;
  Timer? _connectTimer;
  bool _hasStartedAudio = false;

  @override
  AudioPlayerState build() {
    ref.onDispose(() {
      _progressTimer?.cancel();
      _connectTimer?.cancel();
      unawaited(_player.dispose());
    });
    unawaited(_loadPersistedState());
    return AudioPlayerState.initial();
  }

  Future<void> _loadPersistedState() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final downloads = prefs.getStringList(_prefsDownloadsKey) ?? <String>[];
      final favorite = prefs.getBool(_prefsFavoriteKey) ?? false;
      state = state.copyWith(
        downloadedEpisodeIds: downloads.toSet(),
        isRadioFavorited: favorite,
      );
    } catch (_) {
      // Ignore storage errors in prototype mode.
    }
  }

  void playLiveRadio() {
    _connectTimer?.cancel();
    _progressTimer?.cancel();

    state = state.copyWith(
      sourceType: AudioSourceType.liveRadio,
      status: RadioStreamStatus.connecting,
      isMiniPlayerVisible: true,
      currentTitle: 'Rádio Batista Silva',
      currentSubtitle: 'Transmissão 24 horas',
      clearActiveEpisode: true,
      position: Duration.zero,
    );

    unawaited(_startAssetPlayback(loop: true));
  }

  Future<void> _startAssetPlayback({required bool loop}) async {
    try {
      await _player.setReleaseMode(loop ? ReleaseMode.loop : ReleaseMode.stop);
      await _player.setPlaybackRate(
        loop ? 1.0 : state.playbackSpeed,
      );
      await _player.play(AssetSource(_demoStreamAsset));
      _hasStartedAudio = true;
      state = state.copyWith(status: RadioStreamStatus.playing);
      _startTicker();
    } catch (_) {
      // Fallback to visual simulation if audio context is blocked in headless tests.
      state = state.copyWith(status: RadioStreamStatus.playing);
      _startTicker();
    }
  }

  void playPodcastEpisode(PodcastEpisode episode) {
    _connectTimer?.cancel();
    _progressTimer?.cancel();

    final resumeSame = state.activeEpisode?.id == episode.id;
    state = state.copyWith(
      sourceType: AudioSourceType.podcastEpisode,
      status: RadioStreamStatus.loading,
      isMiniPlayerVisible: true,
      currentTitle: episode.title,
      currentSubtitle: '${episode.programName} • ${episode.formattedDuration}',
      activeEpisode: episode,
      duration: episode.totalDuration,
      position: resumeSame ? state.position : Duration.zero,
    );

    unawaited(_startAssetPlayback(loop: false));
  }

  void togglePlayPause() {
    if (state.isLoading) return;
    if (state.isPlaying) {
      _progressTimer?.cancel();
      unawaited(_player.pause());
      state = state.copyWith(status: RadioStreamStatus.paused);
    } else {
      if (state.sourceType == AudioSourceType.liveRadio && !_hasStartedAudio) {
        playLiveRadio();
      } else {
        unawaited(_player.resume());
        state = state.copyWith(status: RadioStreamStatus.playing);
        _startTicker();
      }
    }
  }

  void seekBy(Duration delta) {
    if (state.sourceType == AudioSourceType.liveRadio) {
      // Subtle feedback jump for live DVR buffer simulation.
      final next = state.position + delta;
      state = state.copyWith(
        position: next.isNegative ? Duration.zero : next,
      );
      return;
    }
    var next = state.position + delta;
    if (next.isNegative) next = Duration.zero;
    if (next > state.duration) next = state.duration;
    state = state.copyWith(position: next);
  }

  void seekTo(Duration target) {
    var clamped = target;
    if (clamped.isNegative) clamped = Duration.zero;
    if (clamped > state.duration) clamped = state.duration;
    state = state.copyWith(position: clamped);
  }

  void cyclePlaybackSpeed() {
    const speeds = [1.0, 1.25, 1.5, 2.0];
    final currentIdx = speeds.indexOf(state.playbackSpeed);
    final nextSpeed = speeds[(currentIdx + 1) % speeds.length];
    state = state.copyWith(playbackSpeed: nextSpeed);
  }

  Future<void> toggleFavoriteRadio() async {
    final nextValue = !state.isRadioFavorited;
    state = state.copyWith(isRadioFavorited: nextValue);
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool(_prefsFavoriteKey, nextValue);
    } catch (_) {}
  }

  Future<void> toggleDownloadEpisode(String episodeId) async {
    if (state.downloadingEpisodeIds.contains(episodeId)) return;

    if (state.downloadedEpisodeIds.contains(episodeId)) {
      final updated = Set<String>.from(state.downloadedEpisodeIds)
        ..remove(episodeId);
      state = state.copyWith(downloadedEpisodeIds: updated);
      await _persistDownloads(updated);
      return;
    }

    final downloading = Set<String>.from(state.downloadingEpisodeIds)
      ..add(episodeId);
    state = state.copyWith(downloadingEpisodeIds: downloading);

    await Future<void>.delayed(const Duration(milliseconds: 900));

    final stillDownloading = Set<String>.from(state.downloadingEpisodeIds)
      ..remove(episodeId);
    final downloaded = Set<String>.from(state.downloadedEpisodeIds)
      ..add(episodeId);
    state = state.copyWith(
      downloadingEpisodeIds: stillDownloading,
      downloadedEpisodeIds: downloaded,
    );
    await _persistDownloads(downloaded);
  }

  Future<void> removeAllDownloads() async {
    state = state.copyWith(downloadedEpisodeIds: <String>{});
    await _persistDownloads(<String>{});
  }

  Future<void> _persistDownloads(Set<String> ids) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList(_prefsDownloadsKey, ids.toList());
    } catch (_) {}
  }

  void _startTicker() {
    _progressTimer?.cancel();
    _progressTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (!state.isPlaying) return;
      final stepSeconds =
          state.sourceType == AudioSourceType.podcastEpisode
              ? state.playbackSpeed.round().clamp(1, 2)
              : 1;
      final nextPos = state.position + Duration(seconds: stepSeconds);
      if (state.sourceType == AudioSourceType.podcastEpisode &&
          nextPos >= state.duration) {
        _progressTimer?.cancel();
        state = state.copyWith(
          position: Duration.zero,
          status: RadioStreamStatus.paused,
        );
      } else {
        state = state.copyWith(position: nextPos);
      }
    });
  }
}

final audioPlayerProvider =
    NotifierProvider<AudioPlayerNotifier, AudioPlayerState>(
  AudioPlayerNotifier.new,
);
