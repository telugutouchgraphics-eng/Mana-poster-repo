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

class CanvasTextElement {
  CanvasTextElement({
    required this.id,
    required this.text,
    this.dx = 0.5,
    this.dy = 0.42,
    this.fontSize = 24.0,
    this.textColor = Colors.white,
    this.backgroundColor,
    this.textAlign = TextAlign.center,
    this.fontWeight = FontWeight.bold,
    this.fontStyle = FontStyle.normal,
    this.isUnderline = false,
    this.isUppercase = false,
    this.fontFamily,
    this.hasShadow = true,
  });

  final String id;
  String text;
  double dx; // Relative 0.0 - 1.0 on canvas
  double dy; // Relative 0.0 - 1.0 on canvas
  double fontSize;
  Color textColor;
  Color? backgroundColor;
  TextAlign textAlign;
  FontWeight fontWeight;
  FontStyle fontStyle;
  bool isUnderline;
  bool isUppercase;
  String? fontFamily;
  bool hasShadow;

  CanvasTextElement copyWith({
    String? text,
    double? dx,
    double? dy,
    double? fontSize,
    Color? textColor,
    Color? backgroundColor,
    bool clearBackgroundColor = false,
    TextAlign? textAlign,
    FontWeight? fontWeight,
    FontStyle? fontStyle,
    bool? isUnderline,
    bool? isUppercase,
    String? fontFamily,
    bool? hasShadow,
  }) {
    return CanvasTextElement(
      id: id,
      text: text ?? this.text,
      dx: dx ?? this.dx,
      dy: dy ?? this.dy,
      fontSize: fontSize ?? this.fontSize,
      textColor: textColor ?? this.textColor,
      backgroundColor: clearBackgroundColor ? null : (backgroundColor ?? this.backgroundColor),
      textAlign: textAlign ?? this.textAlign,
      fontWeight: fontWeight ?? this.fontWeight,
      fontStyle: fontStyle ?? this.fontStyle,
      isUnderline: isUnderline ?? this.isUnderline,
      isUppercase: isUppercase ?? this.isUppercase,
      fontFamily: fontFamily ?? this.fontFamily,
      hasShadow: hasShadow ?? this.hasShadow,
    );
  }
}

class CanvasStickerElement {
  CanvasStickerElement({
    required this.id,
    required this.bytes,
    this.dx = 0.5,
    this.dy = 0.5,
    this.size = 110.0,
  });

  final String id;
  final Uint8List bytes;
  double dx;
  double dy;
  double size;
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

  // Canvas elements
  final List<CanvasTextElement> _textElements = <CanvasTextElement>[];
  final List<CanvasStickerElement> _stickers = <CanvasStickerElement>[];
  String? _selectedTextId;
  String? _selectedStickerId;

  // Profile Footer
  bool _showProfileFooter = true;

