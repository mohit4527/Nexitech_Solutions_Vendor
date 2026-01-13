/// Video API service for fetching tutorial videos from admin panel
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:video_player/video_player.dart';
import '../../core/api_client.dart';

/// Video model representing tutorial videos from admin panel
class Video {
  final String id;
  final String title;
  final String description;
  final String thumbnailUrl;
  final String videoUrl;
  final String duration;
  final DateTime createdAt;

  const Video({
    required this.id,
    required this.title,
    required this.description,
    required this.thumbnailUrl,
    required this.videoUrl,
    required this.duration,
    required this.createdAt,
  });

  factory Video.fromJson(Map<String, dynamic> json) {
    const String baseUrl = 'https://backend.fixsservices.com';

    // Get video URL and make it complete if it's relative
    final String rawVideoUrl =
        (json['videoUrl'] ?? json['url'] ?? '').toString();
    String completeVideoUrl = rawVideoUrl;
    if (rawVideoUrl.startsWith('/')) {
      completeVideoUrl = baseUrl + rawVideoUrl;
    }

    // Get thumbnail URL and make it complete if it's relative
    final String rawThumbnailUrl =
        (json['thumbnail'] ?? json['thumbnailUrl'] ?? '').toString();
    String completeThumbnailUrl = rawThumbnailUrl;
    if (rawThumbnailUrl.isEmpty) {
      // Use a default video thumbnail placeholder that works offline
      completeThumbnailUrl = '';
    } else if (rawThumbnailUrl.startsWith('/')) {
      completeThumbnailUrl = baseUrl + rawThumbnailUrl;
    }

    return Video(
      id: (json['_id'] ?? json['id'] ?? '').toString(),
      title: json['title']?.toString() ?? 'Tutorial Video',
      description: json['description']?.toString() ?? 'Learn how to use FIXS',
      thumbnailUrl: completeThumbnailUrl,
      videoUrl: completeVideoUrl,
      duration: json['duration']?.toString() ?? '0:00',
      createdAt: DateTime.tryParse(
            json['createdAt']?.toString() ?? json['date']?.toString() ?? '',
          ) ??
          DateTime.now(),
    );
  }
}

/// Video service for API calls
class VideoService {
  final ApiClient _apiClient;

  VideoService(this._apiClient);

