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
import 'package:mana_poster/app/localization/app_language.dart';
import 'package:mana_poster/app/services/screen_security_service.dart';
import 'package:mana_poster/features/image_editor/models/background_presets.dart';
import 'package:mana_poster/features/prehome/services/poster_profile_service.dart';

enum PosterAspectRatio { square, portrait, story }

enum ElementType { text, badge, sticker }

// Professional Canvas Element Model
class CanvasElement {
  CanvasElement({
    required this.id,
    required this.type,
    required this.dx,
    required this.dy,
    this.text = '',
    this.fontSize = 22.0,
    this.textColor = Colors.white,
    this.backgroundColor,
    this.letterSpacing = 0.0,
    this.lineHeight = 1.25,
    this.textAlign = TextAlign.center,
    this.fontWeight = FontWeight.bold,
    this.fontStyle = FontStyle.normal,
    this.isUnderline = false,
    this.isUppercase = false,
    this.fontFamily,
    this.hasShadow = true,
    this.shadowColor = Colors.black54,
    this.shadowBlur = 6.0,
    this.hasOutline = false,
    this.outlineColor = Colors.black,
    this.outlineWidth = 1.5,
    this.scale = 1.0,
    this.rotation = 0.0,
    this.wrapWidth = 320.0,
    this.icon,
    this.iconColor = Colors.amberAccent,
    this.imageBytes,
    this.badgeLabel = '',
    this.badgeColor = const Color(0xFFE11D48),
    this.isLocked = false,
  });

  final String id;
  final ElementType type;
  double dx; // Canvas relative 0.0 to 1.0 (center)
  double dy; // Canvas relative 0.0 to 1.0 (center)
  String text;
  double fontSize;
  Color textColor;
  Color? backgroundColor;
  double letterSpacing;
  double lineHeight;
  TextAlign textAlign;
  FontWeight fontWeight;
  FontStyle fontStyle;
  bool isUnderline;
  bool isUppercase;
  String? fontFamily;
  bool hasShadow;
  Color shadowColor;
  double shadowBlur;
  bool hasOutline;
  Color outlineColor;
  double outlineWidth;
  double scale;
  double rotation; // Radians
  double wrapWidth;
  IconData? icon;
  Color iconColor;
  Uint8List? imageBytes;
  String badgeLabel;
  Color badgeColor;
  bool isLocked;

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
    bool? isUnderline,
    bool? isUppercase,
    String? fontFamily,
    bool? hasShadow,
    Color? shadowColor,
    double? shadowBlur,
    bool? hasOutline,
    Color? outlineColor,
    double? outlineWidth,
    double? scale,
    double? rotation,
    double? wrapWidth,
    IconData? icon,
    Color? iconColor,
    Uint8List? imageBytes,
    String? badgeLabel,
    Color? badgeColor,
    bool? isLocked,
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
      isUnderline: isUnderline ?? this.isUnderline,
      isUppercase: isUppercase ?? this.isUppercase,
      fontFamily: fontFamily ?? this.fontFamily,
      hasShadow: hasShadow ?? this.hasShadow,
      shadowColor: shadowColor ?? this.shadowColor,
      shadowBlur: shadowBlur ?? this.shadowBlur,
      hasOutline: hasOutline ?? this.hasOutline,
      outlineColor: outlineColor ?? this.outlineColor,
      outlineWidth: outlineWidth ?? this.outlineWidth,
      scale: scale ?? this.scale,
      rotation: rotation ?? this.rotation,
      wrapWidth: wrapWidth ?? this.wrapWidth,
      icon: icon ?? this.icon,
      iconColor: iconColor ?? this.iconColor,
      imageBytes: imageBytes ?? this.imageBytes,
      badgeLabel: badgeLabel ?? this.badgeLabel,
      badgeColor: badgeColor ?? this.badgeColor,
      isLocked: isLocked ?? this.isLocked,
    );
  }
}

// Designer Preset Template Model
class StudioTemplatePreset {
  const StudioTemplatePreset({
    required this.id,
    required this.name,
    required this.category,
    required this.gradientColors,
    required this.elements,
  });