  // Active Main Tab: 0: Background, 1: Text, 2: Photo, 3: Profile
  int _activeMainTab = 0;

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
    Color(0xFF263238), // Charcoal
  ];

  @override
  void initState() {
    super.initState();
    _initDefaultContent();
    _initBannerAd();
  }

  @override
  void dispose() {
    _bannerAd?.dispose();
    super.dispose();
  }

  void _initDefaultContent() {
    final strings = context.strings;
    final initialText = strings.localized(
      telugu: 'మీ శుభాకాంక్షలు ఇక్కడ వ్రాయండి',
      english: 'Write your wishes here',
      hindi: 'अपनी शुभकामनाएं यहां लिखें',
      tamil: 'உங்கள் வாழ்த்துகளை இங்கே எழுதுங்கள்',
      kannada: 'ನಿಮ್ಮ ಶುಭಾಶಯಗಳನ್ನು ಇಲ್ಲಿ ಬರೆಯಿರಿ',
      malayalam: 'നിങ്ങളുടെ ആശംസകൾ ഇവിടെ എഴുതുക',
      marathi: 'येथे तुमच्या शुभेच्छा लिहा',
      gujarati: 'અહીં તમારી શુભેચ્છાઓ લખો',
      bengali: 'এখানে আপনার শুভেচ্ছা লিখুন',
      punjabi: 'ਇੱਥੇ ਆਪਣੀਆਂ ਸ਼ੁਭਕਾਮਨਾਵਾਂ ਲਿਖੋ',
      odia: 'ଆପଣଙ୍କ ଶୁଭକାମନା ଏଠାରେ ଲେଖନ୍ତୁ',
      assamese: 'আপোনাৰ শুভকামনা ইয়াত লিখক',
      konkani: 'तुमच्यो परबीं हांगा बरयात',
      nepali: 'यहाँ आफ्नो शुभकामना लेख्नुहोस्',
      meitei: 'নহাক্কী য়াইফ-পাউজেল মফমসিদা ইবিয়ু',
      mizo: 'I duhsakna thu hetah ziak rawh',
      kashmiri: 'پھنٛز مبارکباد لکھیو یتین',
      ladakhi: 'ཁྱེད་ཀྱི་བཀྲ་ཤིས་བདེ་ལེགས་འདིར་བྲིས།',
    );

    final element = CanvasTextElement(
      id: 'default_text_1',
      text: initialText,
      dx: 0.5,
      dy: 0.42,
      fontSize: 24.0,
      textColor: Colors.white,
      fontWeight: FontWeight.bold,
      textAlign: TextAlign.center,
      hasShadow: true,
    );
    _textElements.add(element);
    // Don't auto-select initially so user gets a clean view of the canvas
    _selectedTextId = null;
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

  CanvasTextElement? get _activeText {
    if (_selectedTextId == null) return null;
    try {
      return _textElements.firstWhere((e) => e.id == _selectedTextId);
    } catch (_) {
      return null;
    }
  }

  void _updateActiveText(CanvasTextElement Function(CanvasTextElement) update) {
    final active = _activeText;
    if (active == null) return;
    setState(() {
      final index = _textElements.indexWhere((e) => e.id == active.id);
      if (index != -1) {
        _textElements[index] = update(_textElements[index]);
        _hasUnsavedChanges = true;
      }
    });
  }

  void _addNewText() {
    final strings = context.strings;
    final newId = 'text_${DateTime.now().millisecondsSinceEpoch}';
    final newElement = CanvasTextElement(
      id: newId,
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
      dx: 0.5,
      dy: 0.5,
      fontSize: 22.0,
      textColor: Colors.white,
      fontWeight: FontWeight.bold,
      textAlign: TextAlign.center,
      hasShadow: true,
    );
    setState(() {
      _textElements.add(newElement);
      _selectedTextId = newId;
      _selectedStickerId = null;
      _hasUnsavedChanges = true;
    });
  }

  void _deleteActiveText() {
    final active = _activeText;
    if (active == null) return;
    setState(() {
      _textElements.removeWhere((e) => e.id == active.id);
      _selectedTextId = null;
      _hasUnsavedChanges = true;
    });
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

  Future<void> _addPhotoSticker() async {
    try {
      final file = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 90);
      if (file != null) {
        final bytes = await file.readAsBytes();
        final id = 'sticker_${DateTime.now().millisecondsSinceEpoch}';
        setState(() {
          _stickers.add(CanvasStickerElement(id: id, bytes: bytes, dx: 0.5, dy: 0.3));
          _selectedStickerId = id;
          _selectedTextId = null;
          _hasUnsavedChanges = true;
        });
      }
    } catch (_) {}
  }

  void _editTextDialog(CanvasTextElement element) {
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
              telugu: 'టెక్స్ట్ సవరించండి',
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
            style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 18, color: Color(0xFF0F172A)),
          ),
          content: TextField(
            controller: controller,
            maxLines: 4,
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
                  _updateActiveText((t) => t.copyWith(text: newText));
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
      _selectedTextId = null;
      _selectedStickerId = null;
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
      final file = File('${tempDir.path}/custom_poster_${DateTime.now().millisecondsSinceEpoch}.png');
      await file.writeAsBytes(bytes);
      await SharePlus.instance.share(
        ShareParams(
          files: [XFile(file.path)],
          text: 'Created with ${AppPublicInfo.appName}',
        ),
      );
    } catch (_) {}
  }

  void _resetCanvas() {
    final strings = context.strings;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: Text(
          strings.localized(
            telugu: 'రీసెట్ చేయాలా?',
            english: 'Reset Canvas?',
            hindi: 'रीसेट करें?',
            tamil: 'மீட்டமைக்கவா?',
            kannada: 'ಮರುಹೊಂದಿಸುವುದೇ?',
            malayalam: 'റീസെറ്റ് చేయണോ?',
            marathi: 'रीसेट करायचे?',
            gujarati: 'રીસેટ કરવું?',
            bengali: 'রিসেট করবেন?',
            punjabi: 'ਰੀਸੈਟ ਕਰੀਏ?',
            odia: 'ରିସେଟ୍ କରିବେ କି?',
            assamese: 'ৰিচেট কৰিব নেকি?',
            konkani: 'परत सुरवात करची?',
            nepali: 'रिसेट गर्ने?',
            meitei: 'রিসেত তৌগদরা?',
            mizo: 'Reset duh em?',
            kashmiri: 'دوبارہ شروٗع کرُن؟',
            ladakhi: 'ཡང་བསྐྱར་འགོ་འཛུགས་བྱེད་དམ།?',
          ),
          style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
        ),
        content: Text(
          strings.localized(
            telugu: 'మీరు చేసిన మార్పులన్నీ తొలగించబడతాయి.',
            english: 'All current changes will be cleared.',
            hindi: 'सभी वर्तमान परिवर्तन हटा दिए जाएंगे।',
            tamil: 'தற்போதைய அனைத்து மாற்றங்களும் அழிக்கப்படும்.',
            kannada: 'ಪ್ರಸ್ತುತ ಎಲ್ಲಾ ಬದಲಾವಣೆಗಳನ್ನು ತೆರವುಗೊಳಿಸಲಾಗುತ್ತದೆ.',
            malayalam: 'എല്ലാ മാറ്റങ്ങളും നീക്കം చేయപ്പെടും.',
            marathi: 'सर्व बदल काढून टाकले जातील.',
            gujarati: 'તમામ ફેરફારો સાફ થઈ જશે.',
            bengali: 'সমস্ত পরিবর্তন সাফ করা হবে।',
            punjabi: 'ਸਾਰੀਆਂ ਤਬਦੀਲੀਆਂ ਮਿਟਾ ਦਿੱਤੀਆਂ ਜਾਣਗੀਆਂ।',
            odia: 'ସମସ୍ତ ପରିବର୍ତ୍ତନ ହଟାଇ ଦିଆଯିବ।',
            assamese: 'সকলো পৰিৱৰ্তন আঁতৰোৱা হʼব।',
            konkani: 'सगळे बदल काडून उडयतले.',
            nepali: 'सबै परिवर्तनहरू हटाइनेछन्।',
            meitei: 'হোংদোক-হোংজিন খুদিংমক মুত্থৎকনি।',
            mizo: 'Thil danglam zawng zawng paih a ni ang.',
            kashmiri: 'تمام تبدیلیاں ختم گژھن۔',
            ladakhi: 'བཟོ་བཅོས་ཚང་མ་བསུབ་རྒྱུ།',
          ),
          style: const TextStyle(color: Color(0xFF475569)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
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
              backgroundColor: const Color(0xFFDC2626),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            onPressed: () {
              Navigator.of(ctx).pop();
              setState(() {
                _textElements.clear();
                _stickers.clear();
                _customBackgroundBytes = null;
                _backgroundColor = const Color(0xFF1E1B4B);
                _gradientColors = const <Color>[
                  Color(0xFF312E81),
                  Color(0xFF5B21B6),
                  Color(0xFF7C3AED),
                ];
                _hasUnsavedChanges = false;
                _initDefaultContent();
              });
            },
            child: Text(
              strings.localized(
                telugu: 'రీసెట్',
                english: 'Reset',
                hindi: 'रीसेट',
                tamil: 'மீட்டமை',
                kannada: 'ಮರುಹೊಂದಿಸಿ',
                malayalam: 'റീസെറ്റ്',
                marathi: 'रीसेट',
                gujarati: 'રીસેટ',
                bengali: 'রিসেট',
                punjabi: 'ਰੀਸੈਟ',
                odia: 'ରିସେଟ୍',
                assamese: 'ৰিচেট',
                konkani: 'रीसेट',
                nepali: 'रिसेट',
                meitei: 'রিসেত',
                mizo: 'Reset',
                kashmiri: 'ریسیٹ',
                ladakhi: 'ཡང་བསྐྱར།',
              ),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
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
            kashmiri: 'محفوظ نتہ کٔرمژ تبدیلیاں گژھن ضائع।',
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
                malayalam: 'ഉപേക്ഷിക്കുക',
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
    final active = _activeText;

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
              telugu: 'పోస్టర్ డిజైన్',
              english: 'Poster Studio',
              hindi: 'पोस्टर डिजाइन',
              tamil: 'சுவரொட்டி வடிவமைப்பு',
              kannada: 'ಪೋಸ್ಟರ್ ವಿನ್ಯಾಸ',
              malayalam: 'പോസ്റ്റർ ഡിസൈൻ',
              marathi: 'पोस्टर डिझाइन',
              gujarati: 'પોસ્ટર ડિઝાઇન',
              bengali: 'পোস্টার ডিজাইন',
              punjabi: 'ਪੋਸਟਰ ਡਿਜ਼ਾਈਨ',
              odia: 'ପୋଷ୍ଟର ଡିଜାଇନ୍',
              assamese: 'পোষ্টাৰ ডিজাইন',
              konkani: 'पोस्टर डिझाइन',
              nepali: 'पोस्टर डिजाइन',
              meitei: 'পোস্তর দিজাইন',
              mizo: 'Poster Design',
              kashmiri: 'پوسٹر ڈِزائن',
              ladakhi: 'པོ་སི་ཊར་བཟོ་བཀོད།',
            ),
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
              color: Color(0xFF0F172A),
              letterSpacing: -0.2,
            ),
          ),
          actions: [
            // Modern Save Pill Button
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

            // Material 3 3-dots Overflow Menu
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
                  case 'reset':
                    _resetCanvas();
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
                PopupMenuItem(
                  value: 'reset',
                  child: Row(
                    children: [
                      const Icon(Icons.restart_alt_rounded, size: 20, color: Color(0xFFDC2626)),
                      const SizedBox(width: 10),
                      Text(
                        strings.localized(
                          telugu: 'రీసెట్ చేయండి',
                          english: 'Reset Canvas',
                          hindi: 'रीसेट करें',
                          tamil: 'மீட்டமை',
                          kannada: 'ಮರುಹೊಂದಿಸಿ',
                          malayalam: 'റീസെറ്റ്',
                          marathi: 'रीसेट करा',
                          gujarati: 'રીસેટ કરો',
                          bengali: 'রিসেট করুন',
                          punjabi: 'ਰੀਸੈਟ ਕਰੋ',
                          odia: 'ରିସେଟ୍ କରନ୍ତୁ',
                          assamese: 'ৰিচেট কৰক',
                          konkani: 'रीसेट करा',
                          nepali: 'रिसेट गर्नुहोस्',
                          meitei: 'রিসেত তৌবীয়ু',
                          mizo: 'Reset rawh',
                          kashmiri: 'ریسیٹ کٔریو',
                          ladakhi: 'ཡང་བསྐྱར་བཟོས།',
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
            // Canvas Workspace
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  setState(() {
                    _selectedTextId = null;
                    _selectedStickerId = null;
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

            // Material 3 Contextual Bottom Dock
            active != null ? _buildContextualTextInspector(active) : _buildMainCreationDock(),

            // Banner Ad Container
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
                color: Color(0x18000000),
                blurRadius: 22,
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
                // 1. Background Layer
                _buildBackgroundLayer(),

                // 2. Stickers
                for (final sticker in _stickers)
                  _buildStickerItem(sticker, canvasW, canvasH),

                // 3. Texts
                for (final element in _textElements)
                  _buildTextItem(element, canvasH),

                // 4. Profile Footer (if enabled)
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

  Widget _buildStickerItem(CanvasStickerElement sticker, double canvasW, double canvasH) {
    final isSelected = _selectedStickerId == sticker.id && !_isExporting;
    final posX = (sticker.dx * canvasW) - (sticker.size / 2);
    final posY = (sticker.dy * canvasH) - (sticker.size / 2);

    return Positioned(
      left: posX.clamp(0.0, canvasW - sticker.size),
      top: posY.clamp(0.0, canvasH - sticker.size),
      child: GestureDetector(
        onTap: () {
          setState(() {
            _selectedStickerId = sticker.id;
            _selectedTextId = null;
          });
        },
        onPanUpdate: (details) {
          setState(() {
            sticker.dx += details.delta.dx / canvasW;
            sticker.dy += details.delta.dy / canvasH;
            _hasUnsavedChanges = true;
          });
        },
        child: Container(
          width: sticker.size,
          height: sticker.size,
          decoration: BoxDecoration(
            border: isSelected
                ? Border.all(color: const Color(0xFF2563EB), width: 2)
                : null,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Image.memory(sticker.bytes, fit: BoxFit.contain),
        ),
      ),
    );
  }

  Widget _buildTextItem(CanvasTextElement element, double canvasH) {
    final isSelected = _selectedTextId == element.id && !_isExporting;
    final posY = (element.dy * canvasH);
    final textToShow = element.isUppercase ? element.text.toUpperCase() : element.text;

    return Positioned(
      left: 0,
      right: 0,
      top: posY.clamp(12.0, canvasH - 72.0),
      child: Center(
        child: GestureDetector(
          onTap: () {
            setState(() {
              _selectedTextId = element.id;
              _selectedStickerId = null;
            });
          },
          onDoubleTap: () => _editTextDialog(element),
          onPanUpdate: (details) {
            setState(() {
              element.dy += details.delta.dy / canvasH;
              _hasUnsavedChanges = true;
            });
          },
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: EdgeInsets.symmetric(
              horizontal: element.backgroundColor != null ? 14 : 8,
              vertical: element.backgroundColor != null ? 8 : 4,
            ),
            decoration: BoxDecoration(
              color: element.backgroundColor,
              borderRadius: BorderRadius.circular(12),
              border: isSelected
                  ? Border.all(color: const Color(0xFF38BDF8), width: 1.8)
                  : null,
            ),
            child: Text(
              textToShow,
              textAlign: element.textAlign,
              style: TextStyle(
                fontSize: element.fontSize,
                color: element.textColor,
                fontFamily: element.fontFamily,
                fontWeight: element.fontWeight,
                fontStyle: element.fontStyle,
                decoration: element.isUnderline ? TextDecoration.underline : TextDecoration.none,
                decorationColor: element.textColor,
                shadows: element.hasShadow
                    ? const [
                        Shadow(
                          color: Colors.black54,
                          blurRadius: 6,
                          offset: Offset(1.5, 1.5),
                        ),
                      ]
                    : null,
              ),
            ),
          ),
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
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.76),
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
                width: 36,
                height: 36,
                child: Image.file(
                  File(profile.photoPath),
                  fit: BoxFit.cover,
                  errorBuilder: (_, _, _) => const Icon(Icons.person, color: Colors.white70),
                ),
              ),
            )
          else
            Container(
              width: 36,
              height: 36,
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
                    style: const TextStyle(fontSize: 10, color: Colors.white70),
                  ),
              ],
            ),
          ),
          if (hasPhone)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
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

  // View A: Main Creation Dock (When no text element is selected)
  Widget _buildMainCreationDock() {
    final strings = context.strings;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(color: Color(0x0C000000), blurRadius: 16, offset: Offset(0, -3)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          // Clean Material 3 Horizontal Tab Segment Pills
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              children: [
                Expanded(
                  child: _buildMainTabPill(
                    0,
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
                const SizedBox(width: 6),
                Expanded(
                  child: _buildMainTabPill(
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
                const SizedBox(width: 6),
                Expanded(
                  child: _buildMainTabPill(
                    2,
                    Icons.add_photo_alternate_rounded,
                    strings.localized(
                      telugu: 'ఫోటో',
                      english: 'Photo',
                      hindi: 'फ़ोटो',
                      tamil: 'படம்',
                      kannada: 'ಫೋಟೋ',
                      malayalam: 'ഫോട്ടോ',
                      marathi: 'फोटो',
                      gujarati: 'ફોટો',
                      bengali: 'ছবি',
                      punjabi: 'ਫੋਟੋ',
                      odia: 'ଫଟୋ',
                      assamese: 'ফটো',
                      konkani: 'फोटो',
                      nepali: 'फोटो',
                      meitei: 'ফোতো',
                      mizo: 'Thlalak',
                      kashmiri: 'فوٹو',
                      ladakhi: 'འདྲ་པར།',
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: _buildMainTabPill(
                    3,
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

          // Dock Sub-Content
          Container(
            height: 130,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: _buildMainDockContent(),
          ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }

  Widget _buildMainTabPill(int index, IconData icon, String label) {
    final isSelected = _activeMainTab == index;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => setState(() => _activeMainTab = index),
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected ? const Color(0xFFEFF6FF) : const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(16),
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
                size: 19,
                color: isSelected ? const Color(0xFF2563EB) : const Color(0xFF64748B),
              ),
              const SizedBox(height: 2),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 11,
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

  Widget _buildMainDockContent() {
    final strings = context.strings;

    switch (_activeMainTab) {
      case 0:
        // Background Options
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
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  icon: const Icon(Icons.add_photo_alternate_outlined, size: 16, color: Color(0xFF2563EB)),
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
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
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
            // Gradients row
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
            const SizedBox(height: 8),
            // Solid colors row
            SizedBox(
              height: 32,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: editorBackgroundColors.length,
                separatorBuilder: (_, _) => const SizedBox(width: 8),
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
                      width: 32,
                      height: 32,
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

      case 1:
        // Text Tab Options
        return Center(
          child: FilledButton.icon(
            onPressed: _addNewText,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            ),
            icon: const Icon(Icons.add_rounded, size: 20),
            label: Text(
              strings.localized(
                telugu: 'క్రొత్త టెక్స్ట్ జోడించండి',
                english: 'Add New Text',
                hindi: 'नया टेक्स्ट जोड़ें',
                tamil: 'புதிய உரையைச் சேர்க்கவும்',
                kannada: 'ಹೊಸ ಪಠ್ಯವನ್ನು ಸೇರಿಸಿ',
                malayalam: 'പുതിയ വാചകം ചേർക്കുക',
                marathi: 'नवीन मजकूर जोडा',
                gujarati: 'નવું લખાણ ઉમેરો',
                bengali: 'নতুন পাঠ্য যোগ করুন',
                punjabi: 'ਨਵਾਂ ਟੈਕਸਟ ਸ਼ਾਮਲ ਕਰੋ',
                odia: 'ନୂତନ ପାଠ୍ୟ ଯୋଡ଼ନ୍ତୁ',
                assamese: 'নতুন পাঠ্য যোগ কৰক',
                konkani: 'नवो मजकूर जोडा',
                nepali: 'नयाँ पाठ थप्नुहोस्',
                meitei: 'অনৌবা তেক্সত হাপচিনবা',
                mizo: 'Thu thar dah rawh',
                kashmiri: 'نٔو عبارت ترٛاویو',
                ladakhi: 'ཚིག་གསར་པ་སྣོན།',
              ),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
            ),
          ),
        );

      case 2:
        // Photo Tab Options
        return Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FilledButton.icon(
                onPressed: _addPhotoSticker,
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF7C3AED),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                ),
                icon: const Icon(Icons.add_photo_alternate_rounded, size: 20),
                label: Text(
                  strings.localized(
                    telugu: 'గ్యాలరీ నుండి ఫోటో/లోగో ఎంచుకోండి',
                    english: 'Select Photo/Logo from Gallery',
                    hindi: 'गैलरी से फ़ोटो/लोगो चुनें',
                    tamil: 'கேலரியில் இருந்து படம்/லோகோவைத் தேர்ந்தெடுக்கவும்',
                    kannada: 'ಗ್ಯಾಲರಿಯಿಂದ ಫೋಟೋ/ಲೋಗೋ ಆಯ್ಕೆಮಾಡಿ',
                    malayalam: 'ഗാലറിയിൽ നിന്ന് ഫോട്ടോ/ലോഗോ തിരഞ്ഞെടുക്കുക',
                    marathi: 'गॅलरीतून फोटो/लोगो निवडा',
                    gujarati: 'ગેલેરીમાંથી ફોટો/લોગો પસંદ કરો',
                    bengali: 'গ্যালারি থেকে ছবি/লোগো নির্বাচন করুন',
                    punjabi: 'ਗੈਲਰੀ ਤੋਂ ਫੋਟੋ/ਲੋਗੋ ਚੁਣੋ',
                    odia: 'ଗ୍ୟାଲେରୀରୁ ଫଟୋ/ଲୋଗୋ ଚୟନ କରନ୍ତୁ',
                    assamese: 'গেলেৰীৰ পৰা ফটো/লোগো বাছক',
                    konkani: 'गॅलरींतल्यान फोटो/लोगो विण्चात',
                    nepali: 'ग्यालरीबाट फोटो/लोगो चयन गर्नुहोस्',
                    meitei: 'গেলরীদগী ফোতো/লোগো খল্লু',
                    mizo: 'Gallery atangin thlalak/logo thlang rawh',
                    kashmiri: 'گیَلری منٛزٕ فوٹو/لوگو رۆٹو',
                    ladakhi: 'འདྲ་པར་ཁང་ནས་འདྲ་པར/རྟགས་རིས་འདེམས།',
                  ),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                strings.localized(
                  telugu: 'ఫోటోను వేలితో నచ్చిన స్థానానికి జరపవచ్చు',
                  english: 'You can drag the photo to any position',
                  hindi: 'आप फोटो को किसी भी स्थान पर खींच सकते हैं',
                  tamil: 'நீங்கள் புகைப்படத்தை எந்த இடத்திற்கும் இழுக்கலாம்',
                  kannada: 'ನೀವು ಫೋಟೋವನ್ನು ಯಾವುದೇ ಸ್ಥಾನಕ್ಕೆ ಎಳೆಯಬಹುದು',
                  malayalam: 'നിങ്ങൾക്ക് ഫോട്ടോ ഏത് സ്ഥാനത്തേക്കും നീക്കാം',
                  marathi: 'तुम्ही फोटो कोणत्याही स्थानावर ड्रॅग करू शकता',
                  gujarati: 'તમે ફોટાને કોઈપણ જગ્યાએ ખેંચી શકો છો',
                  bengali: 'আপনি ছবিটিকে যে কোনও অবস্থানে টেনে আনতে পারেন',
                  punjabi: 'ਤੁਸੀਂ ਫੋਟੋ ਨੂੰ ਕਿਸੇ ਵੀ ਸਥਿਤੀ ਵਿੱਚ ਖਿੱਚ ਸਕਦੇ ਹੋ',
                  odia: 'ଆପଣ ଫଟୋକୁ ଯେକୌଣସି ସ୍ଥାନକୁ ଟାଣି ପାରିବେ',
                  assamese: 'আপুনি ফটোটো যিকোনো স্থানলৈ টানিব পাৰে',
                  konkani: 'तुम्ही फोटो खंयचेय सुवातेर ओडूंक शकतात',
                  nepali: 'तपाईं फोटोलाई कुनै पनि स्थानमा सार्न सक्नुहुन्छ',
                  meitei: 'নহাক্না ফোতো অসি মফম অমদা চিংশিনবা য়াগনি',
                  mizo: 'Thlalak hi duh tawka hmun dangah i pawt sawn thei',
                  kashmiri: 'تہِ ہیٚکیو فوٹو کُنہِ تہِ جاے کھٔتِتھ کٔرِتھ',
                  ladakhi: 'ཁྱེད་ཀྱིས་འདྲ་པར་གནས་གང་དུའང་འཐེན་ཐུབ།',
                ),
                style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
              ),
            ],
          ),
        );

      case 3:
        // Profile Tab Options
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

  // View B: Contextual Text Inspector (When a text element IS selected)
  Widget _buildContextualTextInspector(CanvasTextElement active) {
    final strings = context.strings;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        boxShadow: [
          BoxShadow(color: Color(0x0C000000), blurRadius: 16, offset: Offset(0, -3)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Row 1: Actions Header (Edit, Align, Bold, Italic, Underline, Delete)
          Row(
            children: [
              FilledButton.tonalIcon(
                onPressed: () => _editTextDialog(active),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFEFF6FF),
                  foregroundColor: const Color(0xFF2563EB),
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                ),
                icon: const Icon(Icons.edit_rounded, size: 16),
                label: Text(
                  strings.localized(
                    telugu: 'మార్చండి',
                    english: 'Edit',
                    hindi: 'बदलें',
                    tamil: 'மாற்று',
                    kannada: 'ಬದಲಾಯಿಸಿ',
                    malayalam: 'മാറ്റുക',
                    marathi: 'बदला',
                    gujarati: 'બદલો',
                    bengali: 'পরিবর্তন',
                    punjabi: 'ਬਦਲੋ',
                    odia: 'ବଦଳାନ୍ତୁ',
                    assamese: 'সলনি কৰক',
                    konkani: 'बदलाત',
                    nepali: 'परिवर्तन गर्नुहोस्',
                    meitei: 'হোংদোকউ',
                    mizo: 'Thlak rawh',
                    kashmiri: 'بدلاویو',
                    ladakhi: 'བསྒྱུར།',
                  ),
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
              const Spacer(),

              // Text Style toggles (B, I, U)
              _buildStyleToggle(
                icon: Icons.format_bold_rounded,
                isActive: active.fontWeight == FontWeight.bold,
                onTap: () {
                  _updateActiveText(
                    (t) => t.copyWith(
                      fontWeight: t.fontWeight == FontWeight.bold ? FontWeight.normal : FontWeight.bold,
                    ),
                  );
                },
              ),
              const SizedBox(width: 4),
              _buildStyleToggle(
                icon: Icons.format_italic_rounded,
                isActive: active.fontStyle == FontStyle.italic,
                onTap: () {
                  _updateActiveText(
                    (t) => t.copyWith(
                      fontStyle: t.fontStyle == FontStyle.italic ? FontStyle.normal : FontStyle.italic,
                    ),
                  );
                },
              ),
              const SizedBox(width: 4),
              _buildStyleToggle(
                icon: Icons.format_underlined_rounded,
                isActive: active.isUnderline,
                onTap: () {
                  _updateActiveText((t) => t.copyWith(isUnderline: !t.isUnderline));
                },
              ),
              const SizedBox(width: 8),

              // Alignment
              _buildStyleToggle(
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
                  _updateActiveText((t) => t.copyWith(textAlign: next));
                },
              ),
              const SizedBox(width: 8),

              // Delete text
              IconButton(
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFFFEE2E2),
                  foregroundColor: const Color(0xFFDC2626),
                  padding: const EdgeInsets.all(8),
                ),
                icon: const Icon(Icons.delete_outline_rounded, size: 18),
                onPressed: _deleteActiveText,
              ),
            ],
          ),

          const SizedBox(height: 10),

          // Row 2: Native Fonts Selector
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
                    _updateActiveText((t) => t.copyWith(fontFamily: font['family']));
                  },
                );
              },
            ),
          ),

          const SizedBox(height: 10),

          // Row 3: Font Size Steppers & Color Palette
          Row(
            children: [
              // Size steppers
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                decoration: BoxDecoration(
                  color: const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove, size: 16, color: Color(0xFF334155)),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                      onPressed: () {
                        if (active.fontSize > 12) {
                          _updateActiveText((t) => t.copyWith(fontSize: t.fontSize - 2));
                        }
                      },
                    ),
                    Text(
                      '${active.fontSize.toInt()}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Color(0xFF0F172A)),
                    ),
                    IconButton(
                      icon: const Icon(Icons.add, size: 16, color: Color(0xFF334155)),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 28, minHeight: 28),
                      onPressed: () {
                        if (active.fontSize < 64) {
                          _updateActiveText((t) => t.copyWith(fontSize: t.fontSize + 2));
                        }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),

              // Highlight box toggle
              GestureDetector(
                onTap: () {
                  if (active.backgroundColor == null) {
                    _updateActiveText((t) => t.copyWith(backgroundColor: Colors.black.withValues(alpha: 0.65)));
                  } else {
                    _updateActiveText((t) => t.copyWith(clearBackgroundColor: true));
                  }
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: active.backgroundColor != null ? const Color(0xFFEFF6FF) : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(14),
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

              // Color Swatches
              Expanded(
                child: SizedBox(
                  height: 30,
                  child: ListView.separated(
                    scrollDirection: Axis.horizontal,
                    itemCount: _swatchColors.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 6),
                    itemBuilder: (context, index) {
                      final col = _swatchColors[index];
                      final isSelected = active.textColor == col;
                      return GestureDetector(
                        onTap: () {
                          _updateActiveText((t) => t.copyWith(textColor: col));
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
                            boxShadow: const [
                              BoxShadow(color: Color(0x10000000), blurRadius: 3, offset: Offset(0, 1)),
                            ],
                          ),
                          child: isSelected
                              ? Icon(
                                  Icons.check,
                                  size: 15,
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
      ),
    );
  }

  Widget _buildStyleToggle({
    required IconData icon,
    required bool isActive,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.transparent,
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
    );
  }
}