  /// Fetch videos from admin panel
  Future<List<Video>> fetchVideos() async {
    try {
      print('🎥 [VIDEO_API] Fetching videos from admin panel...');

      final response = await _apiClient.get<Map<String, dynamic>>('/videos');
      print('🎥 [VIDEO_API] Response: ${response.data}');

      if (response.statusCode == 200 && response.data != null) {
        final dynamic data = response.data!;

        List<Video> videos = [];

        if (data is Map<String, dynamic> && data.containsKey('videos')) {
          // API returns {videos: []}
          final videosData = data['videos'];
          if (videosData is List) {
            for (final videoJson in videosData) {
              if (videoJson is Map<String, dynamic>) {
                videos.add(Video.fromJson(videoJson));
              }
            }
          }
        } else if (data is List) {
          // API returns [] directly
          for (final videoJson in data) {
            if (videoJson is Map<String, dynamic>) {
              videos.add(Video.fromJson(videoJson));
            }
          }
        } else {
          // Handle single video object or unknown format
          print('🎥 [VIDEO_API] Unknown data format: ${data.runtimeType}');
        }

        print('🎥 [VIDEO_API] Successfully fetched ${videos.length} videos');
        return videos;
      } else {
        print('❌ [VIDEO_API] Invalid response: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('❌ [VIDEO_API] Error fetching videos: $e');
      return [];
    }
  }

  /// Fetch vendor-specific videos from new endpoint
  Future<List<Video>> fetchVendorVideos() async {
    try {
      print('🎥 [VENDOR_VIDEO_API] Fetching vendor videos...');

      final response = await _apiClient.get('/videos/videos/vendor');
      print('🎥 [VENDOR_VIDEO_API] Response status: ${response.statusCode}');
      print(
          '🎥 [VENDOR_VIDEO_API] Response data type: ${response.data.runtimeType}');

      List<Video> videos = [];

      if (response.statusCode == 200 && response.data != null) {
        final dynamic data = response.data;

        if (data is List) {
          print(
              '🎥 [VENDOR_VIDEO_API] Received list with ${(data as List).length} items');
          // API returns array directly
          for (final videoJson in data) {
            if (videoJson is Map<String, dynamic>) {
              try {
                final video = Video.fromJson(videoJson);
                videos.add(video);
                print('   ✅ Parsed video: ${video.title}');
              } catch (e) {
                print('   ❌ Error parsing video: $e');
              }
            }
          }
        } else if (data is Map<String, dynamic>) {
          print(
              '🎥 [VENDOR_VIDEO_API] Received map, checking for videos array');
          final videosData = data['videos'] ?? data['data'] ?? [];
          if (videosData is List) {
            for (final videoJson in videosData) {
              if (videoJson is Map<String, dynamic>) {
                try {
                  final video = Video.fromJson(videoJson);
                  videos.add(video);
                  print('   ✅ Parsed video: ${video.title}');
                } catch (e) {
                  print('   ❌ Error parsing video: $e');
                }
              }
            }
          }
        }

        print(
            '🎥 [VENDOR_VIDEO_API] Successfully fetched ${videos.length} vendor videos');
        return videos;
      } else {
        print('❌ [VENDOR_VIDEO_API] Invalid response: ${response.statusCode}');
        return [];
      }
    } catch (e) {
      print('❌ [VENDOR_VIDEO_API] Error fetching vendor videos: $e');
      return [];
    }
  }

  /// Show inline video player dialog
  static void showInlineVideoPlayer(
      BuildContext context, String videoUrl, String title) {
    print('🎥 [VIDEO_SERVICE] Opening inline player for: $title');
    print('🎥 [VIDEO_SERVICE] Video URL: $videoUrl');

    showDialog<void>(
      context: context,
      barrierDismissible: true,
      barrierColor: Colors.black.withOpacity(0.7),
      builder: (context) => InlineVideoPlayer(videoUrl: videoUrl, title: title),
    );
  }
}

/// Inline Video Player Widget
class InlineVideoPlayer extends StatefulWidget {
  final String videoUrl;
  final String title;

  const InlineVideoPlayer({
    Key? key,
    required this.videoUrl,
    required this.title,
  }) : super(key: key);

  @override
  State<InlineVideoPlayer> createState() => _InlineVideoPlayerState();
}

class _InlineVideoPlayerState extends State<InlineVideoPlayer> {
  late VideoPlayerController _controller;
  bool _isLoading = true;
  bool _hasError = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _initializeVideo();
  }

  Future<void> _initializeVideo() async {
    try {
      print('🎥 [VIDEO_PLAYER] Initializing: ${widget.videoUrl}');

      _controller = VideoPlayerController.networkUrl(
        Uri.parse(widget.videoUrl),
      );

      // Set listener for errors
      _controller.addListener(() {
        if (_controller.value.hasError) {
          print('🎥 [VIDEO_PLAYER] Controller error detected');
          if (mounted) {
            setState(() {
              _isLoading = false;
              _hasError = true;
              _errorMessage = 'Video format not supported on this device';
            });
          }
        }
      });

      await _controller.initialize();

      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        _controller.play();
        print('🎥 [VIDEO_PLAYER] Started playing');
      }
    } catch (e) {
      print('❌ [VIDEO_PLAYER] Error: $e');

      String errorMsg = 'Video format not supported on this device';

      // Enhanced error detection from ExoPlayer errors
      final errorStr = e.toString();

      // Check for resolution/capability issues
      if (errorStr.contains('NO_EXCEEDS_CAPABILITIES') ||
          errorStr.contains('3840x2160') ||
          errorStr.contains('4K') ||
          errorStr.contains('3840')) {
        errorMsg =
            'This video is in 4K resolution. Device supports up to Full HD (1080p).\n\nPlease contact support or request HD version.';
      }
      // Check for codec issues
      else if (errorStr.contains('MediaCodec') ||
          errorStr.contains('Decoder init failed') ||
          errorStr.contains('avc1.64')) {
        errorMsg = 'Video codec not supported on this device';
      }
      // Check for format/codec profile issues
      else if (errorStr.contains('profileLevel') ||
          errorStr.contains('codec.profileLevel')) {
        errorMsg = 'This video uses an unsupported codec profile';
      }

      if (mounted) {
        setState(() {
          _isLoading = false;
          _hasError = true;
          _errorMessage = errorMsg;
        });
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;
    final screenWidth = MediaQuery.of(context).size.width;

    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(16),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: screenHeight * 0.85,
          maxWidth: screenWidth * 0.95,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: const BoxDecoration(
                color: Color(0xFFE53935),
                borderRadius: BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                ),
              ),
              child: Row(
                children: [
                  const Icon(Icons.play_circle, color: Colors.white, size: 24),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                      overflow: TextOverflow.ellipsis,
                      maxLines: 1,
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close, color: Colors.white),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(
                      minWidth: 40,
                      minHeight: 40,
                    ),
                  ),
                ],
              ),
            ),

            // Video Player with Flexible height
            Flexible(
              child: Container(
                width: double.infinity,
                color: Colors.black,
                child: _buildVideoContent(),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildVideoContent() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(
          color: Color(0xFFE53935),
        ),
      );
    }

    if (_hasError) {
      return Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.error_outline,
                  color: Colors.red,
                  size: 48,
                ),
                const SizedBox(height: 12),
                const Text(
                  'Unable to play video',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _errorMessage ?? 'Video format not supported on this device',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 11,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 16),
                ElevatedButton.icon(
                  onPressed: () => Navigator.pop(context),
                  icon: const Icon(Icons.close, size: 18),
                  label: const Text('Close'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE53935),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 10,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: () {
        setState(() {
          if (_controller.value.isPlaying) {
            _controller.pause();
          } else {
            _controller.play();
          }
        });
      },
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Video player
          Container(
            color: Colors.black,
            child: AspectRatio(
              aspectRatio: _controller.value.aspectRatio,
              child: VideoPlayer(_controller),
            ),
          ),

          // Play/Pause button overlay
          if (!_controller.value.isPlaying)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.red,
                borderRadius: BorderRadius.circular(50),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.4),
                    blurRadius: 8,
                  ),
                ],
              ),
              child: const Icon(
                Icons.play_arrow,
                color: Colors.white,
                size: 40,
              ),
            ),

          // Progress bar at bottom
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: VideoProgressIndicator(
              _controller,
              allowScrubbing: true,
              colors: const VideoProgressColors(
                playedColor: Color(0xFFE53935),
                bufferedColor: Colors.grey,
                backgroundColor: Colors.black26,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Videos state for UI
class VideosState {
  final List<Video> videos;
  final bool isLoading;
  final String? errorMessage;

  const VideosState({
    this.videos = const [],
    this.isLoading = false,
    this.errorMessage,
  });

  VideosState copyWith({
    List<Video>? videos,
    bool? isLoading,
    String? errorMessage,
  }) {
    return VideosState(
      videos: videos ?? this.videos,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
    );
  }
}

/// Videos notifier
class VideosNotifier extends StateNotifier<VideosState> {
  final VideoService _videoService;

  VideosNotifier(this._videoService) : super(const VideosState());

  /// Fetch videos from admin panel
  Future<void> fetchVideos() async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final videos = await _videoService.fetchVideos();
      state = state.copyWith(
        videos: videos,
        isLoading: false,
      );
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load videos: $e',
      );
    }
  }

  /// Fetch vendor-specific videos
  Future<void> fetchVendorVideos() async {
    print('🎥 [VIDEOS_NOTIFIER] Fetching vendor videos...');
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final videos = await _videoService.fetchVendorVideos();
      print('🎥 [VIDEOS_NOTIFIER] Loaded ${videos.length} vendor videos');
      state = state.copyWith(
        videos: videos,
        isLoading: false,
      );
    } catch (e) {
      print('🎥 [VIDEOS_NOTIFIER] Error: $e');
      state = state.copyWith(
        isLoading: false,
        errorMessage: 'Failed to load vendor videos: $e',
      );
    }
  }

  /// Clear error message
  void clearError() {
    state = state.copyWith(errorMessage: null);
  }
}

/// Video service provider
final videoServiceProvider = Provider<VideoService>((ref) {
  final apiClient = ref.watch(apiClientProvider);
  return VideoService(apiClient);
});

/// Videos provider
final videosProvider =
    StateNotifierProvider<VideosNotifier, VideosState>((ref) {
  final videoService = ref.watch(videoServiceProvider);
  return VideosNotifier(videoService);
});
