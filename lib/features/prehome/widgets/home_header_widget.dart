// ignore_for_file: unused_element_parameter
part of '../screens/home_screen.dart';

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.onHeaderTap,
    required this.onProfileTap,
    required this.viewerPosterProfile,
    required this.searchController,
    required this.searchFocusNode,
    required this.onSearchChanged,
    required this.onSearchSubmitted,
    required this.compact,
  });

  final VoidCallback onHeaderTap;
  final VoidCallback onProfileTap;
  final PosterProfileData viewerPosterProfile;
  final TextEditingController searchController;
  final FocusNode searchFocusNode;
  final ValueChanged<String> onSearchChanged;
  final Future<void> Function() onSearchSubmitted;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final topInset = MediaQuery.of(context).padding.top;

    return ValueListenableBuilder<HomeHeaderConfig>(
      valueListenable: HomeHeaderConfigService.instance.configNotifier,
      builder: (context, config, _) {
        final bool hasCustomImage =
            config.enabled && config.imageUrl.trim().isNotEmpty;
        final bool isCustomVideo = config.enabled &&
            config.mediaType == 'video' &&
            config.videoUrl.trim().isNotEmpty;

        return ClipRRect(
          borderRadius: const BorderRadius.vertical(bottom: Radius.circular(16)),
          child: Stack(
            children: <Widget>[
              // Base background layer (gradient)
              Positioned.fill(
                child: Container(
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: <Color>[
                        Color(0xFFD81B60),
                        Color(0xFFFF6F3C),
                        Color(0xFFFFB703),
                      ],
                      stops: <double>[0.0, 0.58, 1.0],
                    ),
                  ),
                ),
              ),

              // Custom uploaded image layer (acts as primary banner or video poster frame)
              if (hasCustomImage)
                Positioned.fill(
                  child: CachedNetworkImage(
                    imageUrl: config.imageUrl.trim(),
                    fit: BoxFit.cover,
                    memCacheWidth: 1080,
                    memCacheHeight: 240,
                    placeholder: (_, _) => const SizedBox.shrink(),
                    errorWidget: (_, url, error) {
                      debugPrint('CachedNetworkImage failed for header: $url, error: $error');
                      return const SizedBox.shrink();
                    },
                  ),
                ),

              // Animated video loop layer if active
              if (isCustomVideo)
                Positioned.fill(
                  child: _HeaderVideoBackground(videoUrl: config.videoUrl.trim()),
                ),

              // Contrast scrim overlay if custom artwork is active
              if (hasCustomImage || isCustomVideo)
                Positioned.fill(
                  child: Container(
                    color: Colors.black.withValues(
                      alpha: config.overlayOpacity.clamp(0.0, 0.6),
                    ),
                  ),
                ),

              // Foreground content: Search bar and Profile Avatar
              Container(
                width: double.infinity,
                padding: EdgeInsets.fromLTRB(
                  10,
                  topInset + (compact ? 4 : 8),
                  10,
                  compact ? 5 : 9,
                ),
                child: Row(
                  children: <Widget>[
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: onHeaderTap,
              child: SizedBox(
                height: 36,
                child: TextField(
                  controller: searchController,
                  focusNode: searchFocusNode,
                  autofocus: false,
                  textInputAction: TextInputAction.search,
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.05,
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                  cursorColor: Colors.white,
                  onChanged: onSearchChanged,
                  onTapOutside: (_) => searchFocusNode.unfocus(),
                  onEditingComplete: () => unawaited(onSearchSubmitted()),
                  onSubmitted: (_) => unawaited(onSearchSubmitted()),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: strings.searchTemplates,
                    hintStyle: TextStyle(
                      color: Colors.white.withValues(alpha: 0.78),
                      fontWeight: FontWeight.w700,
                    ),
                    prefixIcon: IconButton(
                      onPressed: () => unawaited(onSearchSubmitted()),
                      icon: Icon(
                        Icons.search_rounded,
                        size: 18,
                        color: Colors.white.withValues(alpha: 0.88),
                      ),
                      padding: EdgeInsets.zero,
                    ),
                    prefixIconConstraints: const BoxConstraints(
                      minWidth: 30,
                      minHeight: 30,
                    ),
                    fillColor: Colors.white.withValues(alpha: 0.16),
                    filled: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 2,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          Semantics(
            button: true,
            label: strings.localized(
              telugu: 'ప్రొఫైల్',
              english: 'Profile',
              hindi: 'प्रोफ़ाइल',
              tamil: 'சுயவிவரம்',
              kannada: 'ಪ್ರೊಫೈಲ್',
              malayalam: 'പ്രൊഫൈൽ',
              marathi: 'प्रोफाइल',
              gujarati: 'પ્રોફાઇલ',
              bengali: 'প্রোফাইল',
              punjabi: 'ਪ੍ਰੋਫਾਈਲ',
              odia: 'ପ୍ରୋଫାଇଲ୍',
              assamese: 'প্ৰʼফাইল',
              konkani: 'प्रोफायल',
              nepali: 'प्रोफाइल',
              meitei: 'Profile',
              mizo: 'Profile',
              kashmiri: 'پروفائل',
              ladakhi: 'Profile',
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkResponse(
                onTap: onProfileTap,
                radius: 22,
                containedInkWell: false,
                highlightShape: BoxShape.circle,
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: Center(
                    child: SizedBox(
                      width: 36,
                      height: 36,
                      child: _HeaderProfileAvatar(
                        viewerPosterProfile: viewerPosterProfile,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
            ],
          ),
        );
      },
    );
  }
}

class _HeaderVideoBackground extends StatefulWidget {
  const _HeaderVideoBackground({required this.videoUrl});
  final String videoUrl;

  @override
  State<_HeaderVideoBackground> createState() => _HeaderVideoBackgroundState();
}

class _HeaderVideoBackgroundState extends State<_HeaderVideoBackground> {
  VideoPlayerController? _controller;

  @override
  void initState() {
    super.initState();
    _initVideo();
  }

  @override
  void didUpdateWidget(_HeaderVideoBackground oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.videoUrl != widget.videoUrl) {
      _controller?.dispose();
      _controller = null;
      _initVideo();
    }
  }

  void _initVideo() {
    final url = widget.videoUrl.trim();
    if (url.isEmpty) return;
    final controller = VideoPlayerController.networkUrl(Uri.parse(url));
    _controller = controller;
    controller.initialize().then((_) {
      if (mounted && _controller == controller) {
        controller.setLooping(true);
        controller.setVolume(0.0);
        controller.play();
        setState(() {});
      }
    }).catchError((_) {
      // Graceful fallback to gradient on network or decoder glitch
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = _controller;
    if (controller == null || !controller.value.isInitialized) {
      return const SizedBox.shrink();
    }
    return SizedBox.expand(
      child: FittedBox(
        fit: BoxFit.cover,
        clipBehavior: Clip.hardEdge,
        child: SizedBox(
          width: controller.value.size.width,
          height: controller.value.size.height,
          child: VideoPlayer(controller),
        ),
      ),
    );
  }
}