  final String id;
  final String name;
  final String category;
  final List<Color> gradientColors;
  final List<CanvasElement> Function() elements;
}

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

  PosterAspectRatio _aspectRatio = PosterAspectRatio.square;

  // Background
  Color _backgroundColor = const Color(0xFF1E1B4B);
  List<Color>? _gradientColors = const <Color>[
    Color(0xFF312E81),
    Color(0xFF5B21B6),
    Color(0xFF7C3AED),
  ];
  Uint8List? _customBackgroundBytes;

  // Layer Stack of Elements
  final List<CanvasElement> _elements = <CanvasElement>[];
  String? _selectedElementId;

  // Profile Footer
  bool _showProfileFooter = true;

  // Active Bottom Drawer Tab: 0: Templates, 1: Text, 2: Background, 3: Badges, 4: Branding
  int _activeDrawerTab = 0;

  // Smart Snap Crosshairs
  bool _snapX = false;
  bool _snapY = false;

  bool _isExporting = false;
  bool _hasUnsavedChanges = false;

  // AdMob Banner
  BannerAd? _bannerAd;
  bool _isBannerLoaded = false;

  static const List<Map<String, String?>> _nativeFonts = [
    {'name': 'Default', 'family': null},
    {'name': 'Sans-Serif', 'family': 'sans-serif'},
    {'name': 'Serif', 'family': 'serif'},
    {'name': 'Monospace', 'family': 'monospace'},
    {'name': 'Casual', 'family': 'casual'},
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
    Color(0xFF03A9F4), // Light Blue
    Color(0xFF00BCD4), // Cyan
    Color(0xFF009688), // Teal
    Color(0xFF4CAF50), // Green
    Color(0xFF8BC34A), // Light Green
    Color(0xFFCDDC39), // Lime
    Color(0xFFFF5722), // Deep Orange
    Color(0xFF795548), // Brown
    Color(0xFF607D8B), // Blue Grey
    Color(0xFF1E293B), // Dark Slate
  ];

  @override
  void initState() {
    super.initState();
    _loadInitialTemplate();
    _initBannerAd();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  void _loadInitialTemplate() {
    _applyPresetTemplate(_buildFestivalGreetingPreset());
    _hasUnsavedChanges = false;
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
        _hasUnsavedChanges = true;
      }
    });
  }

  // Preset Template 1: Festival & Sacred
  StudioTemplatePreset _buildFestivalGreetingPreset() {
    return StudioTemplatePreset(
      id: 'festival_greeting_1',
      name: 'పండుగ శుభాకాంక్షలు',
      category: 'Festival',
      gradientColors: const <Color>[
        Color(0xFF7F1D1D),
        Color(0xFF991B1B),
        Color(0xFFD97706),
      ],
      elements: () => [
        CanvasElement(
          id: 'badge_top',
          type: ElementType.badge,
          dx: 0.5,
          dy: 0.16,
          badgeLabel: '★ పవిత్ర పర్వదినం ★',
          badgeColor: const Color(0xFFF59E0B),
          textColor: const Color(0xFF78350F),
          fontSize: 12.0,
          fontWeight: FontWeight.w800,
        ),
        CanvasElement(
          id: 'title_1',
          type: ElementType.text,
          dx: 0.5,
          dy: 0.32,
          text: 'శ్రీరామ నవమి\nశుభాకాంక్షలు',
          fontSize: 30.0,
          lineHeight: 1.15,
          letterSpacing: 0.5,
          textColor: const Color(0xFFFFFBEB),
          fontWeight: FontWeight.w900,
          textAlign: TextAlign.center,
          hasShadow: true,
          shadowColor: const Color(0xFF450A0A),
          shadowBlur: 10.0,
        ),
        CanvasElement(
          id: 'sub_1',
          type: ElementType.text,
          dx: 0.5,
          dy: 0.54,
          text: 'మీ కుటుంబానికి ఆయురారోగ్యాలు,\nసుఖసంతోషాలు కలగాలని మనసారా కోరుకుంటూ...',
          fontSize: 14.5,
          lineHeight: 1.35,
          textColor: const Color(0xFFFEF3C7),
          fontWeight: FontWeight.w600,
          textAlign: TextAlign.center,
          hasShadow: true,
          shadowBlur: 5.0,
        ),
      ],
    );
  }

  // Preset Template 2: Business & Promo Offer
  StudioTemplatePreset _buildBusinessOfferPreset() {
    return StudioTemplatePreset(
      id: 'business_offer_2',
      name: 'వ్యాపార ఆఫర్ & ప్రమోషన్',
      category: 'Business',
      gradientColors: const <Color>[
        Color(0xFF0F172A),
        Color(0xFF1E3A8A),
        Color(0xFF0284C7),
      ],
      elements: () => [
        CanvasElement(
          id: 'badge_offer',
          type: ElementType.badge,
          dx: 0.5,
          dy: 0.18,
          badgeLabel: '⚡ SPECIAL DISCOUNT 50% OFF ⚡',
          badgeColor: const Color(0xFFE11D48),
          textColor: Colors.white,
          fontSize: 11.5,
          fontWeight: FontWeight.w800,
        ),
        CanvasElement(
          id: 'title_biz',
          type: ElementType.text,
          dx: 0.5,
          dy: 0.34,
          text: 'భారీ తగ్గింపు సేల్\nఇప్పుడే ప్రారంభం!',
          fontSize: 28.0,
          lineHeight: 1.15,
          textColor: Colors.white,
          fontWeight: FontWeight.w900,
          textAlign: TextAlign.center,
          hasShadow: true,
          shadowColor: Colors.black87,
        ),
        CanvasElement(
          id: 'sub_biz',
          type: ElementType.text,
          dx: 0.5,
          dy: 0.54,
          text: 'మా సరికొత్త కలెక్షన్ పై ప్రత్యేక ఆఫర్లు.\nపరిమిత సమయం మాత్రమే!',
          fontSize: 15.0,
          textColor: const Color(0xFFBAE6FD),
          fontWeight: FontWeight.w600,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  // Preset Template 3: Birthday & Celebration
  StudioTemplatePreset _buildBirthdayPreset() {
    return StudioTemplatePreset(
      id: 'birthday_3',
      name: 'జన్మదిన శుభాకాంక్షలు',
      category: 'Birthday',
      gradientColors: const <Color>[
        Color(0xFF312E81),
        Color(0xFF7C3AED),
        Color(0xFFEC4899),
      ],
      elements: () => [
        CanvasElement(
          id: 'badge_bday',
          type: ElementType.badge,
          dx: 0.5,
          dy: 0.16,
          badgeLabel: '🎉 HAPPY BIRTHDAY 🎉',
          badgeColor: const Color(0xFFFBBF24),
          textColor: const Color(0xFF78350F),
          fontSize: 12.0,
          fontWeight: FontWeight.w900,
        ),
        CanvasElement(
          id: 'title_bday',
          type: ElementType.text,
          dx: 0.5,
          dy: 0.34,
          text: 'జన్మదిన వేడుకల\nహృదయపూర్వక శుభాకాంక్షలు!',
          fontSize: 26.0,
          lineHeight: 1.2,
          textColor: Colors.white,
          fontWeight: FontWeight.w900,
          textAlign: TextAlign.center,
          hasShadow: true,
        ),
        CanvasElement(
          id: 'sub_bday',
          type: ElementType.text,
          dx: 0.5,
          dy: 0.54,
          text: 'మీరు మరిన్ని విజయాలు సాధిస్తూ\nనిండు నూరేళ్లు ఆనందంగా జీవించాలి!',
          fontSize: 14.0,
          lineHeight: 1.3,
          textColor: const Color(0xFFFCE7F3),
          fontWeight: FontWeight.w600,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  // Preset Template 4: Daily Quote & Motivation
  StudioTemplatePreset _buildDailyQuotePreset() {
    return StudioTemplatePreset(
      id: 'quote_4',
      name: 'నేటి మంచి మాట & కొటేషన్',
      category: 'Quotes',
      gradientColors: const <Color>[
        Color(0xFF064E3B),
        Color(0xFF047857),
        Color(0xFF10B981),
      ],
      elements: () => [
        CanvasElement(
          id: 'quote_mark',
          type: ElementType.text,
          dx: 0.5,
          dy: 0.18,
          text: '“',
          fontSize: 48.0,
          textColor: const Color(0xFF6EE7B7),
          fontWeight: FontWeight.w900,
          textAlign: TextAlign.center,
        ),
        CanvasElement(
          id: 'title_quote',
          type: ElementType.text,
          dx: 0.5,
          dy: 0.38,
          text: 'విశ్వాసమే మన అతిపెద్ద బలం.\nప్రతిరోజూ కొత్త ఉత్సాహంతో\nముందుకు సాగండి!',
          fontSize: 22.0,
          lineHeight: 1.35,
          letterSpacing: 0.3,
          textColor: Colors.white,
          fontWeight: FontWeight.w800,
          textAlign: TextAlign.center,
          hasShadow: true,
        ),
        CanvasElement(
          id: 'author_tag',
          type: ElementType.badge,
          dx: 0.5,
          dy: 0.58,
          badgeLabel: '— నేటి సుభాషితం',
          badgeColor: const Color(0xFF022C22),
          textColor: const Color(0xFF6EE7B7),
          fontSize: 12.0,
          fontWeight: FontWeight.bold,
        ),
      ],
    );
  }

  void _applyPresetTemplate(StudioTemplatePreset preset) {
    setState(() {
      _customBackgroundBytes = null;
      _gradientColors = preset.gradientColors;
      _elements.clear();
      _elements.addAll(preset.elements());
      _selectedElementId = null;
      _hasUnsavedChanges = true;
    });
  }

  void _addNewText() {
    final strings = context.strings;
    final newId = 'text_${DateTime.now().millisecondsSinceEpoch}';
    final newElement = CanvasElement(
      id: newId,
      type: ElementType.text,
      dx: 0.5,
      dy: 0.45,
      text: strings.localized(
        telugu: 'కొత్త టెక్స్ట్',
        english: 'New Text',
        hindi: 'नया टेक्स्ट',
        tamil: 'புதிய உரை',
        kannada: 'ಹೊಸ ಪಠ್ಯ',
        malayalam: 'പുതിയ വാചകം',
        marathi: 'नवीन मजकूर',
        gujarati: 'નવું ટેક્સ્ટ',
        bengali: 'নতুন পাঠ্য',
        punjabi: 'ਨਵਾਂ ਟੈਕਸਟ',
        odia: 'ନୂଆ ପାଠ୍ୟ',
        assamese: 'নতুন পাঠ্য',
        konkani: 'नवो मजकूर',
        nepali: 'नयाँ पाठ',
        meitei: 'অনৌবা তেক্সত',
        mizo: 'Thu thar',
        kashmiri: 'نٔو عبارت',
        ladakhi: 'ཚིག་གསར་པ།',
      ),
      fontSize: 24.0,
      textColor: Colors.white,
      fontWeight: FontWeight.bold,
      textAlign: TextAlign.center,
      hasShadow: true,
    );
    setState(() {
      _elements.add(newElement);
      _selectedElementId = newId;
      _hasUnsavedChanges = true;
    });
  }

  void _addBadgeSticker(String label, Color color) {
    final newId = 'badge_${DateTime.now().millisecondsSinceEpoch}';
    final newElement = CanvasElement(
      id: newId,
      type: ElementType.badge,
      dx: 0.5,
      dy: 0.5,
      badgeLabel: label,
      badgeColor: color,
      textColor: Colors.white,
      fontSize: 13.0,
      fontWeight: FontWeight.w800,
    );
    setState(() {
      _elements.add(newElement);
      _selectedElementId = newId;
      _hasUnsavedChanges = true;
    });
  }

  Future<void> _addPhotoSticker() async {
    try {
      final file = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 92);
      if (file != null) {
        final bytes = await file.readAsBytes();
        final id = 'photo_${DateTime.now().millisecondsSinceEpoch}';
        setState(() {
          _elements.add(
            CanvasElement(
              id: id,
              type: ElementType.sticker,
              dx: 0.5,
              dy: 0.5,
              imageBytes: bytes,
              scale: 1.0,
            ),
          );
          _selectedElementId = id;
          _hasUnsavedChanges = true;
        });
      }
    } catch (_) {}
  }

  Future<void> _pickBackgroundImage() async {
    try {
      final file = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 95);
      if (file != null) {
        final bytes = await file.readAsBytes();
        setState(() {
          _customBackgroundBytes = bytes;
          _gradientColors = null;
          _hasUnsavedChanges = true;
        });
      }
    } catch (_) {}
  }

  void _deleteActiveElement() {
    final active = _activeElement;
    if (active == null) return;
    setState(() {
      _elements.removeWhere((e) => e.id == active.id);
      _selectedElementId = null;
      _hasUnsavedChanges = true;
    });
  }

  void _duplicateActiveElement() {
    final active = _activeElement;
    if (active == null) return;
    final newId = 'copy_${DateTime.now().millisecondsSinceEpoch}';
    final duplicate = active.copyWith()..dx = (active.dx + 0.05).clamp(0.1, 0.9)..dy = (active.dy + 0.05).clamp(0.1, 0.9);
    setState(() {
      _elements.add(duplicate);
      _selectedElementId = newId;
      _hasUnsavedChanges = true;
    });
  }

  void _bringActiveToFront() {
    final active = _activeElement;
    if (active == null) return;
    setState(() {
      _elements.removeWhere((e) => e.id == active.id);
      _elements.add(active);
      _hasUnsavedChanges = true;
    });
  }

  void _sendActiveToBack() {
    final active = _activeElement;
    if (active == null) return;
    setState(() {
      _elements.removeWhere((e) => e.id == active.id);
      _elements.insert(0, active);
      _hasUnsavedChanges = true;
    });
  }

  void _editTextDialog(CanvasElement element) {
    final strings = context.strings;
    final controller = TextEditingController(text: element.text);

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text(
            strings.localized(
              telugu: 'టెక్స్ట్ ఎడిట్ చేయండి',
              english: 'Edit Text',
              hindi: 'टेक्स्ट संपादित करें',
              tamil: 'உரையைத் திருத்து',
              kannada: 'ಪಠ್ಯವನ್ನು ಸಂಪಾದಿಸಿ',
              malayalam: 'വാചകം എഡിറ്റുചെയ്യുക',
              marathi: 'मजकूर संपादित करा',
              gujarati: 'ટેક્સ્ટ સંપાદિત કરો',
              bengali: 'পাঠ্য সম্পাদনা করুন',
              punjabi: 'ਟੈਕਸਟ ਸੰਪਾਦਿਤ ਕਰੋ',
              odia: 'ପାଠ୍ୟ ସଂପାଦନ କରନ୍ତୁ',
              assamese: 'পাঠ্য সম্পাদনা কৰক',
              konkani: 'मजकूर संपादीत करा',
              nepali: 'पाठ सम्पादन गर्नुहोस्',
              meitei: 'তেক্সত শেমদোক-শেমজিন তৌবা',
              mizo: 'Thu siamthatna',
              kashmiri: 'عبارت ایڈیٹ کٔریو',
              ladakhi: 'ཚིག་བཅོས་པ།',
            ),
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: Color(0xFF0F172A)),
          ),
          content: TextField(
            controller: controller,
            maxLines: 5,
            minLines: 1,
            autofocus: true,
            style: const TextStyle(fontSize: 15, color: Color(0xFF1E293B)),
            decoration: InputDecoration(
              hintText: strings.localized(
                telugu: 'మీ టెక్స్ట్ ఇక్కడ టైప్ చేయండి...',
                english: 'Type your text here...',
                hindi: 'यहाँ अपना टेक्स्ट टाइप करें...',
                tamil: 'உங்கள் உரையை இங்கே தட்டச்சு செய்யவும்...',
                kannada: 'ನಿಮ್ಮ ಪಠ್ಯವನ್ನು ಇಲ್ಲಿ ಟೈಪ್ ಮಾಡಿ...',
                malayalam: 'നിങ്ങളുടെ വാചകം ഇവിടെ ടൈപ്പ് ചെയ്യുക...',
                marathi: 'येथे तुमचा मजकूर टाइप करा...',
                gujarati: 'અહીં તમારું લખાણ લખો...',
                bengali: 'এখানে আপনার পাঠ্য টাইপ করুন...',
                punjabi: 'ਇੱਥੇ ਆਪਣਾ ਟੈਕਸਟ ਲਿਖੋ...',
                odia: 'ଆପଣଙ୍କ ପାଠ୍ୟ ଏଠାରେ ଟାଇପ୍ କରନ୍ତୁ...',
                assamese: 'আপোনাৰ পাঠ্য ইয়াত লিখক...',
                konkani: 'तुमचो मजकूर हांगा टाईप करा...',
                nepali: 'यहाँ आफ्नो पाठ टाइप गर्नुहोस्...',
                meitei: 'নহাক্কী তেক্সত মফমসিদা তাইপ তৌবিয়ু...',
                mizo: 'Hetah i thu ziak rawh...',
                kashmiri: 'پھنٛز عبارت لکھیو یتین...',
                ladakhi: 'ཁྱེད་ཀྱི་ཚིག་འདིར་འབྲིས།...',
              ),
              filled: true,
              fillColor: const Color(0xFFF1F5F9),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(16),
                borderSide: BorderSide.none,
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(
                strings.localized(
                  telugu: 'రద్దు',
                  english: 'Cancel',
                  hindi: 'रद्द करें',
                  tamil: 'ரத்து செய்',
                  kannada: 'ರದ್ದು',
                  malayalam: 'റദ്ദാക്കുക',
                  marathi: 'रद्द करा',
                  gujarati: 'રદ કરો',
                  bengali: 'বাতিল',
                  punjabi: 'ਰੱਦ ਕਰੋ',
                  odia: 'ବାତିଲ୍',
                  assamese: 'বাতিল',
                  konkani: 'रद्द करा',
                  nepali: 'रद्द गर्नुहोस्',
                  meitei: 'তৌদবা',
                  mizo: 'Tihtawp',
                  kashmiri: 'منسوخ',
                  ladakhi: 'ཕྱིར་འཐེན།',
                ),
                style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF64748B)),
              ),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              onPressed: () {
                final newText = controller.text.trim();
                if (newText.isNotEmpty) {
                  _updateActiveElement((t) => t.copyWith(text: newText));
                }
                Navigator.of(dialogContext).pop();
              },
              child: Text(
                strings.localized(
                  telugu: 'సరే',
                  english: 'OK',
                  hindi: 'ठीक',
                  tamil: 'சரி',
                  kannada: 'ಸರಿ',
                  malayalam: 'ശരി',
                  marathi: 'ठीक',
                  gujarati: 'બરાબર',
                  bengali: 'ঠিক আছে',
                  punjabi: 'ਠੀਕ ਹੈ',
                  odia: 'ଠିକ୍ ଅଛି',
                  assamese: 'ঠিক আছে',
                  konkani: 'बरें',
                  nepali: 'हुन्छ',
                  meitei: 'য়ারে',
                  mizo: 'Awle',
                  kashmiri: 'ٹھیک',
                  ladakhi: 'འགྲིགས།',
                ),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<Uint8List?> _captureCanvas() async {
    setState(() {
      _selectedElementId = null;
      _snapX = false;
      _snapY = false;
      _isExporting = true;
    });

    try {
      await ScreenSecurityService.disableSecure();
      await Future<void>.delayed(const Duration(milliseconds: 120));
      final bytes = await _screenshotController.capture(pixelRatio: 2.8);
      return bytes;
    } catch (_) {
      return null;
    } finally {
      await ScreenSecurityService.enableSecure();
      if (mounted) setState(() => _isExporting = false);
    }
  }

  Future<void> _saveToGallery() async {
    final strings = context.strings;
    final bytes = await _captureCanvas();
    if (bytes == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            behavior: SnackBarBehavior.floating,
            content: Text(
              strings.localized(
                telugu: 'సేవ్ చేయడం విఫలమైంది',
                english: 'Failed to save',
                hindi: 'सहेजने में विफल',
                tamil: 'சேமிக்க முடியவில்லை',
                kannada: 'ಉಳಿಸಲು ವಿಫಲವಾಗಿದೆ',
                malayalam: 'സംരക്ഷിക്കാൻ കഴിഞ്ഞില്ല',
                marathi: 'जतन करण्यात अयशस्वी',
                gujarati: 'સાચવવામાં નિષ્ફળ',
                bengali: 'সংরক্ষণ ব্যর্থ হয়েছে',
                punjabi: 'ਸੰਭਾਲਣ ਵਿੱਚ ਅਸਫਲ',
                odia: 'ସଂରକ୍ଷଣ ବିଫଳ ହେଲା',
                assamese: 'সংৰক্ষণ বিফল হʼল',
                konkani: 'सांभाळूंक अपेस',
                nepali: 'बचत गर्न असफल',
                meitei: 'কনবা ঙমদ্রে',
                mizo: 'Dahtha theih loh',
                kashmiri: 'محفوظ گژھنس منٛز ناکام',
                ladakhi: 'ཉར་མ་ཐུབ།',
              ),
            ),
          ),
        );
      }
      return;
    }

    try {
      final name = 'mana_poster_${DateTime.now().millisecondsSinceEpoch}';
      await ImageGallerySaverPlus.saveImage(bytes, quality: 100, name: name);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF16A34A),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            content: Row(
              children: [
                const Icon(Icons.check_circle_rounded, color: Colors.white, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    strings.localized(
                      telugu: 'పోస్టర్ గ్యాలరీలో భద్రపరచబడింది!',
                      english: 'Poster saved to gallery!',
                      hindi: 'पोस्टर गैलरी में सहेजा गया!',
                      tamil: 'சுவரொட்டி கேலரியில் சேமிக்கப்பட்டது!',
                      kannada: 'ಪೋಸ್ಟರ್ ಗ್ಯಾಲರಿಯಲ್ಲಿ ಉಳಿಸಲಾಗಿದೆ!',
                      malayalam: 'പോസ്റ്റർ ഗാലറിയിൽ സംരക്ഷിച്ചു!',
                      marathi: 'पोस्टर गॅलरीत जतन केले!',
                      gujarati: 'પોસ્ટર ગેલેરીમાં સાચવવામાં આવ્યું!',
                      bengali: 'পোস্টার গ্যালারিতে সংরক্ষিত হয়েছে!',
                      punjabi: 'ਪੋਸਟਰ ਗੈਲਰੀ ਵਿੱਚ ਸੁਰੱਖਿਅਤ ਕੀਤਾ ਗਿਆ!',
                      odia: 'ପୋଷ୍ଟର ଗ୍ୟାଲେରୀରେ ସଂରକ୍ଷିତ ହେଲା!',
                      assamese: 'পোষ্টাৰ গেলেৰীত সংৰক্ষণ হʼল!',
                      konkani: 'पोस्टर गॅलरींत साठयलें!',
                      nepali: 'पोस्टर ग्यालरीमा बचत गरियो!',
                      meitei: 'পোস্তর গেলরীদা কনখ্রে!',
                      mizo: 'Poster chu gallery-ah dah a ni!',
                      kashmiri: 'پوسٹر گیَلری منٛز محفوظ گیُو!',
                      ladakhi: 'པོ་སི་ཊར་འདྲ་པར་ཁང་དུ་ཉར།!',
                    ),
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        );
      }
    } catch (_) {}
  }

  Future<void> _sharePoster() async {
    final bytes = await _captureCanvas();
    if (bytes == null) return;

    try {
      final tempDir = await getTemporaryDirectory();
      final file = File('${tempDir.path}/agency_poster_${DateTime.now().millisecondsSinceEpoch}.png');
      await file.writeAsBytes(bytes);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: 'Created with ${AppPublicInfo.appName}',
        ),
      );
    } catch (_) {}
  }

  Future<bool> _onWillPop() async {
    if (!_hasUnsavedChanges) return true;
    final strings = context.strings;
    final shouldLeave = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          strings.localized(
            telugu: 'వెనుకకు వెళ్లాలా?',
            english: 'Discard Changes?',
            hindi: 'परिवर्तन छोड़ें?',
            tamil: 'மாற்றங்களை நிராகரிக்கவா?',
            kannada: 'ಬದಲಾವಣೆಗಳನ್ನು ತ್ಯಜಿಸುವುದೇ?',
            malayalam: 'മാറ്റങ്ങൾ ഉപേಕ್ಷിക്കണോ?',
            marathi: 'बदल टाकून द्यायचे?',
            gujarati: 'ફેરફારો રદ કરવા?',
            bengali: 'পরিবর্তন বাতিল করবেন?',
            punjabi: 'ਕੀ ਤਬਦੀਲੀਆਂ ਰੱਦ ਕਰੀਏ?',
            odia: 'ପରିବର୍ତ୍ତନ ତ୍ୟାଗ କରିବେ କି?',
            assamese: 'পৰিৱৰ্তন পৰিত্যাগ কৰিব নেকি?',
            konkani: 'बदल सोडचे?',
            nepali: 'परिवर्तनहरू त्याग्ने?',
            meitei: 'হোংদোক-হোংজিন তৌখিবশিং থাদোক্কদরা?',
            mizo: 'I thil siam hi paih i duh em?',
            kashmiri: 'کیا تبدیلیاں ترٛاوُن؟',
            ladakhi: 'བཟོ་བཅོས་རྣམས་འདོར་རམ།?',
          ),
          style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
        ),
        content: Text(
          strings.localized(
            telugu: 'మీరు సేవ్ చేయని మార్పులు కోల్పోతారు.',
            english: 'Unsaved edits will be lost.',
            hindi: 'सहेजे नहीं गए बदलाव खो जाएंगे।',
            tamil: 'சேமிக்கப்படாத மாற்றங்கள் இழக்கப்படும்.',
            kannada: 'ಉಳಿಸದ ಬದಲಾವಣೆಗಳು ನಷ್ಟವಾಗುತ್ತವೆ.',
            malayalam: 'സംരക്ഷിക്കാത്ത മാറ്റങ്ങൾ നഷ്ടപ്പെടും.',
            marathi: 'जतन न केलेले बदल नष्ट होतील.',
            gujarati: 'સાચવેલા ન હોય તેવા ફેરફારો ખોવાઈ જશે.',
            bengali: 'অসংরক্ষিত পরিবর্তনগুলি হারিয়ে যাবে।',
            punjabi: 'ਬਿਨਾਂ ਸੁਰੱਖਿਅਤ ਕੀਤੀਆਂ ਤਬਦੀਲੀਆਂ ਖਤਮ ਹੋ ਜਾਣਗੀਆਂ।',
            odia: 'ଅସଂରକ୍ଷିତ ପରିବର୍ତ୍ତନ ନଷ୍ଟ ହୋଇଯିବ।',
            assamese: 'সংৰক্ষণ নকৰা পৰিৱৰ্তনসমূহ হেৰাই যাব।',
            konkani: 'साठयनाशिल्ले बदल वगळतले.',
            nepali: 'बचत नगरिएका परिवर्तनहरू हराउनेछन्।',
            meitei: 'কনদবা শেমদোকপশিং মাংখিগনি।',
            mizo: 'I save loh chuan a bo ang.',
            kashmiri: 'محفوظ نتہ کٔرمژ تبدیلیاں گژھن ضائع۔',
            ladakhi: 'མ་ཉར་བའི་བཟོ་བཅོས་རྣམས་བརླག་རྒྱུ།',
          ),
          style: const TextStyle(color: Color(0xFF475569)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(
              strings.localized(
                telugu: 'ఉండండి',
                english: 'Stay',
                hindi: 'रुकें',
                tamil: 'இருக்க',
                kannada: 'ಇರಿ',
                malayalam: 'തുടരുക',
                marathi: 'थांबा',
                gujarati: 'રહો',
                bengali: 'থাকুন',
                punjabi: 'ਰਹੋ',
                odia: 'ରୁହନ୍ତୁ',
                assamese: 'থাকক',
                konkani: 'उरात',
                nepali: 'बस्नुहोस्',
                meitei: 'লৈহৌবা',
                mizo: 'Awm rawh',
                kashmiri: 'روزو',
                ladakhi: 'སྡོད།',
              ),
              style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF64748B)),
            ),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFDC2626),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              strings.localized(
                telugu: 'వెళ్ళండి',
                english: 'Discard',
                hindi: 'छोड़ें',
                tamil: 'வெளியேறு',
                kannada: 'ತ್ಯಜಿಸಿ',
                malayalam: 'உപേക്ഷിക്കുക',
                marathi: 'सोडा',
                gujarati: 'છોડો',
                bengali: 'বাতিল',
                punjabi: 'ਛੱਡੋ',
                odia: 'ତ୍ୟାଗ',
                assamese: 'এৰক',
                konkani: 'सोडात',
                nepali: 'त्याग्नुहोस्',
                meitei: 'থাদোকউ',
                mizo: 'Paih rawh',
                kashmiri: 'ترٛاویو',
                ladakhi: 'འདོར།',
              ),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
    return shouldLeave ?? false;
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final active = _activeElement;

    return PopScope(
      canPop: !_hasUnsavedChanges,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final shouldPop = await _onWillPop();
        if (shouldPop && context.mounted) {
          Navigator.of(context).pop();
        }
      },
      child: Scaffold(
        backgroundColor: const Color(0xFFF8FAFC),
        appBar: AppBar(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.transparent,
          elevation: 0,
          shape: const Border(
            bottom: BorderSide(color: Color(0xFFE2E8F0), width: 1),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF0F172A), size: 24),
            onPressed: () async {
              if (await _onWillPop()) {
                if (context.mounted) Navigator.of(context).pop();
              }
            },
          ),
          title: Text(
            strings.localized(
              telugu: 'పోస్టర్ స్టూడియో ప్రో',
              english: 'Poster Studio Pro',
              hindi: 'पोस्टर स्टूडियो प्रो',
              tamil: 'சுவரொட்டி ஸ்டுடியோ புரோ',
              kannada: 'ಪೋಸ್ಟರ್ ಸ್ಟುಡಿಯೋ ಪ್ರೊ',
              malayalam: 'പോസ്റ്റർ സ്റ്റുഡിയോ പ്രോ',
              marathi: 'पोस्टर स्टुडिओ प्रो',
              gujarati: 'પોસ્ટર સ્ટુડિયો પ્રો',
              bengali: 'পোস্টার স্টুডিও প্রো',
              punjabi: 'ਪੋਸਟਰ ਸਟੂਡੀਓ ਪ੍ਰੋ',
              odia: 'ପୋଷ୍ଟର ଷ୍ଟୁଡିଓ ପ୍ରୋ',
              assamese: 'পোষ্টাৰ ষ্টুডিঅʼ প্ৰʼ',
              konkani: 'पोस्टर स्टुडियो प्रो',
              nepali: 'पोस्टर स्टुडियो प्रो',
              meitei: 'পোস্তর স্তুদিও প্রো',
              mizo: 'Poster Studio Pro',
              kashmiri: 'پوسٹر سٹوڈیو پرو',
              ladakhi: 'པོ་སི་ཊར་སི་ཊུ་ཌི་ཡོ་ཕྲོ།',
            ),
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w800,
              color: Color(0xFF0F172A),
              letterSpacing: -0.2,
            ),
          ),
          actions: [
            // Pro Save Pill Button
            FilledButton.icon(
              onPressed: _isExporting ? null : _saveToGallery,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF16A34A),
                foregroundColor: Colors.white,
                elevation: 0,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              ),
              icon: _isExporting
                  ? const SizedBox(
                      width: 14,
                      height: 14,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.download_rounded, size: 18),
              label: Text(
                strings.localized(
                  telugu: 'సేవ్',
                  english: 'Save',
                  hindi: 'सहेजें',
                  tamil: 'சேமி',
                  kannada: 'ಉಳಿಸಿ',
                  malayalam: 'സേവ്',
                  marathi: 'जतन करा',
                  gujarati: 'સાચવો',
                  bengali: 'সংরক্ষণ',
                  punjabi: 'ਸੰਭਾਲੋ',
                  odia: 'ସେଭ୍',
                  assamese: 'সংৰক্ষণ',
                  konkani: 'सांभाळात',
                  nepali: 'बचत',
                  meitei: 'কনবা',
                  mizo: 'Dah tha',
                  kashmiri: 'محفوظ',
                  ladakhi: 'ཉར།',
                ),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ),
            const SizedBox(width: 4),

            // Material 3 Overflow Menu
            PopupMenuButton<String>(
              icon: const Icon(Icons.more_vert_rounded, color: Color(0xFF334155)),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              surfaceTintColor: Colors.transparent,
              color: Colors.white,
              onSelected: (val) {
                switch (val) {
                  case 'aspect_square':
                    setState(() => _aspectRatio = PosterAspectRatio.square);
                    break;
                  case 'aspect_portrait':
                    setState(() => _aspectRatio = PosterAspectRatio.portrait);
                    break;
                  case 'aspect_story':
                    setState(() => _aspectRatio = PosterAspectRatio.story);
                    break;
                  case 'share':
                    _sharePoster();
                    break;
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'aspect_square',
                  child: Row(
                    children: [
                      Icon(Icons.crop_square_rounded, size: 20, color: Color(0xFF475569)),
                      SizedBox(width: 10),
                      Text('1:1 Square (WhatsApp / Insta)'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'aspect_portrait',
                  child: Row(
                    children: [
                      Icon(Icons.crop_portrait_rounded, size: 20, color: Color(0xFF475569)),
                      SizedBox(width: 10),
                      Text('4:5 Portrait (Feed)'),
                    ],
                  ),
                ),
                const PopupMenuItem(
                  value: 'aspect_story',
                  child: Row(
                    children: [
                      Icon(Icons.stay_current_portrait_rounded, size: 20, color: Color(0xFF475569)),
                      SizedBox(width: 10),
                      Text('9:16 Story / Status'),
                    ],
                  ),
                ),
                const PopupMenuDivider(),
                PopupMenuItem(
                  value: 'share',
                  child: Row(
                    children: [
                      const Icon(Icons.share_rounded, size: 20, color: Color(0xFF2563EB)),
                      const SizedBox(width: 10),
                      Text(
                        strings.localized(
                          telugu: 'షేర్ చేయండి',
                          english: 'Share',
                          hindi: 'साझा करें',
                          tamil: 'பகிர்',
                          kannada: 'ಹಂಚಿಕೊಳ್ಳಿ',
                          malayalam: 'പങ്കിടുക',
                          marathi: 'शेअर करा',
                          gujarati: 'શેર કરો',
                          bengali: 'শেয়ার করুন',
                          punjabi: 'ਸਾਂਝਾ ਕਰੋ',
                          odia: 'ସେୟାର କରନ୍ତୁ',
                          assamese: 'শ্বেয়াৰ কৰক',
                          konkani: 'शेअर करा',
                          nepali: 'साझा गर्नुहोस्',
                          meitei: 'শেয়র তৌবীয়ু',
                          mizo: 'Kong then',
                          kashmiri: 'شیر کٔریو',
                          ladakhi: 'བགོ་འགྲེམས།',
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(width: 6),
          ],
        ),
        body: Column(
          children: [
            // Studio Workbench Stage
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  setState(() {
                    _selectedElementId = null;
                    _snapX = false;
                    _snapY = false;
                  });
                },
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    child: _buildCanvasArea(),
                  ),
                ),
              ),
            ),

            // Contextual Inspector vs Bottom Drawer
            active != null ? _buildContextualFloatingToolbar(active) : _buildCorporateBottomDrawer(),

            // AdMob Banner Container
            if (!widget.isPro && _isBannerLoaded && _bannerAd != null)
              Container(
                width: _bannerAd!.size.width.toDouble(),
                height: _bannerAd!.size.height.toDouble(),
                color: Colors.white,
                alignment: Alignment.center,
                child: AdWidget(ad: _bannerAd!),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildCanvasArea() {
    return LayoutBuilder(
      builder: (context, constraints) {
        double maxW = constraints.maxWidth;
        double maxH = constraints.maxHeight;

        double canvasW = maxW;
        double canvasH = maxW;

        if (_aspectRatio == PosterAspectRatio.portrait) {
          canvasH = canvasW * (5.0 / 4.0);
        } else if (_aspectRatio == PosterAspectRatio.story) {
          canvasH = canvasW * (16.0 / 9.0);
        }

        if (canvasH > maxH) {
          canvasH = maxH;
          if (_aspectRatio == PosterAspectRatio.portrait) {
            canvasW = canvasH * (4.0 / 5.0);
          } else if (_aspectRatio == PosterAspectRatio.story) {
            canvasW = canvasH * (9.0 / 16.0);
          } else {
            canvasW = canvasH;
          }
        }

        return Container(
          width: canvasW,
          height: canvasH,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            boxShadow: const [
              BoxShadow(
                color: Color(0x1A000000),
                blurRadius: 24,
                spreadRadius: 1,
                offset: Offset(0, 8),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: Screenshot(
            controller: _screenshotController,
            child: Stack(
              fit: StackFit.expand,
              children: [
                // 1. Background
                _buildBackgroundLayer(),

                // 2. Smart Magnetic Snap Crosshairs
                if (!_isExporting && _snapX)
                  Positioned(
                    top: 0,
                    bottom: 0,
                    left: canvasW / 2 - 0.75,
                    child: Container(width: 1.5, color: const Color(0xFF38BDF8)),
                  ),
                if (!_isExporting && _snapY)
                  Positioned(
                    left: 0,
                    right: 0,
                    top: canvasH / 2 - 0.75,
                    child: Container(height: 1.5, color: const Color(0xFF38BDF8)),
                  ),

                // 3. Dynamic Interactive Elements
                for (final el in _elements)
                  _buildInteractiveElement(el, canvasW, canvasH),

                // 4. Professional Branding Footer
                if (_showProfileFooter)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 0,
                    child: _buildProfileFooterBadge(canvasW),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildBackgroundLayer() {
    if (_customBackgroundBytes != null) {
      return Image.memory(
        _customBackgroundBytes!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
      );
    }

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

  Widget _buildInteractiveElement(CanvasElement el, double canvasW, double canvasH) {
    final isSelected = _selectedElementId == el.id && !_isExporting;
    final posX = (el.dx * canvasW);
    final posY = (el.dy * canvasH);

    return Positioned(
      left: posX,
      top: posY,
      child: FractionalTranslation(
        translation: const Offset(-0.5, -0.5),
        child: GestureDetector(
          onTap: () {
            setState(() {
              _selectedElementId = el.id;
            });
          },
          onDoubleTap: () {
            if (el.type == ElementType.text) {
              _editTextDialog(el);
            }
          },
          onPanUpdate: (details) {
            setState(() {
              final newDx = (el.dx + (details.delta.dx / canvasW)).clamp(0.05, 0.95);
              final newDy = (el.dy + (details.delta.dy / canvasH)).clamp(0.05, 0.95);

              // Smart Magnetic Snap to Center
              if ((newDx - 0.5).abs() < 0.02) {
                el.dx = 0.5;
                _snapX = true;
              } else {
                el.dx = newDx;
                _snapX = false;
              }

              if ((newDy - 0.5).abs() < 0.02) {
                el.dy = 0.5;
                _snapY = true;
              } else {
                el.dy = newDy;
                _snapY = false;
              }

              _hasUnsavedChanges = true;
            });
          },
          onPanEnd: (_) {
            setState(() {
              _snapX = false;
              _snapY = false;
            });
          },
          child: Transform.rotate(
            angle: el.rotation,
            child: Transform.scale(
              scale: el.scale,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    constraints: BoxConstraints(maxWidth: el.wrapWidth),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      border: isSelected
                          ? Border.all(color: const Color(0xFF38BDF8), width: 1.5)
                          : null,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: _renderElementContent(el),
                  ),

                  // Agency Corner Manipulation Handles (Direct Interactive Scaling)
                  if (isSelected) ...[
                    // Bottom-Right Scale Handle
                    Positioned(
                      bottom: -8,
                      right: -8,
                      child: GestureDetector(
                        onPanUpdate: (details) {
                          setState(() {
                            el.scale = (el.scale + (details.delta.dx * 0.01)).clamp(0.5, 3.0);
                            _hasUnsavedChanges = true;
                          });
                        },
                        child: Container(
                          width: 20,
                          height: 20,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(color: const Color(0xFF0284C7), width: 2.5),
                            boxShadow: const [
                              BoxShadow(color: Color(0x30000000), blurRadius: 4, offset: Offset(0, 1)),
                            ],
                          ),
                          child: const Icon(Icons.aspect_ratio_rounded, size: 10, color: Color(0xFF0284C7)),
                        ),
                      ),
                    ),
                    // Top-Right Rotation Handle
                    Positioned(
                      top: -18,
                      right: -18,
                      child: GestureDetector(
                        onPanUpdate: (details) {
                          setState(() {
                            el.rotation += (details.delta.dx * 0.03);
                            // Snap to 0 degrees if close
                            if (el.rotation.abs() < 0.05) el.rotation = 0.0;
                            _hasUnsavedChanges = true;
                          });
                        },
                        child: Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: const Color(0xFF2563EB),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                            boxShadow: const [
                              BoxShadow(color: Color(0x30000000), blurRadius: 4, offset: Offset(0, 1)),
                            ],
                          ),
                          child: const Icon(Icons.rotate_right_rounded, size: 13, color: Colors.white),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _renderElementContent(CanvasElement el) {
    if (el.type == ElementType.badge) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
        decoration: BoxDecoration(
          color: el.badgeColor,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(color: Color(0x20000000), blurRadius: 6, offset: Offset(0, 2)),
          ],
        ),
        child: Text(
          el.badgeLabel,
          style: TextStyle(
            fontSize: el.fontSize,
            color: el.textColor,
            fontWeight: el.fontWeight,
            letterSpacing: 0.5,
          ),
        ),
      );
    }

    if (el.type == ElementType.sticker && el.imageBytes != null) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.memory(
          el.imageBytes!,
          width: 120,
          height: 120,
          fit: BoxFit.contain,
        ),
      );
    }

    // Text Render
    final textToShow = el.isUppercase ? el.text.toUpperCase() : el.text;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: el.backgroundColor != null ? 14 : 0,
        vertical: el.backgroundColor != null ? 6 : 0,
      ),
      decoration: BoxDecoration(
        color: el.backgroundColor,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        textToShow,
        textAlign: el.textAlign,
        style: TextStyle(
          fontSize: el.fontSize,
          color: el.textColor,
          fontFamily: el.fontFamily,
          fontWeight: el.fontWeight,
          fontStyle: el.fontStyle,
          letterSpacing: el.letterSpacing,
          height: el.lineHeight,
          decoration: el.isUnderline ? TextDecoration.underline : TextDecoration.none,
          decorationColor: el.textColor,
          shadows: el.hasShadow
              ? [
                  Shadow(
                    color: el.shadowColor,
                    blurRadius: el.shadowBlur,
                    offset: const Offset(2, 2),
                  ),
                ]
              : null,
        ),
      ),
    );
  }

  Widget _buildProfileFooterBadge(double canvasW) {
    final profile = widget.viewerPosterProfile;
    final name = profile.activeName;
    final phone = profile.activeWhatsappNumber;
    final designation = profile.effectivePersonalDesignation;
    final hasName = name.trim().isNotEmpty && name != PosterProfileService.defaultName;
    final hasPhone = phone.trim().isNotEmpty;
    final hasPhoto = profile.photoPath.trim().isNotEmpty;

    return Container(
      width: canvasW,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.8),
        border: const Border(
          top: BorderSide(color: Color(0xFFFFB703), width: 1.5),
        ),
      ),
      child: Row(
        children: [
          if (hasPhoto)
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: SizedBox(
                width: 38,
                height: 38,
                child: Image.file(
                  File(profile.photoPath),
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const Icon(Icons.person, color: Colors.white70),
                ),
              ),
            )
          else
            Container(
              width: 38,
              height: 38,
              decoration: const BoxDecoration(
                color: Color(0xFFE11D48),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  hasName ? name.characters.first.toUpperCase() : 'M',
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
            ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                if (hasName)
                  Text(
                    name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                if (designation.trim().isNotEmpty)
                  Text(
                    designation,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 10.5, color: Colors.white70),
                  ),
              ],
            ),
          ),
          if (hasPhone)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.phone_rounded, size: 12, color: Color(0xFF4ADE80)),
                  const SizedBox(width: 4),
                  Text(
                    phone,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  // Floating Contextual Inspector (When any Canvas Element IS selected)
  Widget _buildContextualFloatingToolbar(CanvasElement active) {
    final strings = context.strings;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(color: Color(0x0E000000), blurRadius: 18, offset: Offset(0, -4)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Row 1: Direct Actions (Edit, Duplicate, Layer Up/Down, Delete)
          Row(
            children: [
              if (active.type == ElementType.text)
                FilledButton.tonalIcon(
                  onPressed: () => _editTextDialog(active),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFFEFF6FF),
                    foregroundColor: const Color(0xFF2563EB),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                  ),
                  icon: const Icon(Icons.edit_rounded, size: 15),
                  label: Text(
                    strings.localized(
                      telugu: 'ఎడిట్',
                      english: 'Edit',
                      hindi: 'संपादित करें',
                      tamil: 'திருத்து',
                      kannada: 'ಸಂಪಾದಿಸಿ',
                      malayalam: 'എഡിറ്റ്',
                      marathi: 'संपादित करा',
                      gujarati: 'સંપાદિત કરો',
                      bengali: 'সম্পাদনা',
                      punjabi: 'ਸੰਪਾਦਿਤ ਕਰੋ',
                      odia: 'ସଂପାଦନ',
                      assamese: 'সম্পাদনা',
                      konkani: 'संपादीत करा',
                      nepali: 'सम्पादन',
                      meitei: 'শেমদোকউ',
                      mizo: 'Siamtha',
                      kashmiri: 'ایڈیٹ',
                      ladakhi: 'བཅོས།',
                    ),
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                  ),
                ),
              const Spacer(),

              // Duplicate
              _buildTonalToolButton(
                icon: Icons.copy_rounded,
                tooltip: 'Duplicate',
                onTap: _duplicateActiveElement,
              ),
              const SizedBox(width: 6),

              // Bring to Front
              _buildTonalToolButton(
                icon: Icons.flip_to_front_rounded,
                tooltip: 'Bring to Front',
                onTap: _bringActiveToFront,
              ),
              const SizedBox(width: 6),

              // Send to Back
              _buildTonalToolButton(
                icon: Icons.flip_to_back_rounded,
                tooltip: 'Send to Back',
                onTap: _sendActiveToBack,
              ),
              const SizedBox(width: 6),

              // Delete
              IconButton(
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFFFEE2E2),
                  foregroundColor: const Color(0xFFDC2626),
                  padding: const EdgeInsets.all(8),
                ),
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                onPressed: _deleteActiveElement,
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Row 2: Typography / Font options (if text)
          if (active.type == ElementType.text) ...[
            SizedBox(
              height: 32,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _nativeFonts.length,
                separatorBuilder: (_, _) => const SizedBox(width: 6),
                itemBuilder: (context, index) {
                  final font = _nativeFonts[index];
                  final isSelected = active.fontFamily == font['family'];
                  return ChoiceChip(
                    label: Text(
                      font['name']!,
                      style: TextStyle(
                        fontSize: 11,
                        fontFamily: font['family'],
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                        color: isSelected ? const Color(0xFF2563EB) : const Color(0xFF475569),
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: const Color(0xFFEFF6FF),
                    backgroundColor: const Color(0xFFF1F5F9),
                    side: BorderSide(
                      color: isSelected ? const Color(0xFF3B82F6) : const Color(0xFFE2E8F0),
                      width: 1.2,
                    ),
                    onSelected: (_) {
                      _updateActiveElement((t) => t.copyWith(fontFamily: font['family']));
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 10),

            // Typography Controls: Align, Bold, Italic, Capsule, Colors
            Row(
              children: [
                _buildTonalToolButton(
                  icon: Icons.format_bold_rounded,
                  isActive: active.fontWeight == FontWeight.bold,
                  onTap: () {
                    _updateActiveElement(
                      (t) => t.copyWith(
                        fontWeight: t.fontWeight == FontWeight.bold ? FontWeight.normal : FontWeight.bold,
                      ),
                    );
                  },
                ),
                const SizedBox(width: 4),
                _buildTonalToolButton(
                  icon: Icons.format_italic_rounded,
                  isActive: active.fontStyle == FontStyle.italic,
                  onTap: () {
                    _updateActiveElement(
                      (t) => t.copyWith(
                        fontStyle: t.fontStyle == FontStyle.italic ? FontStyle.normal : FontStyle.italic,
                      ),
                    );
                  },
                ),
                const SizedBox(width: 4),
                _buildTonalToolButton(
                  icon: active.textAlign == TextAlign.left
                      ? Icons.format_align_left_rounded
                      : active.textAlign == TextAlign.right
                          ? Icons.format_align_right_rounded
                          : Icons.format_align_center_rounded,
                  isActive: true,
                  onTap: () {
                    TextAlign next = TextAlign.center;
                    if (active.textAlign == TextAlign.center) {
                      next = TextAlign.left;
                    } else if (active.textAlign == TextAlign.left) {
                      next = TextAlign.right;
                    } else {
                      next = TextAlign.center;
                    }
                    _updateActiveElement((t) => t.copyWith(textAlign: next));
                  },
                ),
                const SizedBox(width: 8),

                // Capsule Highlight
                GestureDetector(
                  onTap: () {
                    if (active.backgroundColor == null) {
                      _updateActiveElement((t) => t.copyWith(backgroundColor: Colors.black.withValues(alpha: 0.65)));
                    } else {
                      _updateActiveElement((t) => t.copyWith(clearBackgroundColor: true));
                    }
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                    decoration: BoxDecoration(
                      color: active.backgroundColor != null ? const Color(0xFFEFF6FF) : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: active.backgroundColor != null ? const Color(0xFF3B82F6) : const Color(0xFFE2E8F0),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.highlight_rounded,
                          size: 14,
                          color: active.backgroundColor != null ? const Color(0xFF2563EB) : const Color(0xFF64748B),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          strings.localized(
                            telugu: 'బాక్స్',
                            english: 'Box',
                            hindi: 'बॉक्स',
                            tamil: 'பெட்டி',
                            kannada: 'ಬಾಕ್ಸ್',
                            malayalam: 'ബോക്സ്',
                            marathi: 'बॉक्स',
                            gujarati: 'બોક્સ',
                            bengali: 'বাক্স',
                            punjabi: 'ਬਾਕਸ',
                            odia: 'ବାକ୍ସ',
                            assamese: 'বাকচ',
                            konkani: 'बॉक्स',
                            nepali: 'बक्स',
                            meitei: 'বোক্স',
                            mizo: 'Bawm',
                            kashmiri: 'باکس',
                            ladakhi: 'སྒམ།',
                          ),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: active.backgroundColor != null ? const Color(0xFF2563EB) : const Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                // Color Carousel
                Expanded(
                  child: SizedBox(
                    height: 28,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: _swatchColors.length,
                      separatorBuilder: (_, _) => const SizedBox(width: 6),
                      itemBuilder: (context, index) {
                        final col = _swatchColors[index];
                        final isSelected = active.textColor == col;
                        return GestureDetector(
                          onTap: () {
                            _updateActiveElement((t) => t.copyWith(textColor: col));
                          },
                          child: Container(
                            width: 28,
                            height: 28,
                            decoration: BoxDecoration(
                              color: col,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: isSelected ? const Color(0xFF2563EB) : const Color(0xFFCBD5E1),
                                width: isSelected ? 2.5 : 1,
                              ),
                            ),
                            child: isSelected
                                ? Icon(
                                    Icons.check,
                                    size: 14,
                                    color: col == Colors.white ? Colors.black : Colors.white,
                                  )
                                : null,
                          ),
                        );
                      },
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  // Corporate Bottom Drawer (When NO element is selected)
  Widget _buildCorporateBottomDrawer() {
    final strings = context.strings;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(color: Color(0x0E000000), blurRadius: 18, offset: Offset(0, -4)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          // Clean Segmented Tabs (Templates | Text | Background | Badges | Branding)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Expanded(
                  child: _buildDrawerCategoryPill(
                    0,
                    Icons.dashboard_customize_rounded,
                    strings.localized(
                      telugu: 'టెంప్లేట్లు',
                      english: 'Templates',
                      hindi: 'टेम्प्लेट्स',
                      tamil: 'வார்ப்புருக்கள்',
                      kannada: 'ಟೆಂಪ್ಲೇಟ್‌ಗಳು',
                      malayalam: 'ടെംപ്ലേറ്റുകൾ',
                      marathi: 'टेम्पलेट्स',
                      gujarati: 'ટેમ્પલેટ્સ',
                      bengali: 'টেমপ্লেট',
                      punjabi: 'ਟੈਂਪਲੇਟ',
                      odia: 'ଟେମ୍ପଲେଟ୍',
                      assamese: 'টেমপ্লেটসমূহ',
                      konkani: 'टेम्पलेट्स',
                      nepali: 'टेम्प्लेटहरू',
                      meitei: 'তেম্প্লেতশিং',
                      mizo: 'Templates',
                      kashmiri: 'ٹیمپلیٹس',
                      ladakhi: 'དཔེ་གཞི།',
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: _buildDrawerCategoryPill(
                    1,
                    Icons.title_rounded,
                    strings.localized(
                      telugu: 'టెక్స్ట్',
                      english: 'Text',
                      hindi: 'टेक्स्ट',
                      tamil: 'உரை',
                      kannada: 'ಪಠ್ಯ',
                      malayalam: 'വാചകം',
                      marathi: 'मजकूर',
                      gujarati: 'ટેક્સ્ટ',
                      bengali: 'পাঠ্য',
                      punjabi: 'ਟੈਕਸਟ',
                      odia: 'ପାଠ୍ୟ',
                      assamese: 'পাঠ্য',
                      konkani: 'मजकूर',
                      nepali: 'पाठ',
                      meitei: 'তেক্সত',
                      mizo: 'Thu',
                      kashmiri: 'عبارت',
                      ladakhi: 'ཚིག',
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: _buildDrawerCategoryPill(
                    2,
                    Icons.palette_rounded,
                    strings.localized(
                      telugu: 'బ్యాక్‌గ్రౌండ్',
                      english: 'Background',
                      hindi: 'पृष्ठभूमि',
                      tamil: 'பின்னணி',
                      kannada: 'ಹಿನ್ನೆಲೆ',
                      malayalam: 'പശ്ചാത്തലം',
                      marathi: 'पार्श्वभूमी',
                      gujarati: 'પૃષ્ઠભૂમિ',
                      bengali: 'পটভূমি',
                      punjabi: 'ਪਿਛੋਕੜ',
                      odia: 'ପୃଷ୍ଠଭୂମି',
                      assamese: 'পৃষ্ঠভূমি',
                      konkani: 'फाटभूंय',
                      nepali: 'पृष्ठभूमि',
                      meitei: 'নুংগী মতৌ',
                      mizo: 'Hnunglam',
                      kashmiri: 'پَس منظر',
                      ladakhi: 'རྒྱབ་ལྗོངས།',
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: _buildDrawerCategoryPill(
                    3,
                    Icons.military_tech_rounded,
                    strings.localized(
                      telugu: 'బ్యాడ్జ్‌లు',
                      english: 'Badges',
                      hindi: 'बैज',
                      tamil: 'பேட்ஜ்கள்',
                      kannada: 'ಬ್ಯಾಡ್ಜ್‌ಗಳು',
                      malayalam: 'ബാഡ്ജുകൾ',
                      marathi: 'बॅज',
                      gujarati: 'બેજ',
                      bengali: 'ব্যাজ',
                      punjabi: 'ਬੈਜ',
                      odia: 'ବ୍ୟାଜ୍',
                      assamese: 'বেজসমূহ',
                      konkani: 'बॅज',
                      nepali: 'ब्याजहरू',
                      meitei: 'বেজশিং',
                      mizo: 'Badge-te',
                      kashmiri: 'بیجز',
                      ladakhi: 'རྟགས།',
                    ),
                  ),
                ),
                const SizedBox(width: 5),
                Expanded(
                  child: _buildDrawerCategoryPill(
                    4,
                    Icons.badge_rounded,
                    strings.localized(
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
                      meitei: 'প্রোফাইল',
                      mizo: 'Profile',
                      kashmiri: 'پروفائل',
                      ladakhi: 'Profile',
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Drawer Body Content
          Container(
            height: 125,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: _buildDrawerCategoryContent(),
          ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }

  Widget _buildDrawerCategoryPill(int index, IconData icon, String label) {
    final isSelected = _activeDrawerTab == index;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => setState(() => _activeDrawerTab = index),
        borderRadius: BorderRadius.circular(14),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 7),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFEFF6FF) : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: isSelected ? const Color(0xFF3B82F6) : const Color(0xFFE2E8F0),
              width: 1.2,
            ),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                size: 18,
                color: isSelected ? const Color(0xFF2563EB) : const Color(0xFF64748B),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 10.5,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                  color: isSelected ? const Color(0xFF2563EB) : const Color(0xFF64748B),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDrawerCategoryContent() {
    final strings = context.strings;

    switch (_activeDrawerTab) {
      case 0:
        // Curated Templates Shelf (Instant Professional Posters)
        final templates = [
          _buildFestivalGreetingPreset(),
          _buildBusinessOfferPreset(),
          _buildBirthdayPreset(),
          _buildDailyQuotePreset(),
        ];

        return ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: templates.length,
          separatorBuilder: (_, _) => const SizedBox(width: 10),
          itemBuilder: (context, index) {
            final t = templates[index];
            return GestureDetector(
              onTap: () => _applyPresetTemplate(t),
              child: Container(
                width: 140,
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: t.gradientColors,
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: const [
                    BoxShadow(color: Color(0x18000000), blurRadius: 6, offset: Offset(0, 3)),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                      decoration: BoxDecoration(
                        color: Colors.black.withValues(alpha: 0.35),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        t.category,
                        style: const TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
                      ),
                    ),
                    Text(
                      t.name,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.w900,
                        color: Colors.white,
                        shadows: [Shadow(color: Colors.black54, blurRadius: 4)],
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );

      case 1:
        // Add Text & Photos Shelf
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            FilledButton.icon(
              onPressed: _addNewText,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              icon: const Icon(Icons.add_rounded, size: 20),
              label: Text(
                strings.localized(
                  telugu: 'టెక్స్ట్ జోడించండి',
                  english: 'Add Text',
                  hindi: 'टेक्स्ट जोड़ें',
                  tamil: 'உரை சேர்க்க',
                  kannada: 'ಪಠ್ಯ ಸೇರಿಸಿ',
                  malayalam: 'വാചകം ചേർക്കുക',
                  marathi: 'मजकूर जोडा',
                  gujarati: 'લખાણ ઉમેરો',
                  bengali: 'পাঠ্য যোগ করুন',
                  punjabi: 'ਟੈਕਸਟ ਸ਼ਾਮਲ ਕਰੋ',
                  odia: 'ପାଠ୍ୟ ଯୋଡ଼ନ୍ତୁ',
                  assamese: 'পাঠ্য যোগ কৰক',
                  konkani: 'मजकूर जोडा',
                  nepali: 'पाठ थप्नुहोस्',
                  meitei: 'তেক্সত হাপচিনবা',
                  mizo: 'Thu dah rawh',
                  kashmiri: 'عبارت ترٛاویو',
                  ladakhi: 'ཚིག་སྣོན།',
                ),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ),
            const SizedBox(width: 14),
            OutlinedButton.icon(
              onPressed: _addPhotoSticker,
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF1E293B),
                side: const BorderSide(color: Color(0xFFCBD5E1)),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              ),
              icon: const Icon(Icons.add_photo_alternate_rounded, size: 20, color: Color(0xFF7C3AED)),
              label: Text(
                strings.localized(
                  telugu: 'ఫోటో/లోగో',
                  english: 'Photo/Logo',
                  hindi: 'फ़ोटो/लोगो',
                  tamil: 'படம்/லோகோ',
                  kannada: 'ಫೋಟೋ/ಲೋಗೋ',
                  malayalam: 'ഫോട്ടോ/ലോഗോ',
                  marathi: 'फोटो/लोगो',
                  gujarati: 'ફોટો/લોગો',
                  bengali: 'ছবি/লোগো',
                  punjabi: 'ਫੋਟੋ/ਲੋਗੋ',
                  odia: 'ଫଟୋ/ଲୋଗୋ',
                  assamese: 'ফটো/লোগো',
                  konkani: 'फोटो/लोगो',
                  nepali: 'फोटो/लोगो',
                  meitei: 'ফোতো/লোগো',
                  mizo: 'Thlalak/Logo',
                  kashmiri: 'فوٹو/لوگو',
                  ladakhi: 'འདྲ་པར/རྟགས་རིས།',
                ),
                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
              ),
            ),
          ],
        );

      case 2:
        // Background Palette & Gallery Picker
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                OutlinedButton.icon(
                  onPressed: _pickBackgroundImage,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF1E293B),
                    side: const BorderSide(color: Color(0xFFCBD5E1)),
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.photo_library_outlined, size: 15, color: Color(0xFF2563EB)),
                  label: Text(
                    strings.localized(
                      telugu: 'గ్యాలరీ నుండి',
                      english: 'From Gallery',
                      hindi: 'गैलरी से',
                      tamil: 'கேலரியில் இருந்து',
                      kannada: 'ಗ್ಯಾಲರಿಯಿಂದ',
                      malayalam: 'ഗാലറിയിൽ നിന്ന്',
                      marathi: 'गॅलरीतून',
                      gujarati: 'ગેલેરીમાંથી',
                      bengali: 'গ্যালারি থেকে',
                      punjabi: 'ਗੈਲਰੀ ਤੋਂ',
                      odia: 'ଗ୍ୟାଲେରୀରୁ',
                      assamese: 'গেলেৰীৰ পৰা',
                      konkani: 'गॅलरींतल्यान',
                      nepali: 'ग्यालरीबाट',
                      meitei: 'গেলরীদগী',
                      mizo: 'Gallery atangin',
                      kashmiri: 'گیَلری منٛزٕ',
                      ladakhi: 'འདྲ་པར་ཁང་ནས།',
                    ),
                    style: const TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  strings.localized(
                    telugu: 'గ్రేడియంట్స్ & రంగులు:',
                    english: 'Gradients & Colors:',
                    hindi: 'ग्रेडिएंट और रंग:',
                    tamil: 'சாய்வுகள் மற்றும் வண்ணங்கள்:',
                    kannada: 'ಗ್ರೇಡಿಯಂಟ್ ಮತ್ತು ಬಣ್ಣಗಳು:',
                    malayalam: 'ഗ്രേഡിയന്റുകളും നിറങ്ങളും:',
                    marathi: 'ग्रेडियंट आणि रंग:',
                    gujarati: 'ગ્રેડિએન્ટ અને રંગો:',
                    bengali: 'গ্রেডিয়েন্ট এবং রঙ:',
                    punjabi: 'ਗਰੇਡੀਐਂਟ ਅਤੇ ਰੰਗ:',
                    odia: 'ଗ୍ରେଡିଏଣ୍ଟ୍ ଏବଂ ରଙ୍ଗ:',
                    assamese: 'গ্ৰেডিয়েণ্ট আৰু ৰং:',
                    konkani: 'ग्रेडियंट आनी रंग:',
                    nepali: 'ग्रेडियन्ट र रंगहरू:',
                    meitei: 'গ্রেদিয়েন্ত অমসুং মচু:',
                    mizo: 'Gradient leh rawng:',
                    kashmiri: 'گریڈینٹ تہٕ رنگ:',
                    ladakhi: 'ཚོན་མདོག།:',
                  ),
                  style: const TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                ),
              ],
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 38,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: editorBackgroundGradients.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final grad = editorBackgroundGradients[index];
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _customBackgroundBytes = null;
                        _gradientColors = grad;
                        _hasUnsavedChanges = true;
                      });
                    },
                    child: Container(
                      width: 38,
                      height: 38,
                      decoration: BoxDecoration(
                        gradient: LinearGradient(colors: grad),
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.5),
                        boxShadow: const [
                          BoxShadow(color: Color(0x10000000), blurRadius: 4, offset: Offset(0, 2)),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 30,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: editorBackgroundColors.length,
                separatorBuilder: (_, _) => const SizedBox(width: 6),
                itemBuilder: (context, index) {
                  final col = editorBackgroundColors[index];
                  return GestureDetector(
                    onTap: () {
                      setState(() {
                        _customBackgroundBytes = null;
                        _gradientColors = null;
                        _backgroundColor = col;
                        _hasUnsavedChanges = true;
                      });
                    },
                    child: Container(
                      width: 30,
                      height: 30,
                      decoration: BoxDecoration(
                        color: col,
                        shape: BoxShape.circle,
                        border: Border.all(color: const Color(0xFFE2E8F0), width: 1.2),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );

      case 3:
        // Badges & Ribbons Shelf
        final badges = [
          {'label': '★ ప్రత్యేక శుభాకాంక్షలు ★', 'color': const Color(0xFFF59E0B)},
          {'label': '⚡ SPECIAL OFFER 50% OFF ⚡', 'color': const Color(0xFFE11D48)},
          {'label': '🎉 హృదయపూర్వక అభినందనలు 🎉', 'color': const Color(0xFF8B5CF6)},
          {'label': '✦ GRAND OPENING ✦', 'color': const Color(0xFF0D9488)},
          {'label': '🕉️ ఓం నమో వేంకటేశాయ 🕉️', 'color': const Color(0xFFEA580C)},
          {'label': '✨ BEST WISHES ✨', 'color': const Color(0xFF2563EB)},
        ];

        return ListView.separated(
          scrollDirection: Axis.horizontal,
          itemCount: badges.length,
          separatorBuilder: (_, _) => const SizedBox(width: 8),
          itemBuilder: (context, index) {
            final b = badges[index];
            final label = b['label'] as String;
            final color = b['color'] as Color;
            return Center(
              child: GestureDetector(
                onTap: () => _addBadgeSticker(label, color),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: const [
                      BoxShadow(color: Color(0x18000000), blurRadius: 6, offset: Offset(0, 2)),
                    ],
                  ),
                  child: Text(
                    label,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.white),
                  ),
                ),
              ),
            );
          },
        );

      case 4:
        // Profile Branding Shelf
        return Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.badge_rounded, color: Color(0xFFD97706), size: 24),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      strings.localized(
                        telugu: 'నా ప్రొఫైల్ బ్యాడ్జ్ చూపించు',
                        english: 'Show My Profile Badge',
                        hindi: 'मेरी प्रोफ़ाइल बैज दिखाएं',
                        tamil: 'எனது சுயவிவர பேட்ஜைக் காட்டு',
                        kannada: 'ನನ್ನ ಪ್ರೊಫೈಲ್ ಬ್ಯಾಡ್ಜ್ ತೋರಿಸಿ',
                        malayalam: 'എന്റെ പ്രൊഫൈൽ ബാഡ്ജ് കാണിക്കുക',
                        marathi: 'माझा प्रोफाइल बॅज दाखवा',
                        gujarati: 'મારો પ્રોફાઇલ બેજ બતાવો',
                        bengali: 'আমার প্রোফাইল ব্যাজ দেখান',
                        punjabi: 'ਮੇਰਾ ਪ੍ਰੋਫਾਈਲ ਬੈਜ ਦਿਖਾਓ',
                        odia: 'ମୋର ପ୍ରୋଫାଇଲ୍ ବ୍ୟାଜ୍ ଦେଖାନ୍ତୁ',
                        assamese: 'মোৰ প্ৰʼফাইল বেজ দেখুৱাওক',
                        konkani: 'म्हाका म्हजो प्रोफाइल बॅज दाखय',
                        nepali: 'मेरो प्रोफाइल ब्याज देखाउनुहोस्',
                        meitei: 'ঐগী প্রোফাইলগী বেজ উৎপু',
                        mizo: 'Ka profile badge lang rawh',
                        kashmiri: 'میٲنۍ پروفائل بیج ہٲویو',
                        ladakhi: 'ངའི་Profileརྟགས་སྟོན།',
                      ),
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A), fontSize: 13),
                    ),
                    Text(
                      strings.localized(
                        telugu: 'పేరు, ఫోటో మరియు ఫోన్ నంబర్ బ్యాడ్జ్',
                        english: 'Name, photo, and phone badge',
                        hindi: 'नाम, फ़ोटो और फ़ोन बैज',
                        tamil: 'பெயர், படம் மற்றும் தொலைபேசி பேட்ஜ்',
                        kannada: 'ಹೆಸರು, ಫೋಟೋ ಮತ್ತು ಫೋನ್ ಬ್ಯಾಡ್ಜ್',
                        malayalam: 'പേര്, ഫോട്ടോ, ഫോൺ ബാഡ്ജ്',
                        marathi: 'नाव, फोटो आणि फोन बॅज',
                        gujarati: 'નામ, ફોટો અને ફોન બેજ',
                        bengali: 'নাম, ছবি এবং ফোন ব্যাজ',
                        punjabi: 'ਨਾਮ, ਫੋਟੋ ਅਤੇ ਫ਼ੋਨ ਬੈਜ',
                        odia: 'ନାମ, ଫଟୋ ଏବଂ ଫୋନ୍ ବ୍ୟାଜ୍',
                        assamese: 'নাম, ফটো আৰু ফোন বেজ',
                        konkani: 'नाव, फोटो आनी फोन बॅज',
                        nepali: 'नाम, फोटो र फोन ब्याज',
                        meitei: 'মিং, ফোতো অমসুং ফোন বেজ',
                        mizo: 'Hming, thlalak leh phone badge',
                        kashmiri: 'ناو، فوٹو تہٕ فون بیج',
                        ladakhi: 'མིང༌། འདྲ་པར། ཁ་པར་ཨང་གྲངས།',
                      ),
                      style: const TextStyle(color: Color(0xFF64748B), fontSize: 11),
                    ),
                  ],
                ),
                const SizedBox(width: 14),
                Switch(
                  value: _showProfileFooter,
                  activeTrackColor: const Color(0xFF2563EB),
                  activeThumbColor: Colors.white,
                  onChanged: (val) {
                    setState(() {
                      _showProfileFooter = val;
                      _hasUnsavedChanges = true;
                    });
                  },
                ),
              ],
            ),
          ),
        );

      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildTonalToolButton({
    required IconData icon,
    bool isActive = false,
    String? tooltip,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
      child: Tooltip(
        message: tooltip ?? '',
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: isActive ? const Color(0xFFEFF6FF) : const Color(0xFFF1F5F9),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isActive ? const Color(0xFF3B82F6) : const Color(0xFFE2E8F0),
              ),
            ),
            child: Icon(
              icon,
              size: 17,
              color: isActive ? const Color(0xFF2563EB) : const Color(0xFF64748B),
            ),
          ),
        ),
      ),
    );
  }
}
