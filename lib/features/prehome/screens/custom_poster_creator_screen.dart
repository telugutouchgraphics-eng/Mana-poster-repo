import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:image_gallery_saver_plus/image_gallery_saver_plus.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:screenshot/screenshot.dart';
import 'package:share_plus/share_plus.dart';

import 'package:mana_poster/app/config/app_public_info.dart';
import 'package:mana_poster/app/services/screen_security_service.dart';
import 'package:mana_poster/features/image_editor/models/background_presets.dart';
import 'package:mana_poster/features/prehome/services/poster_profile_service.dart';

enum PosterAspectRatio { square, portrait, story }

enum ElementType { text, badge, sticker, image }

enum PhotoShape { rectangle, rounded, circle }

// ---------------------------------------------------------------------------
// Canvas Element Model
// ---------------------------------------------------------------------------
class CanvasElement {
  CanvasElement({
    required this.id,
    required this.type,
    required this.dx,
    required this.dy,
    this.text = '',
    this.fontSize = 26.0,
    this.textColor = Colors.white,
    this.backgroundColor,
    this.letterSpacing = 0.5,
    this.lineHeight = 1.25,
    this.textAlign = TextAlign.center,
    this.fontWeight = FontWeight.bold,
    this.fontStyle = FontStyle.normal,
    this.isUppercase = false,
    this.fontFamily,
    this.hasShadow = true,
    this.shadowColor = Colors.black87,
    this.shadowBlur = 8.0,
    this.scale = 1.0,
    this.rotation = 0.0,
    this.icon,
    this.iconColor = Colors.amberAccent,
    this.imageFile,
    this.imageShape = PhotoShape.rounded,
    this.badgeLabel = '',
    this.badgeColor = const Color(0xFFE11D48),
    this.opacity = 1.0,
  });

  final String id;
  final ElementType type;
  double dx; // Relative 0.0 to 1.0
  double dy; // Relative 0.0 to 1.0
  String text;
  double fontSize;
  Color textColor;
  Color? backgroundColor;
  double letterSpacing;
  double lineHeight;
  TextAlign textAlign;
  FontWeight fontWeight;
  FontStyle fontStyle;
  bool isUppercase;
  String? fontFamily;
  bool hasShadow;
  Color shadowColor;
  double shadowBlur;
  double scale;
  double rotation; // Radians
  IconData? icon;
  Color iconColor;
  File? imageFile;
  PhotoShape imageShape;
  String badgeLabel;
  Color badgeColor;
  double opacity;

  CanvasElement copyWith({
    double? dx,
    double? dy,
    String? text,
    double? fontSize,
    Color? textColor,
    Color? backgroundColor,
    bool clearBackgroundColor = false,
    double? letterSpacing,
    double? lineHeight,
    TextAlign? textAlign,
    FontWeight? fontWeight,
    FontStyle? fontStyle,
    bool? isUppercase,
    String? fontFamily,
    bool clearFontFamily = false,
    bool? hasShadow,
    Color? shadowColor,
    double? shadowBlur,
    double? scale,
    double? rotation,
    IconData? icon,
    Color? iconColor,
    File? imageFile,
    PhotoShape? imageShape,
    String? badgeLabel,
    Color? badgeColor,
    double? opacity,
  }) {
    return CanvasElement(
      id: id,
      type: type,
      dx: dx ?? this.dx,
      dy: dy ?? this.dy,
      text: text ?? this.text,
      fontSize: fontSize ?? this.fontSize,
      textColor: textColor ?? this.textColor,
      backgroundColor: clearBackgroundColor ? null : (backgroundColor ?? this.backgroundColor),
      letterSpacing: letterSpacing ?? this.letterSpacing,
      lineHeight: lineHeight ?? this.lineHeight,
      textAlign: textAlign ?? this.textAlign,
      fontWeight: fontWeight ?? this.fontWeight,
      fontStyle: fontStyle ?? this.fontStyle,
      isUppercase: isUppercase ?? this.isUppercase,
      fontFamily: clearFontFamily ? null : (fontFamily ?? this.fontFamily),
      hasShadow: hasShadow ?? this.hasShadow,
      shadowColor: shadowColor ?? this.shadowColor,
      shadowBlur: shadowBlur ?? this.shadowBlur,
      scale: scale ?? this.scale,
      rotation: rotation ?? this.rotation,
      icon: icon ?? this.icon,
      iconColor: iconColor ?? this.iconColor,
      imageFile: imageFile ?? this.imageFile,
      imageShape: imageShape ?? this.imageShape,
      badgeLabel: badgeLabel ?? this.badgeLabel,
      badgeColor: badgeColor ?? this.badgeColor,
      opacity: opacity ?? this.opacity,
    );
  }

  CanvasElement cloneWithNewId() {
    return CanvasElement(
      id: 'elem_${DateTime.now().microsecondsSinceEpoch}',
      type: type,
      dx: (dx + 0.05).clamp(0.1, 0.9),
      dy: (dy + 0.05).clamp(0.1, 0.9),
      text: text,
      fontSize: fontSize,
      textColor: textColor,
      backgroundColor: backgroundColor,
      letterSpacing: letterSpacing,
      lineHeight: lineHeight,
      textAlign: textAlign,
      fontWeight: fontWeight,
      fontStyle: fontStyle,
      isUppercase: isUppercase,
      fontFamily: fontFamily,
      hasShadow: hasShadow,
      shadowColor: shadowColor,
      shadowBlur: shadowBlur,
      scale: scale,
      rotation: rotation,
      icon: icon,
      iconColor: iconColor,
      imageFile: imageFile,
      imageShape: imageShape,
      badgeLabel: badgeLabel,
      badgeColor: badgeColor,
      opacity: opacity,
    );
  }
}

// ---------------------------------------------------------------------------
// Curated HD Backdrop Model
// ---------------------------------------------------------------------------
class CuratedBackdrop {
  const CuratedBackdrop({
    required this.id,
    required this.name,
    required this.category,
    required this.imageUrl,
    required this.fallbackGradient,
  });

  final String id;
  final String name;
  final String category;
  final String imageUrl;
  final List<Color> fallbackGradient;
}

// ---------------------------------------------------------------------------
// Studio History Snapshot for Undo/Redo
// ---------------------------------------------------------------------------
class StudioSnapshot {
  StudioSnapshot({
    required this.elements,
    required this.backgroundColor,
    required this.gradientColors,
    required this.backgroundImageFile,
    required this.backgroundNetworkUrl,
    required this.dimmerOpacity,
    required this.aspectRatio,
    required this.showProfileFooter,
  });

