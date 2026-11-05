import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
    this.dy = 0.5,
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
    this.hasOutline = false,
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
  bool hasOutline;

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
    bool? hasOutline,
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
      hasOutline: hasOutline ?? this.hasOutline,
    );
  }
}

class CanvasStickerElement {
  CanvasStickerElement({
    required this.id,
    required this.bytes,
    this.dx = 0.5,
    this.dy = 0.5,
    this.size = 100.0,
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

  // Aspect ratio
  PosterAspectRatio _aspectRatio = PosterAspectRatio.square;

  // Background state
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

  // Profile Footer badge
  bool _showProfileFooter = true;

  // UI state
  int _activeToolbarTab = 1; // 0: Background, 1: Text, 2: Photo, 3: Profile
  bool _isExporting = false;
  bool _hasUnsavedChanges = false;

  // AdMob Banner
  BannerAd? _bannerAd;
  bool _isBannerLoaded = false;

  // Clean Android native fonts
  static const List<Map<String, String?>> _nativeFonts = [
    {'name': 'Default', 'family': null},
    {'name': 'Sans-Serif', 'family': 'sans-serif'},
    {'name': 'Serif', 'family': 'serif'},
    {'name': 'Monospace', 'family': 'monospace'},
    {'name': 'Casual', 'family': 'casual'},
  ];

  // Curated color swatches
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
    Color(0xFF212121), // Charcoal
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
      fontSize: 26.0,
      textColor: Colors.white,
      fontWeight: FontWeight.bold,
      textAlign: TextAlign.center,
      hasShadow: true,
    );
    _textElements.add(element);
    _selectedTextId = element.id;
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
            if (mounted) {
              setState(() => _isBannerLoaded = true);
            }
          },
          onAdFailedToLoad: (ad, error) {
            ad.dispose();
            _bannerAd = null;
            if (mounted) {
              setState(() => _isBannerLoaded = false);
            }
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
      _activeToolbarTab = 1;
      _hasUnsavedChanges = true;
    });
  }

  void _deleteActiveText() {
    final active = _activeText;
    if (active == null) return;
    setState(() {
      _textElements.removeWhere((e) => e.id == active.id);
      _selectedTextId = _textElements.isNotEmpty ? _textElements.last.id : null;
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
          _activeToolbarTab = 2;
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
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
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
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          content: TextField(
            controller: controller,
            maxLines: 4,
            minLines: 1,
            autofocus: true,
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
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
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
              ),
            ),
            FilledButton(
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
              ),
            ),
          ],
        );
      },
    );
  }

  Future<Uint8List?> _captureCanvas() async {
    // Unselect elements before capturing so boundary boxes don't appear in export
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
      if (mounted) {
        setState(() => _isExporting = false);
      }
    }
  }

  Future<void> _saveToGallery() async {
    final strings = context.strings;
    final bytes = await _captureCanvas();
    if (bytes == null) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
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
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            content: Row(
              children: [
                const Icon(Icons.check_circle_rounded, color: Colors.white, size: 22),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    strings.localized(
                      telugu: 'పోస్టర్ గ్యాలరీలో విజయవంతంగా భద్రపరచబడింది!',
                      english: 'Poster successfully saved to gallery!',
                      hindi: 'पोस्टर सफलतापूर्वक गैलरी में सहेजा गया!',
                      tamil: 'சுவரொட்டி கேலரியில் வெற்றிகரமாக சேமிக்கப்பட்டது!',
                      kannada: 'ಪೋಸ್ಟರ್ ಗ್ಯಾಲರಿಯಲ್ಲಿ ಯಶಸ್ವಿಯಾಗಿ ಉಳಿಸಲಾಗಿದೆ!',
                      malayalam: 'പോസ്റ്റർ വിജയകരമായി ഗാലറിയിൽ സംരക്ഷിച്ചു!',
                      marathi: 'पोस्टर गॅलरीत यशस्वीरित्या जतन केले!',
                      gujarati: 'પોસ્ટર સફળતાપૂર્વક ગેલેરીમાં સાચવવામાં આવ્યું!',
                      bengali: 'পোস্টার সফলভাবে গ্যালারিতে সংরক্ষিত হয়েছে!',
                      punjabi: 'ਪੋਸਟਰ ਗੈਲਰੀ ਵਿੱਚ ਸਫਲਤਾਪੂਰਵਕ ਸੁਰੱਖਿਅਤ ਕੀਤਾ ਗਿਆ!',
                      odia: 'ପୋଷ୍ଟର ସଫଳତାର ସହ ଗ୍ୟାଲେରୀରେ ସଂରକ୍ଷିତ ହେଲା!',
                      assamese: 'পোষ্টাৰ সফলতাৰে গেলেৰীত সংৰক্ষণ হʼল!',
                      konkani: 'पोस्टर गॅलरींत यशस्वीपणान साठयलें!',
                      nepali: 'पोस्टर सफलतापूर्वक ग्यालरीमा बचत गरियो!',
                      meitei: 'পোস্তর গেলরীদা মায়পাক্না কনখ্রে!',
                      mizo: 'Poster chu gallery-ah hlawhtling takin dah a ni!',
                      kashmiri: 'پوسٹر گیَلری منٛز کامیابی سان محفوظ گیُو!',
                      ladakhi: 'པོ་སི་ཊར་འདྲ་པར་ཁང་དུ་ལེགས་པར་ཉར།!',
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
        title: Text(
          strings.localized(
            telugu: 'రీసెట్ చేయాలా?',
            english: 'Reset Canvas?',
            hindi: 'रीसेट करें?',
            tamil: 'மீட்டமைக்கவா?',
            kannada: 'ಮರುಹೊಂದಿಸುವುದೇ?',
            malayalam: 'റീസെറ്റ് ചെയ്യണോ?',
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
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(
          strings.localized(
            telugu: 'మీరు చేసిన మార్పులన్నీ తొలగించబడతాయి.',
            english: 'All current changes will be cleared.',
            hindi: 'सभी वर्तमान परिवर्तन हटा दिए जाएंगे।',
            tamil: 'தற்போதைய அனைத்து மாற்றங்களும் அழிக்கப்படும்.',
            kannada: 'ಪ್ರಸ್ತುತ ಎಲ್ಲಾ ಬದಲಾವಣೆಗಳನ್ನು ತೆರವುಗೊಳಿಸಲಾಗುತ್ತದೆ.',
            malayalam: 'ಎಲ್ಲಾ മാറ്റങ്ങളും നീക്കം ചെയ്യപ്പെടും.',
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
                nepali: 'రद्द गर्नुहोस्',
                meitei: 'তৌদবা',
                mizo: 'Tihtawp',
                kashmiri: 'منسوخ',
                ladakhi: 'ཕྱིར་འཐེན།',
              ),
            ),
          ),
          FilledButton(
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
          style: const TextStyle(fontWeight: FontWeight.bold),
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
            ),
          ),
          FilledButton(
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
        backgroundColor: const Color(0xFF0F172A),
        appBar: AppBar(
          backgroundColor: const Color(0xFF1E293B),
          elevation: 2,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
            onPressed: () async {
              if (await _onWillPop()) {
                if (context.mounted) Navigator.of(context).pop();
              }
            },
          ),
          title: Text(
            strings.localized(
              telugu: 'పోస్టర్ స్టూడియో',
              english: 'Poster Studio',
              hindi: 'पोस्टर स्टूडियो',
              tamil: 'சுவரொட்டி ஸ்டுடியோ',
              kannada: 'ಪೋಸ್ಟರ್ ಸ್ಟುಡಿಯೋ',
              malayalam: 'പോസ്റ്റർ സ്റ്റുഡിയോ',
              marathi: 'पोस्टर स्टुडिओ',
              gujarati: 'પોસ્ટર સ્ટુડિયો',
              bengali: 'পোস্টার স্টুডিও',
              punjabi: 'ਪੋਸਟਰ ਸਟੂਡੀਓ',
              odia: 'ପୋଷ୍ଟର ଷ୍ଟୁଡିଓ',
              assamese: 'পোষ্টাৰ ষ্টুডিঅʼ',
              konkani: 'पोस्टर स्टुडियो',
              nepali: 'पोस्टर स्टुडियो',
              meitei: 'পোস্তর স্তুদিও',
              mizo: 'Poster Studio',
              kashmiri: 'پوسٹر سٹوڈیو',
              ladakhi: 'པོ་སི་ཊར་སི་ཊུ་ཌི་ཡོ།',
            ),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          actions: [
            // Aspect ratio toggle (1:1, 4:5, 9:16)
            PopupMenuButton<PosterAspectRatio>(
              icon: const Icon(Icons.aspect_ratio_rounded, color: Colors.white70),
              tooltip: strings.localized(
                telugu: 'సైజు నిష్పత్తి',
                english: 'Aspect Ratio',
                hindi: 'पहलू अनुपात',
                tamil: 'விகிதம்',
                kannada: 'ಅನುಪಾತ',
                malayalam: 'അനുപാതം',
                marathi: 'प्रमाण',
                gujarati: 'ગુણોત્તર',
                bengali: 'অনুপাত',
                punjabi: 'ਅਨੁਪਾਤ',
                odia: 'ଅନୁପାତ',
                assamese: 'অনুপাত',
                konkani: 'प्रमाण',
                nepali: 'अनुपात',
                meitei: 'অনুপাত',
                mizo: 'Ratio',
                kashmiri: 'تناسب',
                ladakhi: 'ཚད།',
              ),
              onSelected: (ratio) => setState(() => _aspectRatio = ratio),
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: PosterAspectRatio.square,
                  child: Text('1:1 Square (WhatsApp / Insta)'),
                ),
                const PopupMenuItem(
                  value: PosterAspectRatio.portrait,
                  child: Text('4:5 Portrait (Post)'),
                ),
                const PopupMenuItem(
                  value: PosterAspectRatio.story,
                  child: Text('9:16 Story / Status'),
                ),
              ],
            ),
            IconButton(
              icon: const Icon(Icons.restart_alt_rounded, color: Colors.white70),
              tooltip: strings.localized(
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
              onPressed: _resetCanvas,
            ),
            IconButton(
              icon: const Icon(Icons.share_rounded, color: Colors.white),
              tooltip: strings.localized(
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
              onPressed: _isExporting ? null : _sharePoster,
            ),
            FilledButton.icon(
              onPressed: _isExporting ? null : _saveToGallery,
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF10B981),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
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
            const SizedBox(width: 8),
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
                    padding: const EdgeInsets.all(12),
                    child: _buildCanvasArea(),
                  ),
                ),
              ),
            ),

            // Bottom Editing Dock
            _buildBottomEditingDock(),

            // Banner Ad Container
            if (!widget.isPro && _isBannerLoaded && _bannerAd != null)
              Container(
                width: _bannerAd!.size.width.toDouble(),
                height: _bannerAd!.size.height.toDouble(),
                color: const Color(0xFF0F172A),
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
        double canvasH = maxW; // 1:1 Default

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
            color: Colors.black,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.5),
                blurRadius: 16,
                offset: const Offset(0, 6),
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
            _activeToolbarTab = 2;
          });
        },
        onPanUpdate: (details) {
          setState(() {
            sticker.dx += details.delta.dx / canvasW;
            sticker.dy += details.delta.dy / canvasH;
            _hasUnsavedChanges = true;
          });
        },
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: sticker.size,
              height: sticker.size,
              decoration: BoxDecoration(
                border: isSelected
                    ? Border.all(color: Colors.amberAccent, width: 2)
                    : null,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Image.memory(sticker.bytes, fit: BoxFit.contain),
            ),
            if (isSelected)
              Positioned(
                top: -10,
                right: -10,
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _stickers.removeWhere((s) => s.id == sticker.id);
                      _selectedStickerId = null;
                      _hasUnsavedChanges = true;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: const BoxDecoration(
                      color: Colors.redAccent,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.close, size: 14, color: Colors.white),
                  ),
                ),
              ),
          ],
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
      top: posY.clamp(10.0, canvasH - 70.0),
      child: Center(
        child: GestureDetector(
          onTap: () {
            setState(() {
              _selectedTextId = element.id;
              _selectedStickerId = null;
              _activeToolbarTab = 1;
            });
          },
          onDoubleTap: () => _editTextDialog(element),
          onPanUpdate: (details) {
            setState(() {
              element.dy += details.delta.dy / canvasH;
              _hasUnsavedChanges = true;
            });
          },
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: EdgeInsets.symmetric(
                  horizontal: element.backgroundColor != null ? 14 : 6,
                  vertical: element.backgroundColor != null ? 8 : 4,
                ),
                decoration: BoxDecoration(
                  color: element.backgroundColor,
                  borderRadius: BorderRadius.circular(10),
                  border: isSelected
                      ? Border.all(color: Colors.amberAccent, width: 2)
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
                              color: Colors.black87,
                              blurRadius: 6,
                              offset: Offset(2, 2),
                            ),
                          ]
                        : null,
                  ),
                ),
              ),
              if (isSelected)
                Positioned(
                  top: -12,
                  right: 4,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      GestureDetector(
                        onTap: () => _editTextDialog(element),
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: const BoxDecoration(
                            color: Color(0xFF2563EB),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.edit, size: 14, color: Colors.white),
                        ),
                      ),
                      const SizedBox(width: 6),
                      GestureDetector(
                        onTap: _deleteActiveText,
                        child: Container(
                          padding: const EdgeInsets.all(5),
                          decoration: const BoxDecoration(
                            color: Colors.redAccent,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.delete, size: 14, color: Colors.white),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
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
    final hasName = name.trim().isNotEmpty;
    final hasPhone = phone.trim().isNotEmpty;
    final hasPhoto = profile.photoPath.trim().isNotEmpty;

    return Container(
      width: canvasW,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.72),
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

  Widget _buildBottomEditingDock() {
    final strings = context.strings;

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF1E293B),
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        boxShadow: [
          BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, -3)),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Sub-Panel based on active tab
          Container(
            height: 145,
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
            child: _buildActiveTabContent(),
          ),

          const Divider(height: 1, color: Colors.white12),

          // Main Tabs Bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildTabButton(
                0,
                Icons.palette_outlined,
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
              _buildTabButton(
                1,
                Icons.text_fields_rounded,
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
              _buildTabButton(
                2,
                Icons.add_photo_alternate_outlined,
                strings.localized(
                  telugu: 'ఫోటో జోడించు',
                  english: 'Add Photo',
                  hindi: 'फ़ोटो जोड़ें',
                  tamil: 'படம் சேர்க்க',
                  kannada: 'ಫೋಟೋ ಸೇರಿಸಿ',
                  malayalam: 'ഫോട്ടോ ചേർക്കുക',
                  marathi: 'फोटो जोडा',
                  gujarati: 'ફોટો ઉમેરો',
                  bengali: 'ছবি যোগ করুন',
                  punjabi: 'ਫੋਟੋ ਸ਼ਾਮਲ ਕਰੋ',
                  odia: 'ଫଟୋ ଯୋଡ଼ନ୍ତୁ',
                  assamese: 'ফটো যোগ কৰক',
                  konkani: 'फोटो जोडा',
                  nepali: 'फोटो थप्नुहोस्',
                  meitei: 'ফোতো হাপচিনবা',
                  mizo: 'Thlalak telh rawh',
                  kashmiri: 'فوٹو ترٛاویو',
                  ladakhi: 'འདྲ་པར་སྣོན།',
                ),
              ),
              _buildTabButton(
                3,
                Icons.badge_outlined,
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
            ],
          ),
          const SizedBox(height: 6),
        ],
      ),
    );
  }

  Widget _buildTabButton(int index, IconData icon, String label) {
    final isSelected = _activeToolbarTab == index;
    return InkWell(
      onTap: () => setState(() => _activeToolbarTab = index),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 22,
              color: isSelected ? const Color(0xFFFFB703) : Colors.white60,
            ),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected ? const Color(0xFFFFB703) : Colors.white60,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActiveTabContent() {
    switch (_activeToolbarTab) {
      case 0:
        return _buildBackgroundTab();
      case 1:
        return _buildTextTab();
      case 2:
        return _buildPhotoTab();
      case 3:
        return _buildProfileTab();
      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildBackgroundTab() {
    final strings = context.strings;
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              OutlinedButton.icon(
                onPressed: _pickBackgroundImage,
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.white,
                  side: const BorderSide(color: Colors.white30),
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                ),
                icon: const Icon(Icons.photo_library_rounded, size: 16),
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
                  style: const TextStyle(fontSize: 12),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                strings.localized(
                  telugu: 'రంగులు & గ్రేడియంట్స్:',
                  english: 'Colors & Gradients:',
                  hindi: 'रंग और ग्रेडिएंट:',
                  tamil: 'வண்ணங்கள் மற்றும் சாய்வுகள்:',
                  kannada: 'ಬಣ್ಣಗಳು ಮತ್ತು ಗ್ರೇಡಿಯಂಟ್:',
                  malayalam: 'നിറങ്ങളും ഗ്രേഡിയന്റുകളും:',
                  marathi: 'रंग आणि ग्रेडियंट्स:',
                  gujarati: 'રંગો અને ગ્રેડિએન્ટ્સ:',
                  bengali: 'রঙ এবং গ্রেডিয়েন্ট:',
                  punjabi: 'ਰੰਗ ਅਤੇ ਗਰੇਡੀਐਂਟ:',
                  odia: 'ରଙ୍ଗ ଏବଂ ଗ୍ରେଡିଏଣ୍ଟ୍:',
                  assamese: 'ৰং আৰু গ্ৰেডিয়েণ্ট:',
                  konkani: 'रंग आनी ग्रेडियंट्स:',
                  nepali: 'रंग र ग्रेडियन्टहरू:',
                  meitei: 'মচুগী মতৌ:',
                  mizo: 'Rawng leh Gradient:',
                  kashmiri: 'رنگ تہٕ گریڈینٹ:',
                  ladakhi: 'ཚོན་མདོག།:',
                ),
                style: const TextStyle(color: Colors.white70, fontSize: 11),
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
                      border: Border.all(color: Colors.white38, width: 1.5),
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 8),
          SizedBox(
            height: 34,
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
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: col,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white30, width: 1.2),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextTab() {
    final strings = context.strings;
    final active = _activeText;

    if (active == null) {
      return Center(
        child: FilledButton.icon(
          onPressed: _addNewText,
          style: FilledButton.styleFrom(
            backgroundColor: const Color(0xFF3B82F6),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          ),
          icon: const Icon(Icons.add_rounded),
          label: Text(
            strings.localized(
              telugu: 'కొత్త టెక్స్ట్ జోడించండి',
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
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
      );
    }

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Action buttons (Add, Edit, Delete, Align, Bold, Italic)
          Row(
            children: [
              IconButton(
                icon: const Icon(Icons.add_circle_outline, color: Color(0xFF60A5FA), size: 22),
                tooltip: strings.localized(
                  telugu: 'ఇంకో టెక్స్ట్ జోడించు',
                  english: 'Add another text',
                  hindi: 'दूसरा टेक्स्ट जोड़ें',
                  tamil: 'மற்றொரு உரையைச் சேர்க்கவும்',
                  kannada: 'ಮತ್ತೊಂದು ಪಠ್ಯ ಸೇರಿಸಿ',
                  malayalam: 'മറ്റൊരു വാചകം ചേർക്കുക',
                  marathi: 'दुसरा मजकूर जोडा',
                  gujarati: 'બીજું લખાણ ઉમેરો',
                  bengali: 'আরেকটি পাঠ্য যোগ করুন',
                  punjabi: 'ਹੋਰ ਟੈਕਸਟ ਸ਼ਾਮਲ ਕਰੋ',
                  odia: 'ଅନ୍ୟ ଏକ ପାଠ୍ୟ ଯୋଡ଼ନ୍ତୁ',
                  assamese: 'আন এটা পাঠ্য যোগ কৰক',
                  konkani: 'दुसरो मजकूर जोडा',
                  nepali: 'अर्को पाठ थप्नुहोस्',
                  meitei: 'অতোপ্পা তেক্সত হাপচিনবা',
                  mizo: 'Thu dang dah leh rawh',
                  kashmiri: 'بیاکھ عبارت ترٛاویو',
                  ladakhi: 'ཚིག་གཞན་སྣོན།',
                ),
                onPressed: _addNewText,
              ),
              IconButton(
                icon: const Icon(Icons.edit_note_rounded, color: Colors.white, size: 22),
                tooltip: 'Edit text',
                onPressed: () => _editTextDialog(active),
              ),
              // Font styles
              IconButton(
                icon: Icon(
                  Icons.format_bold_rounded,
                  color: active.fontWeight == FontWeight.bold ? const Color(0xFFFFB703) : Colors.white60,
                  size: 20,
                ),
                onPressed: () {
                  _updateActiveText(
                    (t) => t.copyWith(
                      fontWeight: t.fontWeight == FontWeight.bold ? FontWeight.normal : FontWeight.bold,
                    ),
                  );
                },
              ),
              IconButton(
                icon: Icon(
                  Icons.format_italic_rounded,
                  color: active.fontStyle == FontStyle.italic ? const Color(0xFFFFB703) : Colors.white60,
                  size: 20,
                ),
                onPressed: () {
                  _updateActiveText(
                    (t) => t.copyWith(
                      fontStyle: t.fontStyle == FontStyle.italic ? FontStyle.normal : FontStyle.italic,
                    ),
                  );
                },
              ),
              IconButton(
                icon: Icon(
                  Icons.format_underlined_rounded,
                  color: active.isUnderline ? const Color(0xFFFFB703) : Colors.white60,
                  size: 20,
                ),
                onPressed: () {
                  _updateActiveText((t) => t.copyWith(isUnderline: !t.isUnderline));
                },
              ),
              // Alignment
              IconButton(
                icon: Icon(
                  active.textAlign == TextAlign.left
                      ? Icons.format_align_left_rounded
                      : active.textAlign == TextAlign.right
                          ? Icons.format_align_right_rounded
                          : Icons.format_align_center_rounded,
                  color: const Color(0xFFFFB703),
                  size: 20,
                ),
                onPressed: () {
                  TextAlign nextAlign = TextAlign.center;
                  if (active.textAlign == TextAlign.center) {
                    nextAlign = TextAlign.left;
                  } else if (active.textAlign == TextAlign.left) {
                    nextAlign = TextAlign.right;
                  } else {
                    nextAlign = TextAlign.center;
                  }
                  _updateActiveText((t) => t.copyWith(textAlign: nextAlign));
                },
              ),
              // Size steppers
              IconButton(
                icon: const Icon(Icons.text_decrease_rounded, color: Colors.white70, size: 18),
                onPressed: () {
                  if (active.fontSize > 12) {
                    _updateActiveText((t) => t.copyWith(fontSize: t.fontSize - 2));
                  }
                },
              ),
              IconButton(
                icon: const Icon(Icons.text_increase_rounded, color: Colors.white70, size: 20),
                onPressed: () {
                  if (active.fontSize < 64) {
                    _updateActiveText((t) => t.copyWith(fontSize: t.fontSize + 2));
                  }
                },
              ),
            ],
          ),

          // Row 2: Native Fonts Selector
          SizedBox(
            height: 30,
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
                      color: isSelected ? Colors.black : Colors.white,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                  ),
                  selected: isSelected,
                  selectedColor: const Color(0xFFFFB703),
                  backgroundColor: const Color(0xFF334155),
                  onSelected: (_) {
                    _updateActiveText((t) => t.copyWith(fontFamily: font['family']));
                  },
                );
              },
            ),
          ),

          const SizedBox(height: 8),

          // Row 3: Text Color Swatches & Text Background Box
          SizedBox(
            height: 30,
            child: Row(
              children: [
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
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: active.backgroundColor != null ? const Color(0xFFE11D48) : Colors.white24,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.highlight_rounded, size: 14, color: Colors.white),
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
                          style: const TextStyle(fontSize: 10, color: Colors.white, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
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
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(
                            color: col,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: isSelected ? Colors.amberAccent : Colors.white30,
                              width: isSelected ? 2.5 : 1,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoTab() {
    final strings = context.strings;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FilledButton.icon(
            onPressed: _addPhotoSticker,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF8B5CF6),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            ),
            icon: const Icon(Icons.add_photo_alternate_rounded),
            label: Text(
              strings.localized(
                telugu: 'గ్యాలరీ నుండి ఫోటో/లోగో జోడించండి',
                english: 'Add Photo/Logo from Gallery',
                hindi: 'गैलरी से फ़ोटो/लोगो जोड़ें',
                tamil: 'கேலரியில் இருந்து படம்/லோகோவைச் சேர்க்கவும்',
                kannada: 'ಗ್ಯಾಲರಿಯಿಂದ ಫೋಟೋ/ಲೋಗೋ ಸೇರಿಸಿ',
                malayalam: 'ഗാലറിയിൽ നിന്ന് ഫോട്ടോ/ലോഗോ ചേർക്കുക',
                marathi: 'गॅलरीतून फोटो/लोगो जोडा',
                gujarati: 'ગેલેરીમાંથી ફોટો/લોગો ઉમેરો',
                bengali: 'গ্যালারি থেকে ছবি/লোগো যোগ করুন',
                punjabi: 'ਗੈਲਰੀ ਤੋਂ ਫੋਟੋ/ਲੋਗੋ ਸ਼ਾਮਲ ਕਰੋ',
                odia: 'ଗ୍ୟାଲେରୀରୁ ଫଟୋ/ଲୋଗୋ ଯୋଡ଼ନ୍ତୁ',
                assamese: 'গেলেৰীৰ পৰা ফটো/লোগো যোগ কৰক',
                konkani: 'गॅलरींतल्यान फोटो/लोगो जोडा',
                nepali: 'ग्यालरीबाट फोटो/लोगो थप्नुहोस्',
                meitei: 'গেলরীদগী ফোতো/লোগো হাপচিনবা',
                mizo: 'Gallery atangin thlalak/logo telh rawh',
                kashmiri: 'گیَلری منٛزٕ فوٹو/لوگو ترٛاویو',
                ladakhi: 'འདྲ་པར་ཁང་ནས་འདྲ་པར/རྟགས་རིས་སྣོན།',
              ),
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 8),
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
            style: const TextStyle(fontSize: 11, color: Colors.white60),
          ),
        ],
      ),
    );
  }

  Widget _buildProfileTab() {
    final strings = context.strings;
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFF334155),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.badge_rounded, color: Color(0xFFFFB703), size: 26),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  strings.localized(
                    telugu: 'నా ప్రొఫైల్ వివరాలు చూపించు',
                    english: 'Show My Profile Details',
                    hindi: 'मेरी प्रोफ़ाइल विवरण दिखाएं',
                    tamil: 'எனது சுயவிவர விவரங்களைக் காட்டு',
                    kannada: 'ನನ್ನ ಪ್ರೊಫೈಲ್ ವಿವರಗಳನ್ನು ತೋರಿಸಿ',
                    malayalam: 'എന്റെ പ്രൊഫൈൽ വിവരങ്ങൾ കാണിക്കുക',
                    marathi: 'माझे प्रोफाइल तपशील दाखवा',
                    gujarati: 'મારી પ્રોફાઇલ વિગતો બતાવો',
                    bengali: 'আমার প্রোফাইল বিবরণ দেখান',
                    punjabi: 'ਮੇਰੇ ਪ੍ਰੋਫਾਈਲ ਵੇਰਵੇ ਦਿਖਾਓ',
                    odia: 'ମୋର ପ୍ରୋଫାଇଲ୍ ବିବରଣୀ ଦେଖାନ୍ତୁ',
                    assamese: 'মোৰ প্ৰʼফাইল বিৱৰণ দেখুৱাওক',
                    konkani: 'म्हाका म्हजी प्रोफाइल दाखय',
                    nepali: 'मेरो प्रोफाइल विवरण देखाउनुहोस्',
                    meitei: 'ঐগী প্রোফাইলগী অকুপ্পা ৱারোল উৎপু',
                    mizo: 'Ka profile chipchiar lang rawh',
                    kashmiri: 'میٲنۍ پروفائل تفصیلات ہٲویو',
                    ladakhi: 'ངའི་Profileཞིབ་ཕྲ་སྟོན།',
                  ),
                  style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.white, fontSize: 13),
                ),
                Text(
                  strings.localized(
                    telugu: 'పేరు, ఫోటో, ఫోన్ నంబర్ బ్యాడ్జ్',
                    english: 'Name, photo, and phone badge',
                    hindi: 'नाम, फ़ोटो और फ़ोन बैज',
                    tamil: 'பெயர், படம் மற்றும் தொலைபேசி பேட்ஜ்',
                    kannada: 'ಹೆಸರು, ಫೋಟೋ ಮತ್ತು ಫೋನ್ ಬ್ಯಾಡ್ಜ್',
                    malayalam: 'പേര്, ഫോട്ടോ, ഫോൺ ബാడ్ജ്',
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
                  style: const TextStyle(color: Colors.white60, fontSize: 11),
                ),
              ],
            ),
            const SizedBox(width: 16),
            Switch(
              value: _showProfileFooter,
              activeThumbColor: const Color(0xFFFFB703),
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
  }
}