  final List<CanvasElement> elements;
  final Color backgroundColor;
  final List<Color>? gradientColors;
  final File? backgroundImageFile;
  final String? backgroundNetworkUrl;
  final double dimmerOpacity;
  final PosterAspectRatio aspectRatio;
  final bool showProfileFooter;
}

// ---------------------------------------------------------------------------
// Main Screen Widget
// ---------------------------------------------------------------------------
class CustomPosterCreatorScreen extends StatefulWidget {
  const CustomPosterCreatorScreen({
    super.key,
    required this.viewerPosterProfile,
    this.isPro = false,
  });

  final PosterProfileData viewerPosterProfile;
  final bool isPro;

  @override
  State<CustomPosterCreatorScreen> createState() => _CustomPosterCreatorScreenState();
}

class _CustomPosterCreatorScreenState extends State<CustomPosterCreatorScreen> {
  final ScreenshotController _screenshotController = ScreenshotController();
  final ImagePicker _picker = ImagePicker();

  // Canvas Dimensions
  PosterAspectRatio _aspectRatio = PosterAspectRatio.square;

  // Background State
  Color _backgroundColor = const Color(0xFF161820);
  List<Color>? _gradientColors = const <Color>[
    Color(0xFF0F172A),
    Color(0xFF1E293B),
    Color(0xFF334155),
  ];
  File? _backgroundImageFile;
  String? _backgroundNetworkUrl;
  double _dimmerOpacity = 0.25;

  // Layer Stack of Canvas Elements (Initially Clean!)
  List<CanvasElement> _elements = <CanvasElement>[];
  String? _selectedElementId;

  // Profile Branding Footer
  bool _showProfileFooter = true;

  // Active Bottom Dock Tab: 0: Background, 1: Text, 2: Stickers, 3: Photo, 4: Branding
  int _activeDockTab = 0;

  // Sub-tabs for Background: 0: Images, 1: Gradients, 2: Solid Colors
  int _bgSubTab = 0;

  // Undo / Redo Stacks
  final List<StudioSnapshot> _undoStack = <StudioSnapshot>[];
  final List<StudioSnapshot> _redoStack = <StudioSnapshot>[];

  // AdMob Banner
  BannerAd? _bannerAd;
  bool _isBannerLoaded = false;
  bool _isExporting = false;

  // Android Native Fonts
  static const List<Map<String, String?>> _nativeFonts = [
    {'name': 'Default', 'family': null},
    {'name': 'Sans-Serif', 'family': 'sans-serif'},
    {'name': 'Serif', 'family': 'serif'},
    {'name': 'Monospace', 'family': 'monospace'},
    {'name': 'Casual', 'family': 'casual'},
  ];

  // Rich Curated HD System Images with Elegant Fallback Gradients
  static const List<CuratedBackdrop> _curatedBackdrops = [
    CuratedBackdrop(
      id: 'festive_gold',
      name: 'Golden Glow',
      category: 'Festive',
      imageUrl: 'https://images.unsplash.com/photo-1514525253161-7a46d19cd819?w=1080&q=80',
      fallbackGradient: [Color(0xFF78350F), Color(0xFFB45309), Color(0xFFF59E0B)],
    ),
    CuratedBackdrop(
      id: 'nature_sunrise',
      name: 'Sunrise Mist',
      category: 'Nature',
      imageUrl: 'https://images.unsplash.com/photo-1506744038136-46273834b3fb?w=1080&q=80',
      fallbackGradient: [Color(0xFF1E3A8A), Color(0xFF0EA5E9), Color(0xFFF97316)],
    ),
    CuratedBackdrop(
      id: 'temple_divine',
      name: 'Sacred Rays',
      category: 'Spiritual',
      imageUrl: 'https://images.unsplash.com/photo-1507525428034-b723cf961d3e?w=1080&q=80',
      fallbackGradient: [Color(0xFF7F1D1D), Color(0xFFEA580C), Color(0xFFFBBF24)],
    ),
    CuratedBackdrop(
      id: 'luxury_marble',
      name: 'Dark Marble',
      category: 'Textures',
      imageUrl: 'https://images.unsplash.com/photo-1550684848-fac1c5b4e853?w=1080&q=80',
      fallbackGradient: [Color(0xFF0F172A), Color(0xFF1E1B4B), Color(0xFF312E81)],
    ),
    CuratedBackdrop(
      id: 'modern_silk',
      name: 'Royal Silk',
      category: 'Textures',
      imageUrl: 'https://images.unsplash.com/photo-1618005182384-a83a8bd57fbe?w=1080&q=80',
      fallbackGradient: [Color(0xFF4C0519), Color(0xFF881337), Color(0xFFE11D48)],
    ),
    CuratedBackdrop(
      id: 'studio_minimal',
      name: 'Clean Studio',
      category: 'Studio',
      imageUrl: 'https://images.unsplash.com/photo-1579546929518-9e396f3cc809?w=1080&q=80',
      fallbackGradient: [Color(0xFF18181B), Color(0xFF27272A), Color(0xFF3F3F46)],
    ),
    CuratedBackdrop(
      id: 'festive_diya',
      name: 'Warm Lights',
      category: 'Festive',
      imageUrl: 'https://images.unsplash.com/photo-1513151233558-d860c5398176?w=1080&q=80',
      fallbackGradient: [Color(0xFF7C2D12), Color(0xFFC2410C), Color(0xFFF97316)],
    ),
    CuratedBackdrop(
      id: 'deep_cosmic',
      name: 'Cosmic Sky',
      category: 'Nature',
      imageUrl: 'https://images.unsplash.com/photo-1506703719100-a0f3a48c0f86?w=1080&q=80',
      fallbackGradient: [Color(0xFF020617), Color(0xFF0F172A), Color(0xFF1E3A8A)],
    ),
  ];

  static const List<Color> _swatchColors = <Color>[
    Colors.white,
    Colors.black,
    Color(0xFFFFEB3B), // Yellow
    Color(0xFFFFC107), // Amber / Gold
    Color(0xFFFF9800), // Orange
    Color(0xFFF44336), // Red
    Color(0xFFE91E63), // Pink
    Color(0xFF9C27B0), // Purple
    Color(0xFF3F51B5), // Indigo
    Color(0xFF2196F3), // Blue
    Color(0xFF00BCD4), // Cyan
    Color(0xFF009688), // Teal
    Color(0xFF4CAF50), // Green
    Color(0xFF8BC34A), // Light Green
    Color(0xFF795548), // Brown
    Color(0xFF607D8B), // Blue Grey
  ];

  @override
  void initState() {
    super.initState();
    unawaited(ScreenSecurityService.unprotectScreen());
    _initBannerAd();
    _takeSnapshot(); // Record initial clean state
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  void _initBannerAd() {
    if (kIsWeb || !Platform.isAndroid || widget.isPro || !AppPublicInfo.hasEditorBannerAdUnitId) {
      return;
    }
    try {
      _bannerAd = BannerAd(
        adUnitId: AppPublicInfo.adMobEditorBannerAdUnitId,
        size: AdSize.banner,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: (ad) {
            if (mounted) setState(() => _isBannerLoaded = true);
          },
          onAdFailedToLoad: (ad, error) {
            ad.dispose();
            _bannerAd = null;
            if (mounted) setState(() => _isBannerLoaded = false);
          },
        ),
      )..load();
    } catch (_) {}
  }

  // ---------------------------------------------------------------------------
  // Undo / Redo Mechanism
  // ---------------------------------------------------------------------------
  void _takeSnapshot() {
    _undoStack.add(
      StudioSnapshot(
        elements: _elements.map((e) => e.copyWith()).toList(),
        backgroundColor: _backgroundColor,
        gradientColors: _gradientColors == null ? null : List<Color>.from(_gradientColors!),
        backgroundImageFile: _backgroundImageFile,
        backgroundNetworkUrl: _backgroundNetworkUrl,
        dimmerOpacity: _dimmerOpacity,
        aspectRatio: _aspectRatio,
        showProfileFooter: _showProfileFooter,
      ),
    );
    if (_undoStack.length > 30) {
      _undoStack.removeAt(0);
    }
    _redoStack.clear();
  }

  void _undo() {
    if (_undoStack.length <= 1) return;
    final current = _undoStack.removeLast();
    _redoStack.add(current);
    final previous = _undoStack.last;
    setState(() {
      _elements = previous.elements.map((e) => e.copyWith()).toList();
      _backgroundColor = previous.backgroundColor;
      _gradientColors = previous.gradientColors == null ? null : List<Color>.from(previous.gradientColors!);
      _backgroundImageFile = previous.backgroundImageFile;
      _backgroundNetworkUrl = previous.backgroundNetworkUrl;
      _dimmerOpacity = previous.dimmerOpacity;
      _aspectRatio = previous.aspectRatio;
      _showProfileFooter = previous.showProfileFooter;
      _selectedElementId = null;
    });
  }

  void _redo() {
    if (_redoStack.isEmpty) return;
    final next = _redoStack.removeLast();
    _undoStack.add(next);
    setState(() {
      _elements = next.elements.map((e) => e.copyWith()).toList();
      _backgroundColor = next.backgroundColor;
      _gradientColors = next.gradientColors == null ? null : List<Color>.from(next.gradientColors!);
      _backgroundImageFile = next.backgroundImageFile;
      _backgroundNetworkUrl = next.backgroundNetworkUrl;
      _dimmerOpacity = next.dimmerOpacity;
      _aspectRatio = next.aspectRatio;
      _showProfileFooter = next.showProfileFooter;
      _selectedElementId = null;
    });
  }

  CanvasElement? get _activeElement {
    if (_selectedElementId == null) return null;
    try {
      return _elements.firstWhere((e) => e.id == _selectedElementId);
    } catch (_) {
      return null;
    }
  }

  void _updateActiveElement(CanvasElement Function(CanvasElement) update) {
    final active = _activeElement;
    if (active == null) return;
    setState(() {
      final index = _elements.indexWhere((e) => e.id == active.id);
      if (index != -1) {
        _elements[index] = update(_elements[index]);
      }
    });
  }

  // ---------------------------------------------------------------------------
  // Action Helpers
  // ---------------------------------------------------------------------------
  void _addNewText([String initial = 'Tap to Edit Text']) {
    _takeSnapshot();
    final newElement = CanvasElement(
      id: 'text_${DateTime.now().microsecondsSinceEpoch}',
      type: ElementType.text,
      dx: 0.5,
      dy: 0.45,
      text: initial,
      fontSize: 28.0,
      textColor: Colors.white,
      fontWeight: FontWeight.bold,
      hasShadow: true,
      shadowColor: Colors.black87,
    );
    setState(() {
      _elements.add(newElement);
      _selectedElementId = newElement.id;
      _activeDockTab = 1; // Open Text Controls
    });
  }

  Future<void> _pickBackgroundImageFromGallery() async {
    try {
      final picked = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 95);
      if (picked != null) {
        _takeSnapshot();
        setState(() {
          _backgroundImageFile = File(picked.path);
          _backgroundNetworkUrl = null;
          _gradientColors = null;
        });
      }
    } catch (e) {
      _showToast('Failed to pick image: $e');
    }
  }

  Future<void> _addPhotoOverlayFromGallery() async {
    try {
      final picked = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 95);
      if (picked != null) {
        _takeSnapshot();
        final newElement = CanvasElement(
          id: 'photo_${DateTime.now().microsecondsSinceEpoch}',
          type: ElementType.image,
          dx: 0.5,
          dy: 0.4,
          imageFile: File(picked.path),
          imageShape: PhotoShape.rounded,
          scale: 1.0,
        );
        setState(() {
          _elements.add(newElement);
          _selectedElementId = newElement.id;
          _activeDockTab = 3; // Switch to Photo tab
        });
      }
    } catch (e) {
      _showToast('Failed to load photo: $e');
    }
  }

  void _addBadgeSticker(String label, Color color) {
    _takeSnapshot();
    final newElement = CanvasElement(
      id: 'badge_${DateTime.now().microsecondsSinceEpoch}',
      type: ElementType.badge,
      dx: 0.5,
      dy: 0.35,
      badgeLabel: label,
      badgeColor: color,
      textColor: Colors.white,
      fontSize: 16.0,
      fontWeight: FontWeight.w800,
    );
    setState(() {
      _elements.add(newElement);
      _selectedElementId = newElement.id;
    });
  }

  void _addEmojiSticker(IconData icon, Color color) {
    _takeSnapshot();
    final newElement = CanvasElement(
      id: 'sticker_${DateTime.now().microsecondsSinceEpoch}',
      type: ElementType.sticker,
      dx: 0.5,
      dy: 0.35,
      icon: icon,
      iconColor: color,
      fontSize: 48.0,
    );
    setState(() {
      _elements.add(newElement);
      _selectedElementId = newElement.id;
    });
  }

  void _duplicateElement(CanvasElement elem) {
    _takeSnapshot();
    final cloned = elem.cloneWithNewId();
    setState(() {
      _elements.add(cloned);
      _selectedElementId = cloned.id;
    });
    _showToast('Element Duplicated');
  }

  void _deleteElement(String id) {
    _takeSnapshot();
    setState(() {
      _elements.removeWhere((e) => e.id == id);
      if (_selectedElementId == id) {
        _selectedElementId = null;
      }
    });
  }

  void _bringToFront(String id) {
    _takeSnapshot();
    setState(() {
      final index = _elements.indexWhere((e) => e.id == id);
      if (index != -1) {
        final elem = _elements.removeAt(index);
        _elements.add(elem);
      }
    });
  }

  void _sendToBack(String id) {
    _takeSnapshot();
    setState(() {
      final index = _elements.indexWhere((e) => e.id == id);
      if (index != -1) {
        final elem = _elements.removeAt(index);
        _elements.insert(0, elem);
      }
    });
  }

  void _clearCanvas() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E2028),
        title: const Text('Reset Canvas?', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
        content: const Text('This will remove all text and stickers from your canvas.', style: TextStyle(color: Colors.white70, fontSize: 14)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel', style: TextStyle(color: Colors.white54)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFEF4444)),
            onPressed: () {
              Navigator.pop(ctx);
              _takeSnapshot();
              setState(() {
                _elements.clear();
                _selectedElementId = null;
              });
              _showToast('Canvas Cleared');
            },
            child: const Text('Clear All', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  void _openTextEditorDialog(CanvasElement element) {
    final controller = TextEditingController(text: element.text);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF181A22),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 20,
            bottom: MediaQuery.of(ctx).viewInsets.bottom + 20,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('Edit Text', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: const Icon(Icons.close_rounded, color: Colors.white54),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              TextField(
                controller: controller,
                autofocus: true,
                maxLines: 4,
                style: const TextStyle(color: Colors.white, fontSize: 16),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: const Color(0xFF222530),
                  hintText: 'Enter your message...',
                  hintStyle: const TextStyle(color: Colors.white38),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: const BorderSide(color: Color(0xFF00E5FF), width: 1.5),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF00E5FF),
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                onPressed: () {
                  final text = controller.text.trim();
                  if (text.isNotEmpty) {
                    _takeSnapshot();
                    _updateActiveElement((e) => e.copyWith(text: text));
                  }
                  Navigator.pop(ctx);
                },
                child: const Text('Done', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
              ),
            ],
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------------------
  // Export & Share
  // ---------------------------------------------------------------------------
  Future<void> _exportPoster({required bool shareAfterSave}) async {
    if (_isExporting) return;
    setState(() {
      _selectedElementId = null; // Hide bounding box
      _isExporting = true;
    });

    try {
      final imageBytes = await _screenshotController.capture(
        pixelRatio: 3.0,
        delay: const Duration(milliseconds: 150),
      );

      if (imageBytes == null) {
        _showToast('Failed to capture poster image.');
        return;
      }

      final fileName = 'Poster_${DateTime.now().millisecondsSinceEpoch}';
      final result = await ImageGallerySaverPlus.saveImage(
        imageBytes,
        quality: 100,
        name: fileName,
      );

      final isSuccess = result != null && (result['isSuccess'] == true || result['filePath'] != null);

      if (shareAfterSave) {
        final tempDir = await getTemporaryDirectory();
        final file = File('${tempDir.path}/$fileName.png');
        await file.writeAsBytes(imageBytes);

        if (mounted) {
          await SharePlus.instance.share(
            ShareParams(
              files: [XFile(file.path)],
              text: 'Designed with Mana Poster Studio Pro ✨',
            ),
          );
        }
      } else {
        _showToast(isSuccess ? '✅ Saved to Gallery!' : 'Poster image saved.');
      }
    } catch (e) {
      _showToast('Export failed: $e');
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  void _showToast(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
        backgroundColor: const Color(0xFF1E222D),
        behavior: SnackBarBehavior.floating,
        duration: const Duration(seconds: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // UI Builder
  // ---------------------------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D0E12),
      body: SafeArea(
        child: Column(
          children: [
            // Top Navigation & Action Bar
            _buildTopAppBar(),

            // Central Interactive Studio Canvas
            Expanded(
              child: GestureDetector(
                onTap: () {
                  if (_selectedElementId != null) {
                    setState(() => _selectedElementId = null);
                  }
                },
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: _buildCanvasStage(),
                  ),
                ),
              ),
            ),

            // Vivo Bottom Dock Controls & Panels
            _buildVivoToolDock(),

            // AdMob Banner if enabled
            if (_isBannerLoaded && _bannerAd != null)
              Container(
                height: 52,
                color: const Color(0xFF0A0B0E),
                alignment: Alignment.center,
                child: AdWidget(ad: _bannerAd!),
              ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Top App Bar
  // ---------------------------------------------------------------------------
  Widget _buildTopAppBar() {
    return Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: const BoxDecoration(
        color: Color(0xFF12141B),
        border: Border(bottom: BorderSide(color: Color(0xFF1F222E), width: 1)),
      ),
      child: Row(
        children: [
          // Back button
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white, size: 20),
            onPressed: () => Navigator.pop(context),
            tooltip: 'Back',
          ),

          // Undo / Redo
          IconButton(
            icon: Icon(
              Icons.undo_rounded,
              color: _undoStack.length > 1 ? Colors.white : Colors.white24,
              size: 22,
            ),
            onPressed: _undoStack.length > 1 ? _undo : null,
            tooltip: 'Undo',
          ),
          IconButton(
            icon: Icon(
              Icons.redo_rounded,
              color: _redoStack.isNotEmpty ? Colors.white : Colors.white24,
              size: 22,
            ),
            onPressed: _redoStack.isNotEmpty ? _redo : null,
            tooltip: 'Redo',
          ),

          // Aspect Ratio Switcher Pill
          _buildAspectRatioSelector(),

          const Spacer(),

          // Clear Canvas
          IconButton(
            icon: const Icon(Icons.delete_sweep_outlined, color: Colors.white60, size: 22),
            onPressed: _clearCanvas,
            tooltip: 'Clear Canvas',
          ),

          // Save Button
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF00E5FF),
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              elevation: 0,
            ),
            onPressed: _isExporting ? null : () => _exportPoster(shareAfterSave: false),
            icon: _isExporting
                ? const SizedBox(width: 14, height: 14, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.black))
                : const Icon(Icons.file_download_outlined, size: 18),
            label: const Text('Save', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
          ),

          const SizedBox(width: 6),

          // Share Button
          IconButton(
            icon: const Icon(Icons.share_rounded, color: Colors.white, size: 20),
            onPressed: _isExporting ? null : () => _exportPoster(shareAfterSave: true),
            tooltip: 'Share',
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Aspect Ratio Selector
  // ---------------------------------------------------------------------------
  Widget _buildAspectRatioSelector() {
    return PopupMenuButton<PosterAspectRatio>(
      color: const Color(0xFF1E212B),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      initialValue: _aspectRatio,
      onSelected: (val) {
        _takeSnapshot();
        setState(() => _aspectRatio = val);
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: const Color(0xFF222533),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFF33384B)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              _aspectRatio == PosterAspectRatio.square
                  ? Icons.crop_square_rounded
                  : _aspectRatio == PosterAspectRatio.portrait
                      ? Icons.crop_portrait_rounded
                      : Icons.stay_current_portrait_rounded,
              size: 16,
              color: const Color(0xFF00E5FF),
            ),
            const SizedBox(width: 6),
            Text(
              _aspectRatio == PosterAspectRatio.square
                  ? '1:1'
                  : _aspectRatio == PosterAspectRatio.portrait
                      ? '4:5'
                      : '9:16',
              style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
            ),
            const Icon(Icons.arrow_drop_down_rounded, color: Colors.white54, size: 18),
          ],
        ),
      ),
      itemBuilder: (ctx) => [
        const PopupMenuItem(
          value: PosterAspectRatio.square,
          child: Text('1:1 Square (Feed)', style: TextStyle(color: Colors.white)),
        ),
        const PopupMenuItem(
          value: PosterAspectRatio.portrait,
          child: Text('4:5 Portrait (Poster)', style: TextStyle(color: Colors.white)),
        ),
        const PopupMenuItem(
          value: PosterAspectRatio.story,
          child: Text('9:16 Story (Status)', style: TextStyle(color: Colors.white)),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // Canvas Stage
  // ---------------------------------------------------------------------------
  Widget _buildCanvasStage() {
    final double ratio = _aspectRatio == PosterAspectRatio.square
        ? 1.0
        : _aspectRatio == PosterAspectRatio.portrait
            ? 4.0 / 5.0
            : 9.0 / 16.0;

    return AspectRatio(
      aspectRatio: ratio,
      child: Screenshot(
        controller: _screenshotController,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.6),
                blurRadius: 24,
                spreadRadius: 4,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final canvasWidth = constraints.maxWidth;
              final canvasHeight = constraints.maxHeight;

              return Stack(
                clipBehavior: Clip.none,
                children: [
                  // Layer 1: Background Surface
                  Positioned.fill(child: _buildBackgroundSurface()),

                  // Layer 2: Dimmer Tint Overlay
                  Positioned.fill(
                    child: Container(
                      color: Colors.black.withValues(alpha: _dimmerOpacity),
                    ),
                  ),

                  // Layer 3: Canvas Elements (Text, Stickers, Photos)
                  for (final element in _elements)
                    _buildPositionedElement(element, canvasWidth, canvasHeight),

                  // Layer 4: Profile Branding Footer
                  if (_showProfileFooter)
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: _buildBrandingFooter(),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Background Surface
  // ---------------------------------------------------------------------------
  Widget _buildBackgroundSurface() {
    // 1. Picked Local File
    if (_backgroundImageFile != null) {
      return Image.file(
        _backgroundImageFile!,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) => _buildFallbackColorOrGradient(),
      );
    }

    // 2. Curated Network Image
    if (_backgroundNetworkUrl != null) {
      return Image.network(
        _backgroundNetworkUrl!,
        fit: BoxFit.cover,
        loadingBuilder: (ctx, child, progress) {
          if (progress == null) return child;
          return _buildFallbackColorOrGradient();
        },
        errorBuilder: (context, error, stackTrace) => _buildFallbackColorOrGradient(),
      );
    }

    // 3. Fallback Gradient / Solid Color
    return _buildFallbackColorOrGradient();
  }

  Widget _buildFallbackColorOrGradient() {
    if (_gradientColors != null && _gradientColors!.length >= 2) {
      return Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: _gradientColors!,
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      );
    }
    return Container(color: _backgroundColor);
  }

  // ---------------------------------------------------------------------------
  // Canvas Elements Layout & Direct Manipulation
  // ---------------------------------------------------------------------------
  Widget _buildPositionedElement(CanvasElement element, double canvasWidth, double canvasHeight) {
    final isSelected = element.id == _selectedElementId;
    final pixelX = element.dx * canvasWidth;
    final pixelY = element.dy * canvasHeight;

    return Positioned(
      left: pixelX,
      top: pixelY,
      child: FractionalTranslation(
        translation: const Offset(-0.5, -0.5),
        child: GestureDetector(
          onTap: () {
            setState(() {
              _selectedElementId = element.id;
              if (element.type == ElementType.text) {
                _activeDockTab = 1; // Open Text Controls
              } else if (element.type == ElementType.image) {
                _activeDockTab = 3; // Open Photo Controls
              }
            });
          },
          onDoubleTap: () {
            if (element.type == ElementType.text) {
              _openTextEditorDialog(element);
            }
          },
          onPanUpdate: (details) {
            _updateActiveElement((e) {
              final newDx = (pixelX + details.delta.dx) / canvasWidth;
              final newDy = (pixelY + details.delta.dy) / canvasHeight;
              return e.copyWith(
                dx: newDx.clamp(0.05, 0.95),
                dy: newDy.clamp(0.05, 0.95),
              );
            });
          },
          child: Transform.rotate(
            angle: element.rotation,
            child: Transform.scale(
              scale: element.scale,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  // Actual Rendered Content
                  _buildElementContent(element),

                  // Minimal Vivo Bounding Box & Quick Actions when selected
                  if (isSelected && !_isExporting)
                    _buildSelectionOverlay(element),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildElementContent(CanvasElement element) {
    switch (element.type) {
      case ElementType.text:
        final style = TextStyle(
          fontSize: element.fontSize,
          color: element.textColor,
          fontWeight: element.fontWeight,
          fontStyle: element.fontStyle,
          fontFamily: element.fontFamily,
          letterSpacing: element.letterSpacing,
          height: element.lineHeight,
          shadows: element.hasShadow
              ? [
                  Shadow(
                    color: element.shadowColor,
                    blurRadius: element.shadowBlur,
                    offset: const Offset(2, 2),
                  ),
                ]
              : null,
        );

        final textWidget = Text(
          element.isUppercase ? element.text.toUpperCase() : element.text,
          textAlign: element.textAlign,
          style: style,
        );

        if (element.backgroundColor != null) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: element.backgroundColor,
              borderRadius: BorderRadius.circular(8),
            ),
            child: textWidget,
          );
        }
        return Padding(
          padding: const EdgeInsets.all(8.0),
          child: textWidget,
        );

      case ElementType.badge:
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: element.badgeColor,
            borderRadius: BorderRadius.circular(24),
            boxShadow: const [
              BoxShadow(color: Colors.black45, blurRadius: 10, offset: Offset(0, 4)),
            ],
          ),
          child: Text(
            element.badgeLabel,
            style: TextStyle(
              color: element.textColor,
              fontSize: element.fontSize,
              fontWeight: element.fontWeight,
            ),
          ),
        );

      case ElementType.sticker:
        return Icon(
          element.icon ?? Icons.star_rounded,
          color: element.iconColor,
          size: element.fontSize,
        );

      case ElementType.image:
        if (element.imageFile == null) return const SizedBox.shrink();
        final img = Image.file(
          element.imageFile!,
          width: 140,
          height: 140,
          fit: BoxFit.cover,
        );

        if (element.imageShape == PhotoShape.circle) {
          return ClipOval(child: img);
        } else if (element.imageShape == PhotoShape.rounded) {
          return ClipRRect(borderRadius: BorderRadius.circular(16), child: img);
        }
        return img;
    }
  }

  Widget _buildSelectionOverlay(CanvasElement element) {
    return Positioned.fill(
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: const Color(0xFF00E5FF), width: 1.5),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            // 4 Corner dots
            _buildHandleDot(Alignment.topLeft),
            _buildHandleDot(Alignment.topRight),
            _buildHandleDot(Alignment.bottomLeft),
            _buildHandleDot(Alignment.bottomRight),

            // Top Quick Action Floating Bar
            Positioned(
              top: -46,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 3),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E212B),
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [BoxShadow(color: Colors.black87, blurRadius: 8)],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (element.type == ElementType.text)
                        IconButton(
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                          icon: const Icon(Icons.edit_rounded, color: Colors.white, size: 16),
                          onPressed: () => _openTextEditorDialog(element),
                        ),
                      IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                        icon: const Icon(Icons.copy_rounded, color: Colors.white, size: 16),
                        onPressed: () => _duplicateElement(element),
                      ),
                      IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                        icon: const Icon(Icons.flip_to_front_rounded, color: Colors.white, size: 16),
                        onPressed: () => _bringToFront(element.id),
                      ),
                      IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                        icon: const Icon(Icons.flip_to_back_rounded, color: Colors.white, size: 16),
                        onPressed: () => _sendToBack(element.id),
                      ),
                      IconButton(
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                        icon: const Icon(Icons.delete_outline_rounded, color: Color(0xFFFF5252), size: 18),
                        onPressed: () => _deleteElement(element.id),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHandleDot(Alignment alignment) {
    return Align(
      alignment: alignment,
      child: Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: const Color(0xFF00E5FF),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.black, width: 1.5),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Profile Branding Footer
  // ---------------------------------------------------------------------------
  Widget _buildBrandingFooter() {
    final profile = widget.viewerPosterProfile;
    final name = profile.activeName;
    final phone = profile.activeWhatsappNumber;
    final designation = profile.effectivePersonalDesignation;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.65),
        border: const Border(top: BorderSide(color: Colors.white24, width: 0.8)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: const Color(0xFF00E5FF),
            child: Text(
              name.isNotEmpty ? name[0].toUpperCase() : 'M',
              style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (name.isNotEmpty)
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
                  ),
                if (designation.isNotEmpty)
                  Text(
                    designation,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: Color(0xFF00E5FF), fontSize: 11, fontWeight: FontWeight.w500),
                  ),
              ],
            ),
          ),
          if (phone.isNotEmpty)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.phone_in_talk_rounded, color: Colors.greenAccent, size: 14),
                const SizedBox(width: 4),
                Text(
                  phone,
                  style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold),
                ),
              ],
            ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Vivo Tool Dock & Bottom Control Panel
  // ---------------------------------------------------------------------------
  Widget _buildVivoToolDock() {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF13151D),
        border: Border(top: BorderSide(color: Color(0xFF1E212E), width: 1)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Sub-Panel for Active Tab
          AnimatedSize(
            duration: const Duration(milliseconds: 200),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: const Color(0xFF181B24),
              child: _buildActiveSubPanel(),
            ),
          ),

          // Main 5-Tab Dock
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildDockTabItem(index: 0, icon: Icons.wallpaper_rounded, label: 'Background'),
                _buildDockTabItem(index: 1, icon: Icons.text_fields_rounded, label: 'Text'),
                _buildDockTabItem(index: 2, icon: Icons.auto_awesome_rounded, label: 'Stickers'),
                _buildDockTabItem(index: 3, icon: Icons.add_photo_alternate_rounded, label: 'Photo'),
                _buildDockTabItem(index: 4, icon: Icons.badge_outlined, label: 'Branding'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDockTabItem({required int index, required IconData icon, required String label}) {
    final isSelected = _activeDockTab == index;
    return InkWell(
      onTap: () => setState(() => _activeDockTab = index),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              color: isSelected ? const Color(0xFF00E5FF) : Colors.white54,
              size: 24,
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: TextStyle(
                color: isSelected ? const Color(0xFF00E5FF) : Colors.white54,
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // Sub-Panels
  // ---------------------------------------------------------------------------
  Widget _buildActiveSubPanel() {
    switch (_activeDockTab) {
      case 0:
        return _buildBackgroundSubPanel();
      case 1:
        return _buildTextSubPanel();
      case 2:
        return _buildStickersSubPanel();
      case 3:
        return _buildPhotoSubPanel();
      case 4:
        return _buildBrandingSubPanel();
      default:
        return const SizedBox.shrink();
    }
  }

  // Tab 0: Background Sub-Panel
  Widget _buildBackgroundSubPanel() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Sub-tabs: Images | Gradients | Solid Colors
        Row(
          children: [
            _buildPillTab(title: 'HD Images', isSelected: _bgSubTab == 0, onTap: () => setState(() => _bgSubTab = 0)),
            const SizedBox(width: 8),
            _buildPillTab(title: 'Gradients', isSelected: _bgSubTab == 1, onTap: () => setState(() => _bgSubTab = 1)),
            const SizedBox(width: 8),
            _buildPillTab(title: 'Solid', isSelected: _bgSubTab == 2, onTap: () => setState(() => _bgSubTab = 2)),
            const Spacer(),
            // Dimmer Slider
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.brightness_medium_rounded, color: Colors.white54, size: 16),
                SizedBox(
                  width: 90,
                  child: SliderTheme(
                    data: SliderTheme.of(context).copyWith(
                      thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 6),
                      trackHeight: 3,
                    ),
                    child: Slider(
                      value: _dimmerOpacity,
                      min: 0.0,
                      max: 0.8,
                      activeColor: const Color(0xFF00E5FF),
                      inactiveColor: Colors.white24,
                      onChanged: (val) => setState(() => _dimmerOpacity = val),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Content for Sub-tabs
        if (_bgSubTab == 0) ...[
          // HD Images & From Gallery Picker
          SizedBox(
            height: 72,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                // Pick from Phone Gallery Card
                InkWell(
                  onTap: _pickBackgroundImageFromGallery,
                  borderRadius: BorderRadius.circular(12),
                  child: Container(
                    width: 72,
                    margin: const EdgeInsets.only(right: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFF222533),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFF00E5FF), width: 1.5),
                    ),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add_photo_alternate_rounded, color: Color(0xFF00E5FF), size: 24),
                        SizedBox(height: 4),
                        Text('Gallery', style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),

                // Curated HD Images
                for (final backdrop in _curatedBackdrops)
                  Padding(
                    padding: const EdgeInsets.only(right: 10),
                    child: InkWell(
                      onTap: () {
                        _takeSnapshot();
                        setState(() {
                          _backgroundNetworkUrl = backdrop.imageUrl;
                          _backgroundImageFile = null;
                          _gradientColors = null;
                        });
                      },
                      borderRadius: BorderRadius.circular(12),
                      child: Container(
                        width: 72,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: _backgroundNetworkUrl == backdrop.imageUrl ? const Color(0xFF00E5FF) : Colors.transparent,
                            width: 2,
                          ),
                          gradient: LinearGradient(colors: backdrop.fallbackGradient),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.network(backdrop.imageUrl, fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) => const SizedBox()),
                            Positioned(
                              bottom: 0,
                              left: 0,
                              right: 0,
                              child: Container(
                                padding: const EdgeInsets.symmetric(vertical: 2),
                                color: Colors.black54,
                                child: Text(
                                  backdrop.name,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(color: Colors.white, fontSize: 9, fontWeight: FontWeight.bold),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ] else if (_bgSubTab == 1) ...[
          // Gradients
          SizedBox(
            height: 52,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: editorBackgroundGradients.length,
              itemBuilder: (ctx, i) {
                final grad = editorBackgroundGradients[i];
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: InkWell(
                    onTap: () {
                      _takeSnapshot();
                      setState(() {
                        _gradientColors = grad;
                        _backgroundNetworkUrl = null;
                        _backgroundImageFile = null;
                      });
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 52,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: grad),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _gradientColors == grad ? Colors.white : Colors.white24,
                          width: _gradientColors == grad ? 2 : 1,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ] else ...[
          // Solid Colors
          SizedBox(
            height: 52,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: editorBackgroundColors.length,
              itemBuilder: (ctx, i) {
                final c = editorBackgroundColors[i];
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: InkWell(
                    onTap: () {
                      _takeSnapshot();
                      setState(() {
                        _backgroundColor = c;
                        _gradientColors = null;
                        _backgroundNetworkUrl = null;
                        _backgroundImageFile = null;
                      });
                    },
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      width: 52,
                      decoration: BoxDecoration(
                        color: c,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _backgroundColor == c && _gradientColors == null ? Colors.white : Colors.white24,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  // Tab 1: Text Sub-Panel
  Widget _buildTextSubPanel() {
    final active = _activeElement;
    final isTextActive = active != null && active.type == ElementType.text;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00E5FF),
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: () => _addNewText(),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Add Text', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            ),
            const SizedBox(width: 10),
            if (isTextActive) ...[
              IconButton(
                icon: const Icon(Icons.edit_note_rounded, color: Colors.white, size: 24),
                onPressed: () => _openTextEditorDialog(active),
                tooltip: 'Edit Words',
              ),
              IconButton(
                icon: Icon(
                  Icons.format_bold_rounded,
                  color: active.fontWeight == FontWeight.bold ? const Color(0xFF00E5FF) : Colors.white54,
                  size: 22,
                ),
                onPressed: () {
                  _updateActiveElement((e) => e.copyWith(
                    fontWeight: e.fontWeight == FontWeight.bold ? FontWeight.normal : FontWeight.bold,
                  ));
                },
              ),
              IconButton(
                icon: Icon(
                  Icons.format_align_center_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                onPressed: () {
                  _updateActiveElement((e) {
                    final next = e.textAlign == TextAlign.center
                        ? TextAlign.left
                        : e.textAlign == TextAlign.left
                            ? TextAlign.right
                            : TextAlign.center;
                    return e.copyWith(textAlign: next);
                  });
                },
              ),
              IconButton(
                icon: Icon(
                  Icons.text_fields_rounded,
                  color: active.isUppercase ? const Color(0xFF00E5FF) : Colors.white54,
                  size: 22,
                ),
                onPressed: () {
                  _updateActiveElement((e) => e.copyWith(isUppercase: !e.isUppercase));
                },
                tooltip: 'Caps Toggle',
              ),
            ],
          ],
        ),

        if (isTextActive) ...[
          const SizedBox(height: 10),

          // Size Slider
          Row(
            children: [
              const Text('Size', style: TextStyle(color: Colors.white70, fontSize: 12)),
              Expanded(
                child: Slider(
                  value: active.fontSize,
                  min: 14.0,
                  max: 72.0,
                  activeColor: const Color(0xFF00E5FF),
                  inactiveColor: Colors.white24,
                  onChanged: (val) => _updateActiveElement((e) => e.copyWith(fontSize: val)),
                ),
              ),
              Text('${active.fontSize.toInt()}sp', style: const TextStyle(color: Colors.white70, fontSize: 11)),
            ],
          ),

          // Native Fonts Bar
          SizedBox(
            height: 34,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _nativeFonts.length,
              itemBuilder: (ctx, i) {
                final font = _nativeFonts[i];
                final isSelected = active.fontFamily == font['family'];
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text(font['name']!),
                    selected: isSelected,
                    onSelected: (_) {
                      _updateActiveElement((e) => e.copyWith(
                        fontFamily: font['family'],
                        clearFontFamily: font['family'] == null,
                      ));
                    },
                    selectedColor: const Color(0xFF00E5FF),
                    backgroundColor: const Color(0xFF222533),
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.black : Colors.white,
                      fontSize: 11,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),

          // Text Colors Palette
          SizedBox(
            height: 32,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: _swatchColors.length,
              itemBuilder: (ctx, i) {
                final c = _swatchColors[i];
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: InkWell(
                    onTap: () => _updateActiveElement((e) => e.copyWith(textColor: c)),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      width: 32,
                      decoration: BoxDecoration(
                        color: c,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: active.textColor == c ? const Color(0xFF00E5FF) : Colors.white24,
                          width: active.textColor == c ? 2.5 : 1,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }

  // Tab 2: Stickers & Shapes Sub-Panel
  Widget _buildStickersSubPanel() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Quick Badges & Tags', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        SizedBox(
          height: 36,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _buildBadgeChoice('🎉 FESTIVAL', const Color(0xFFF59E0B)),
              _buildBadgeChoice('⭐ SPECIAL', const Color(0xFFE11D48)),
              _buildBadgeChoice('🔥 50% OFF', const Color(0xFFDC2626)),
              _buildBadgeChoice('📢 ANNOUNCEMENT', const Color(0xFF2563EB)),
              _buildBadgeChoice('✨ NEW OFFER', const Color(0xFF10B981)),
              _buildBadgeChoice('🙏 GREETINGS', const Color(0xFF7C3AED)),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const Text('Icons & Shapes', style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        SizedBox(
          height: 40,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              _buildEmojiButton(Icons.celebration_rounded, Colors.amberAccent),
              _buildEmojiButton(Icons.local_fire_department_rounded, Colors.orangeAccent),
              _buildEmojiButton(Icons.star_rounded, Colors.yellowAccent),
              _buildEmojiButton(Icons.favorite_rounded, Colors.pinkAccent),
              _buildEmojiButton(Icons.check_circle_rounded, Colors.greenAccent),
              _buildEmojiButton(Icons.verified_rounded, const Color(0xFF00E5FF)),
              _buildEmojiButton(Icons.card_giftcard_rounded, Colors.purpleAccent),
              _buildEmojiButton(Icons.lightbulb_rounded, Colors.amber),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildBadgeChoice(String label, Color color) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ActionChip(
        backgroundColor: color,
        label: Text(label, style: const TextStyle(color: Colors.white, fontSize: 11, fontWeight: FontWeight.bold)),
        onPressed: () => _addBadgeSticker(label, color),
      ),
    );
  }

  Widget _buildEmojiButton(IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: InkWell(
        onTap: () => _addEmojiSticker(icon, color),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 40,
          decoration: BoxDecoration(
            color: const Color(0xFF222533),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
      ),
    );
  }

  // Tab 3: Photo / Logo Sub-Panel
  Widget _buildPhotoSubPanel() {
    final active = _activeElement;
    final isPhotoActive = active != null && active.type == ElementType.image;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF00E5FF),
                foregroundColor: Colors.black,
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: _addPhotoOverlayFromGallery,
              icon: const Icon(Icons.add_photo_alternate_rounded, size: 18),
              label: const Text('Add Photo / Logo', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
            ),
            const SizedBox(width: 12),
            if (isPhotoActive) ...[
              // Mask shape switch
              IconButton(
                icon: Icon(
                  active.imageShape == PhotoShape.circle ? Icons.circle_outlined : Icons.crop_square_rounded,
                  color: const Color(0xFF00E5FF),
                  size: 22,
                ),
                onPressed: () {
                  _updateActiveElement((e) => e.copyWith(
                    imageShape: e.imageShape == PhotoShape.circle
                        ? PhotoShape.rounded
                        : e.imageShape == PhotoShape.rounded
                            ? PhotoShape.rectangle
                            : PhotoShape.circle,
                  ));
                },
                tooltip: 'Shape Mask',
              ),
            ],
          ],
        ),
        if (isPhotoActive) ...[
          const SizedBox(height: 10),
          Row(
            children: [
              const Text('Scale', style: TextStyle(color: Colors.white70, fontSize: 12)),
              Expanded(
                child: Slider(
                  value: active.scale,
                  min: 0.4,
                  max: 2.5,
                  activeColor: const Color(0xFF00E5FF),
                  inactiveColor: Colors.white24,
                  onChanged: (val) => _updateActiveElement((e) => e.copyWith(scale: val)),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }

  // Tab 4: Branding Sub-Panel
  Widget _buildBrandingSubPanel() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Show Profile Branding Banner',
              style: TextStyle(color: Colors.white, fontSize: 13, fontWeight: FontWeight.bold),
            ),
            Switch(
              value: _showProfileFooter,
              activeThumbColor: const Color(0xFF00E5FF),
              onChanged: (val) {
                _takeSnapshot();
                setState(() => _showProfileFooter = val);
              },
            ),
          ],
        ),
        const Text(
          'Displays your name, verified phone number, and designation at the bottom of the poster.',
          style: TextStyle(color: Colors.white54, fontSize: 11),
        ),
      ],
    );
  }

  Widget _buildPillTab({required String title, required bool isSelected, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected ? const Color(0xFF00E5FF) : const Color(0xFF222533),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected ? Colors.black : Colors.white70,
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
          ),
        ),
      ),
    );
  }
}
