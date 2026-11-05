import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';

import 'package:mana_poster/app/localization/app_language.dart';
import 'package:mana_poster/features/prehome/models/vedic_panchangam_data.dart';
import 'package:mana_poster/features/prehome/screens/panchangam_astronomical_translations.dart';
import 'package:mana_poster/features/prehome/screens/panchangam_localization_helper.dart';
import 'package:mana_poster/features/prehome/services/personal_horoscope_service.dart';
import 'package:mana_poster/features/prehome/services/timezone_helper.dart';

/// Privacy-compliant, authentic Vedic Kundali and Personalized Horoscope View
class PersonalHoroscopeViewWidget extends StatefulWidget {
  const PersonalHoroscopeViewWidget({
    super.key,
    required this.targetDate,
    required this.onProfileUpdated,
    this.onDataCalculated,
    this.onShareRequested,
  });

  final DateTime targetDate;
  final VoidCallback onProfileUpdated;
  final void Function(UserBirthProfile? profile, PersonalKundaliData? data)? onDataCalculated;
  final void Function(PersonalKundaliData data, UserBirthProfile? profile)? onShareRequested;

  @override
  State<PersonalHoroscopeViewWidget> createState() => _PersonalHoroscopeViewWidgetState();
}

class _PersonalHoroscopeViewWidgetState extends State<PersonalHoroscopeViewWidget>
    with AppLanguageStateMixin {
  UserBirthProfile? _profile;
  PersonalKundaliData? _kundaliData;
  bool _isLoading = true;
  bool _isEditing = false;

  // Form Controllers
  late DateTime _formDob;
  int _formHour = 6;
  int _formMinute = 30;
  bool _formExactTime = true;
  final TextEditingController _placeController = TextEditingController();
  final TextEditingController _nameController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _formDob = DateTime(1996, 5, 15);
    _loadProfile();
  }

  @override
  void didUpdateWidget(covariant PersonalHoroscopeViewWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.targetDate != widget.targetDate && _profile != null) {
      _calculateData(_profile!);
    }
  }

  @override
  void dispose() {
    _placeController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    setState(() => _isLoading = true);
    final saved = await PersonalHoroscopeService.instance.loadBirthProfile();
    if (mounted) {
      setState(() {
        _profile = saved;
        _isLoading = false;
        if (saved != null) {
          _placeController.text = saved.birthPlaceName;
          _formDob = saved.dateOfBirth;
          _formHour = saved.birthHour;
          _formMinute = saved.birthMinute;
          _formExactTime = saved.hasExactTime;
          _nameController.text = saved.userName;
          _calculateData(saved);
        } else {
          _kundaliData = null;
          widget.onDataCalculated?.call(null, null);
        }
      });
    }
  }

  void _calculateData(UserBirthProfile profile) {
    final data = PersonalHoroscopeService.instance.calculatePersonalHoroscope(
      profile: profile,
      forDate: widget.targetDate,
    );
    setState(() {
      _kundaliData = data;
    });
    widget.onDataCalculated?.call(profile, data);
  }

  Future<void> _pickDob() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _formDob,
      firstDate: DateTime(1920),
      lastDate: DateTime.now(),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFFF59E0B),
              onPrimary: Colors.black,
              surface: Color(0xFF1E293B),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && mounted) {
      setState(() => _formDob = picked);
    }
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _formHour, minute: _formMinute),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: const ColorScheme.dark(
              primary: Color(0xFFF59E0B),
              onPrimary: Colors.black,
              surface: Color(0xFF1E293B),
              onSurface: Colors.white,
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null && mounted) {
      setState(() {
        _formHour = picked.hour;
        _formMinute = picked.minute;
      });
    }
  }

  Future<void> _saveProfile() async {
    final place = _placeController.text.trim();
    if (place.isEmpty) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(PanchangamLocalization.searchCityHint(context))),
        );
      }
      return;
    }

    double lat = 17.3850;
    double lng = 78.4867;
    String ianaTz = 'Asia/Kolkata';

    try {
      final locations = await Geocoding().locationFromAddress(place).timeout(const Duration(seconds: 5));
      if (locations.isNotEmpty) {
        lat = locations.first.latitude;
        lng = locations.first.longitude;
        ianaTz = TimezoneHelper.guessIanaTimezone(lat, lng);
      }
    } catch (_) {}

    final profile = UserBirthProfile(
      dateOfBirth: _formDob,
      birthHour: _formHour,
      birthMinute: _formMinute,
      hasExactTime: _formExactTime,
      birthPlaceName: place,
      latitude: lat,
      longitude: lng,
      ianaTimezone: ianaTz,
      userName: _nameController.text.trim(),
    );

    await PersonalHoroscopeService.instance.saveBirthProfile(profile);
    if (mounted) {
      setState(() {
        _profile = profile;
        _isEditing = false;
        _calculateData(profile);
      });
      widget.onProfileUpdated();
    }
  }

  Future<void> _confirmDeleteData() async {
    final strings = context.strings;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: const Color(0xFF1E293B),
        title: Text(
          strings.localized(
            telugu: 'జన్మ వివరాలను తొలగించాలా?',
            english: 'Delete Birth Details?',
            hindi: 'जन्म विवरण हटाएं?',
            tamil: 'பிறப்பு விவரங்களை நீக்கவா?',
            kannada: 'ಜನ್ಮ ವಿವರಗಳನ್ನು ಅಳಿಸಬೇಕೇ?',
            malayalam: 'ജനന വിവരങ്ങൾ ഇല്ലാതാക്കണോ?',
            marathi: 'जन्म तपशील हटवायचे?',
            gujarati: 'જન્મ વિગતો કાઢી નાખો?',
            bengali: 'জন্ম বিবরণ মুছবেন?',
            punjabi: 'ਜਨਮ ਵੇਰਵੇ ਮਿਟਾਓ?',
            odia: 'ଜନ୍ମ ବିବରଣୀ ବିଲୋପ କରିବେ କି?',
            assamese: 'জন্মৰ বিৱৰণ মচিবনে?',
            konkani: 'जल्म तपशील काडून उडयात?',
            nepali: 'जन्म विवरणहरू मेटाउने?',
            meitei: 'পোকপগী অকুপ্পা মরোল মুথত্থবা?',
            mizo: 'Pian hun hriatpuina te nuaibo dawn em?',
            kashmiri: 'زَمانُک تفصیل حَذف کَرُن؟',
            ladakhi: 'སྐྱེས་ཚེས་གསུབ་རྒྱུ་ཡིན་པས?',
          ),
          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        content: Text(
          strings.localized(
            telugu: 'మీ ఫోన్ నుండి మీ పుట్టిన తేదీ, సమయం వివరాలు పూర్తిగా తొలగించబడతాయి.',
            english: 'Your birth date and time details will be completely removed from your device.',
            hindi: 'आपके जन्म की तारीख और समय का विवरण आपके डिवाइस से पूरी तरह हटा दिया जाएगा।',
            tamil: 'உங்கள் பிறந்த தேதி மற்றும் நேர விவரங்கள் உங்கள் சாதனத்திலிருந்து முழுமையாக அகற்றப்படும்.',
            kannada: 'ನಿಮ್ಮ ಜನ್ಮ ದಿನಾಂಕ ಮತ್ತು ಸಮಯದ ವಿವರಗಳನ್ನು ನಿಮ್ಮ ಸಾಧನದಿಂದ ಸಂಪೂರ್ಣವಾಗಿ ತೆಗೆದುಹಾಕಲಾಗುತ್ತದೆ.',
            malayalam: 'നിങ്ങളുടെ ജനന തീയതിയും സമയവും ഉപകരണത്തിൽ നിന്ന് പൂർണ്ണമായും നീക്കം ചെയ്യപ്പെടും.',
            marathi: 'तुमची जन्मतारीख आणि वेळेचा तपशील तुमच्या डिव्हाइसवरून पूर्णपणे काढून टाकला जाईल.',
            gujarati: 'તમારી જન્મ તારીખ અને સમયની વિગતો તમારા ઉપકરણમાંથી સંપૂર્ણપણે દૂર કરવામાં આવશે.',
            bengali: 'আপনার জন্ম তারিখ ও সময়ের বিবরণ আপনার ডিভাইস থেকে সম্পূর্ণ মুছে ফেলা হবে।',
            punjabi: 'ਤੁਹਾਡੀ ਜਨਮ ਮਿਤੀ ਅਤੇ ਸਮੇਂ ਦੇ ਵੇਰਵੇ ਤੁਹਾਡੀ ਡਿਵਾਈਸ ਤੋਂ ਪੂਰੀ ਤਰ੍ਹਾਂ ਹਟਾ ਦਿੱਤੇ ਜਾਣਗੇ।',
            odia: 'ଆପଣଙ୍କ ଜନ୍ମ ତାରିଖ ଏବଂ ସମୟ ବିବରଣୀ ଆପଣଙ୍କ ଡିଭାଇସରୁ ସମ୍ପୂର୍ଣ୍ଣ ରୂପେ ହଟାଇ ଦିଆଯିବ।',
            assamese: 'আপোনাৰ জন্ম তাৰিখ আৰু সময়ৰ বিৱৰণ সম্পূৰ্ণৰূপে মচি পেলোৱা হ’ব।',
            konkani: 'तुमची जल्म तारीख आनी वेळ उपकरणांतल्यान पुरायपणान काडून उडयतली.',
            nepali: 'तपाईंको जन्म मिति र समय विवरण उपकरणबाट पूर्ण रूपमा हटाइनेछ।',
            meitei: 'নহাক্কী পোকপগী তাং অমসুং মতম অসি নহাক্কী দিভাইসতগী লৌথোক্কনি।',
            mizo: 'I pian ni leh hun hriatpuina chu i khawl ațangin nuaibo vek a ni ang.',
            kashmiri: 'تُہنٛز زامُت تٲریخ تہٕ وَقٕت یِیہِ فون پؠٹھٕ حَذف کَرنہٕ۔',
            ladakhi: 'ཁྱེད་རང་གི་སྐྱེས་ཚེས་དང་དུས་ཚོད་འཕྲུལ་ཆས་ནས་གཏན་དུ་གསུབ་རྒྱུ་ཡིན།',
          ),
          style: const TextStyle(color: Color(0xFF94A3B8)),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(
              strings.localized(
                telugu: 'రద్దు',
                english: 'Cancel',
                hindi: 'रद्द करें',
                tamil: 'ரத்து',
                kannada: 'ರದ್ದು',
                malayalam: 'റദ്ദാക്കുക',
                marathi: 'रद्द करा',
                gujarati: 'રદ કરો',
                bengali: 'বাতিল',
                punjabi: 'ਰੱਦ ਕਰੋ',
                odia: 'ବାତିଲ୍',
                assamese: 'বাতিল কৰক',
                konkani: 'रद्द करात',
                nepali: 'रद्द गर्नुहोस्',
                meitei: 'ত্থোকপা',
                mizo: 'Țhulh',
                kashmiri: 'مَنسوخ',
                ladakhi: 'ཕྱིར་འཐེན',
              ),
              style: const TextStyle(color: Colors.white70),
            ),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.redAccent),
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(
              strings.localized(
                telugu: 'తొలగించు (Delete)',
                english: 'Delete',
                hindi: 'हटाएं',
                tamil: 'நீக்கு',
                kannada: 'ಅಳಿಸಿ',
                malayalam: 'ഇല്ലാതാക്കുക',
                marathi: 'हटवा',
                gujarati: 'કાઢી નાખો',
                bengali: 'মুছুন',
                punjabi: 'ਮਿਟਾਓ',
                odia: 'ବିଲୋପ କରନ୍ତୁ',
                assamese: 'মচি পেলাওক',
                konkani: 'काडून उडयात',
                nepali: 'मेटाउनुहोस्',
                meitei: 'মুথত্থবা',
                mizo: 'Nuaibo',
                kashmiri: 'حَذف کٔرِو',
                ladakhi: 'གསུབས',
              ),
              style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      await PersonalHoroscopeService.instance.deleteBirthProfile();
      if (mounted) {
        setState(() {
          _profile = null;
          _kundaliData = null;
          _isEditing = false;
        });
        widget.onProfileUpdated();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Color(0xFFF59E0B)),
      );
    }

    if (_profile == null || _isEditing) {
      return _buildIntakeForm();
    }

    if (_kundaliData == null) {
      return const SizedBox.shrink();
    }

    return _buildKundaliReportView(_kundaliData!);
  }

  // -------------------------------------------------------------
  // Birth Intake Form
  // -------------------------------------------------------------
  Widget _buildIntakeForm() {
    final strings = context.strings;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.5)),
            ),
            child: Column(
              children: [
                const Icon(Icons.auto_awesome, color: Color(0xFFF59E0B), size: 36),
                const SizedBox(height: 10),
                Text(
                  strings.localized(
                    telugu: 'వ్యక్తిగత జన్మ కుండలి & జాతకం (DOB)',
                    english: 'Personalized Vedic Horoscope (DOB)',
                    hindi: 'व्यक्तिगत जन्म कुंडली और राशिफल',
                    tamil: 'தனிப்பயனாக்கப்பட்ட ஜாதகம்',
                    kannada: 'ವೈಯಕ್ತಿಕ ಜನ್ಮ ಕುಂಡಲಿ ಮತ್ತು ಜಾತಕ',
                    malayalam: 'വ്യക്തിഗത ജാതകം',
                    marathi: 'वैयक्तिक जन्मकुंडली आणि भविष्य',
                    gujarati: 'વ્યક્તિગત જન્મ કુંડળી અને રાશિફળ',
                    bengali: 'ব্যক্তিগত জন্ম কুণ্ডলী ও রাশিফল',
                    punjabi: 'ਨਿੱਜੀ ਜਨਮ ਕੁੰਡਲੀ ਅਤੇ ਰਾਸ਼ੀਫਲ',
                    odia: 'ବ୍ୟକ୍ତିଗତ ଜନ୍ମ କୁଣ୍ଡଳୀ ଓ ରାଶିଫଳ',
                    assamese: 'ব্যক্তিগত জন্ম কুণ্ডলী আৰু ৰাশিফল',
                    konkani: 'खाजगी जल्म कुंडली आनी राशीभविष्य',
                    nepali: 'व्यक्तिगत जन्म कुण्डली र राशिफल',
                    meitei: 'নহাক্কী পোকপগী কুন্দলি অমসুং রাসিফল',
                    mizo: 'Pian hmuna innghat Horoscope',
                    kashmiri: 'پَنُن کُنڈلی تہٕ راشِ پھل',
                    ladakhi: 'ཁྱེད་རང་གི་སྐྱེས་ཚེས་སྐར་རྩིས',
                  ),
                  style: const TextStyle(
                    color: Color(0xFFF59E0B),
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 6),
                Text(
                  strings.localized(
                    telugu: 'మీ ఖచ్చితమైన జన్మ లగ్నం, నక్షత్రం, వింశోత్తరి మహాదశ మరియు నేటి గోచార ఫలితం తెలుసుకోండి.',
                    english: 'Discover your authentic Lagna, Nakshatra, Vimshottari Mahadasha, and daily transits.',
                    hindi: 'अपना सटीक लग्न, नक्षत्र, विंशोत्तरी महादशा और दैनिक गोचर परिणाम जानें।',
                    tamil: 'உங்கள் துல்லியமான லக்னம், நட்சத்திரம் மற்றும் மகாதிசை பலன்களை அறியவும்.',
                    kannada: 'ನಿಮ್ಮ ನಿಖರವಾದ ಲಗ್ನ, ನಕ್ಷತ್ರ ಮತ್ತು ಮಹಾದಶಾ ಫಲಗಳನ್ನು ತಿಳಿಯಿರಿ.',
                    malayalam: 'നിങ്ങളുടെ കൃത്യമായ ലഗ്നം, നക്ഷത്രം, ദശാഫലങ്ങൾ എന്നിവ അറിയുക.',
                    marathi: 'तुमचे अचूक लग्न, नक्षत्र, विंशोत्तरी महादशा आणि गोचर फळ जाणून घ्या.',
                    gujarati: 'તમારું ચોક્કસ લગ્ન, નક્ષત્ર, વિંશોત્તરી મહાદશા અને દૈનિક ગોચર જાણો.',
                    bengali: 'আপনার সঠিক লগ্ন, নক্ষত্র এবং মহাদশা ফলাফল জানুন।',
                    punjabi: 'ਆਪਣਾ ਸਹੀ ਲਗਨ, ਨਕਸ਼ਤਰ ਅਤੇ ਮਹਾਦਸ਼ਾ ਜਾਣੋ।',
                    odia: 'ଆପଣଙ୍କର ସଠିକ୍ ଲଗ୍ନ, ନକ୍ଷତ୍ର ଏବଂ ମହାଦଶା ଫଳାଫଳ ଜାଣନ୍ତୁ।',
                    assamese: 'আপোনাৰ সঠিক লগ্ন, নক্ষত্ৰ আৰু মহাদশ ফল জানক।',
                    konkani: 'तुमचें ल्हान, नक्षत्र आनी महादशा फळ जाणून घेयात.',
                    nepali: 'आफ्नो सटीक लग्न, नक्षत्र र महादशा जान्नुहोस्।',
                    meitei: 'নহাক্কী লগ্ন, থৌবাং অমসুং মহাদসাগী ফল খঙবীয়ু।',
                    mizo: 'I pian hmuna innghat thil awmzia hrechhuak rawh.',
                    kashmiri: 'پَنُن لَگن، نَکشَتر تہٕ مَہادَشا زٲنِو۔',
                    ladakhi: 'ཁྱེད་ཀྱི་ལོ་སྐོར་དང་སྐར་མའི་འགྲོ་སྟངས་ཤེས་པར་གྱིས།',
                  ),
                  style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Date of Birth Selector
          Text(
            strings.localized(
              telugu: '1. పుట్టిన తేదీ (Date of Birth)',
              english: '1. Date of Birth',
              hindi: '1. जन्म तिथि',
              tamil: '1. பிறந்த தேதி',
              kannada: '1. ಜನ್ಮ ದಿನಾಂಕ',
              malayalam: '1. ജനന തീയതി',
              marathi: '1. जन्मतारीख',
              gujarati: '1. જન્મ તારીખ',
              bengali: '1. জন্ম তারিখ',
              punjabi: '1. ਜਨਮ ਮਿਤੀ',
              odia: '1. ଜନ୍ମ ତାରିଖ',
              assamese: '1. জন্ম তাৰিখ',
              konkani: '1. जल्म तारीख',
              nepali: '1. जन्म मिति',
              meitei: '1. পোকপগী তাং',
              mizo: '1. Pian Ni',
              kashmiri: '1. زامُت تٲریخ',
              ladakhi: '1. སྐྱེས་ཚེས',
            ),
            style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          InkWell(
            onTap: _pickDob,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF334155)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_month, color: Color(0xFFF59E0B)),
                  const SizedBox(width: 12),
                  Text(
                    '${_formDob.day}-${_formDob.month}-${_formDob.year}',
                    style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  const Icon(Icons.arrow_forward_ios, color: Color(0xFF64748B), size: 14),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),

          // Time of Birth Selector
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                strings.localized(
                  telugu: '2. పుట్టిన సమయం (Time of Birth)',
                  english: '2. Time of Birth',
                  hindi: '2. जन्म समय',
                  tamil: '2. பிறந்த நேரம்',
                  kannada: '2. ಜನ್ಮ ಸಮಯ',
                  malayalam: '2. ജനന സമയം',
                  marathi: '2. जन्म वेळ',
                  gujarati: '2. જન્મ સમય',
                  bengali: '2. জন্ম সময়',
                  punjabi: '2. ਜਨਮ ਸਮਾਂ',
                  odia: '2. ଜନ୍ମ ସମୟ',
                  assamese: '2. জন্ম সময়',
                  konkani: '2. जल्म वेळ',
                  nepali: '2. जन्म समय',
                  meitei: '2. পোকপগী মতম',
                  mizo: '2. Pian Hun',
                  kashmiri: '2. زامُت وَقٕت',
                  ladakhi: '2. སྐྱེས་དུས',
                ),
                style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 8),
          InkWell(
            onTap: _formExactTime ? _pickTime : null,
            borderRadius: BorderRadius.circular(12),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: _formExactTime ? const Color(0xFF1E293B) : const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF334155)),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.access_time_filled,
                    color: _formExactTime ? const Color(0xFFF59E0B) : const Color(0xFF64748B),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    _formExactTime
                        ? '${_formHour.toString().padLeft(2, '0')}:${_formMinute.toString().padLeft(2, '0')} (${_formHour >= 12 ? 'PM' : 'AM'})'
                        : strings.localized(
                            telugu: 'సమయం తెలియదు (చంద్ర లగ్నం)',
                            english: 'Time Unknown (Chandra Lagna)',
                            hindi: 'समय अज्ञात (चंद्र लग्न)',
                            tamil: 'நேரம் தெரியவில்லை',
                            kannada: 'ಸಮಯ ತಿಳಿದಿಲ್ಲ',
                            malayalam: 'സമയം അറിയില്ല',
                            marathi: 'वेळ माहित नाही',
                            gujarati: 'સમય અજ્ઞાત',
                            bengali: 'সময় অজানা',
                            punjabi: 'ਸਮਾਂ ਅਣਜਾਣ',
                            odia: 'ସମୟ ଅଜ୍ଞାତ',
                            assamese: 'সময় অজ্ঞাত',
                            konkani: 'वेळ खबर ना',
                            nepali: 'समय अज्ञात',
                            meitei: 'মতম খঙদে',
                            mizo: 'Hun hriatloh',
                            kashmiri: 'وَقٕت مَعلوٗم نَہ',
                            ladakhi: 'དུས་ཚོད་མ་ཤེས',
                          ),
                    style: TextStyle(
                      color: _formExactTime ? Colors.white : const Color(0xFF94A3B8),
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Spacer(),
                  if (_formExactTime)
                    const Icon(Icons.arrow_forward_ios, color: Color(0xFF64748B), size: 14),
                ],
              ),
            ),
          ),
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: !_formExactTime,
            activeColor: const Color(0xFFF59E0B),
            checkColor: Colors.black,
            title: Text(
              strings.localized(
                telugu: 'ఖచ్చితమైన సమయం తెలియదు (చంద్ర లగ్నం ద్వారా గణన)',
                english: 'Exact time unknown (Use Moon Lagna)',
                hindi: 'सटीक समय अज्ञात है (चंद्र लग्न का उपयोग करें)',
                tamil: 'துல்லியமான நேரம் தெரியவில்லை (சந்திர லக்னம்)',
                kannada: 'ನಿಖರವಾದ ಸಮಯ ತಿಳಿದಿಲ್ಲ (ಚಂದ್ರ ಲಗ್ನ)',
                malayalam: 'കൃത്യമായ സമയം അറിയില്ല (ചന്ദ്ര ലഗ്നം)',
                marathi: 'अचूक वेळ माहित नाही (चंद्र लग्न वापरा)',
                gujarati: 'ચોક્કસ સમય અજ્ઞાત (ચંદ્ર લગ્ન વાપરો)',
                bengali: 'সঠিক সময় অজানা (চন্দ্র লগ্ন ব্যবহার করুন)',
                punjabi: 'ਸਹੀ ਸਮਾਂ ਅਣਜਾਣ (ਚੰਦਰ ਲਗਨ ਵਰਤੋਂ)',
                odia: 'ସଠିକ୍ ସମୟ ଅଜ୍ଞାତ (ଚନ୍ଦ୍ର ଲଗ୍ନ ବ୍ୟବହାର କରନ୍ତୁ)',
                assamese: 'সঠিক সময় অজ্ঞাত (চন্দ্ৰ লগ্ন ব্যৱহাৰ কৰক)',
                konkani: 'योग्य वेळ खबर ना (चंद्र लग्न वापरात)',
                nepali: 'सटीक समय अज्ञात (चन्द्र लग्न प्रयोग गर्नुहोस्)',
                meitei: 'মতম চুম্না খঙদে (চন্দ্রিমা লগ্ন শিজিন্নবীয়ু)',
                mizo: 'A hun diktak hriatloh (Thla innghat hmang rawh)',
                kashmiri: 'صٔحیح وَقٕت مَعلوٗم نَہ',
                ladakhi: 'དུས་ཚོད་ངེས་གཏན་མ་ཤེས',
              ),
              style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
            ),
            onChanged: (val) {
              setState(() => _formExactTime = !(val ?? false));
            },
          ),
          const SizedBox(height: 10),

          // Birth Place Selector
          Text(
            strings.localized(
              telugu: '3. పుట్టిన ఊరు / నగరం (Birth Place)',
              english: '3. Birth Place (City/Town)',
              hindi: '3. जन्म स्थान (शहर/गाँव)',
              tamil: '3. பிறந்த இடம் (நகரம்)',
              kannada: '3. ಜನ್ಮ ಸ್ಥಳ (ನಗರ)',
              malayalam: '3. ജനന സ്ഥലം',
              marathi: '3. जन्मस्थान (शहर/गाव)',
              gujarati: '3. જન્મ સ્થળ (શહેર)',
              bengali: '3. জন্ম স্থান (শহর)',
              punjabi: '3. ਜਨਮ ਸਥਾਨ (ਸ਼ਹਿਰ)',
              odia: '3. ଜନ୍ମ ସ୍ଥାନ (ସହର)',
              assamese: '3. জন্মস্থান (চহৰ)',
              konkani: '3. जल्म स्थान (शार)',
              nepali: '3. जन्म स्थान (शहर)',
              meitei: '3. পোকপগী মফম (সহর)',
              mizo: '3. Pian Hmun (Khawpui)',
              kashmiri: '3. زامُت جاے (شَہَر)',
              ladakhi: '3. སྐྱེས་ས (གྲོང་ཁྱེར)',
            ),
            style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          TextField(
            controller: _placeController,
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
            decoration: InputDecoration(
              filled: true,
              fillColor: const Color(0xFF1E293B),
              hintText: PanchangamLocalization.birthPlaceHint(context),
              hintStyle: const TextStyle(color: Color(0xFF64748B)),
              prefixIcon: const Icon(Icons.location_city, color: Color(0xFFF59E0B)),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFF334155)),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Privacy & Security Disclosure
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF38BDF8).withValues(alpha: 0.3)),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.security, color: Color(0xFF38BDF8), size: 20),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    strings.localized(
                      telugu: '🔒 గోప్యతా రక్షణ: మీ పుట్టిన తేదీ, సమయం వివరాలు మీ మొబైల్‌లోనే ఉంటాయి. ఎటువంటి సర్వర్‌లకు పంపబడవు. మీరు ఎప్పుడైనా 1-క్లిక్‌తో తొలగించవచ్చు.',
                      english: '🔒 Privacy First: Your birth details stay strictly on your phone. Never transmitted to any servers. You can delete anytime.',
                      hindi: '🔒 गोपनीयता सुरक्षा: आपका जन्म विवरण केवल आपके डिवाइस पर सुरक्षित रहता है। किसी सर्वर पर नहीं भेजा जाता।',
                      tamil: '🔒 தனியுரிமை பாதுகாப்பு: உங்கள் பிறப்பு விவரங்கள் உங்கள் தொலைபேசியில் மட்டுமே இருக்கும்.',
                      kannada: '🔒 ಗೌಪ್ಯತೆ ಭದ್ರತೆ: ನಿಮ್ಮ ಜನ್ಮ ವಿವರಗಳು ನಿಮ್ಮ ಮೊಬೈಲ್‌ನಲ್ಲೇ ಸುರಕ್ಷಿತವಾಗಿರುತ್ತವೆ.',
                      malayalam: '🔒 സ്വകാര്യതാ സുരക്ഷ: നിങ്ങളുടെ ജനന വിവരങ്ങൾ നിങ്ങളുടെ ഫോണിൽ മാത്രം സൂക്ഷിക്കുന്നു.',
                      marathi: '🔒 गोपनीयता संरक्षण: तुमचे जन्म तपशील फक्त तुमच्या फोनवर राहतात.',
                      gujarati: '🔒 ગોપનીયતા સુરક્ષા: તમારી જન્મ વિગતો ફક્ત તમારા ફોન પર જ રહે છે.',
                      bengali: '🔒 গোপনীয়তা সুরক্ষা: আপনার জন্ম বিবরণ কেবল আপনার ফোনে থাকে।',
                      punjabi: '🔒 ਗੋਪਨੀਯਤਾ ਸੁਰੱਖਿਆ: ਤੁਹਾਡੇ ਜਨਮ ਦੇ ਵੇਰਵੇ ਸਿਰਫ਼ ਤੁਹਾਡੇ ਫ਼ੋਨ \'ਤੇ ਰਹਿੰਦੇ ਹਨ।',
                      odia: '🔒 ଗୋପନୀୟତା ସୁରକ୍ଷା: ଆପଣଙ୍କ ଜନ୍ମ ବିବରଣୀ କେବଳ ଆପଣଙ୍କ ଫୋନରେ ରହିବ।',
                      assamese: '🔒 গোপনীয়তা সুৰক্ষা: আপোনাৰ জন্মৰ তথ্য কেৱল আপোনাৰ ফোনতে থাকিব।',
                      konkani: '🔒 गुप्तता सुरक्षा: तुमचे जल्म तपशील फकत तुमच्या फोनांत उरतले.',
                      nepali: '🔒 गोपनीयता सुरक्षा: तपाईंको जन्म विवरण केवल तपाईंको फोनमा रहन्छ।',
                      meitei: '🔒 লোনচানগী ঙাকশেল: নহাক্কী পোকপগী অকুপ্পা মরোল নহাক্কী ফোনদা লৈগনি।',
                      mizo: '🔒 Thuruk venhimna: I pian hriatpuina chu i phone-ah chauh a awm ang.',
                      kashmiri: '🔒 رازدارانہ حِفاظَت: تُہنٛز معلومات روزِ صِرِف فونَس پؠٹھ۔',
                      ladakhi: '🔒 གསང་རྒྱའི་སྲུང་སྐྱོབ: ཁྱེད་ཀྱི་སྐྱེས་ཚེས་གནས་ཚུལ་ཁ་པར་ནང་དུ་ལུས་རྒྱུ་ཡིན།',
                    ),
                    style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12, height: 1.35),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Submit Button
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF59E0B),
                foregroundColor: Colors.black,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              onPressed: _saveProfile,
              icon: const Icon(Icons.check_circle_outline, fontWeight: FontWeight.bold),
              label: Text(
                strings.localized(
                  telugu: 'జన్మ కుండలి & నేటి ఫలితం చూడండి',
                  english: 'Calculate My Kundali & Transit',
                  hindi: 'मेरी कुंडली और गोचर देखें',
                  tamil: 'எனது ஜாதகத்தைக் காண்க',
                  kannada: 'ನನ್ನ ಜಾತಕ ಮತ್ತು ಫಲಿತಾಂಶ ನೋಡಿ',
                  malayalam: 'എന്റെ ജാതകം കാണുക',
                  marathi: 'माझी कुंडली आणि भविष्य पहा',
                  gujarati: 'મારી કુંડળી અને પરિણામ જુઓ',
                  bengali: 'আমার কুণ্ডলী ও ফলাফল দেখুন',
                  punjabi: 'ਮੇਰੀ ਕੁੰਡਲੀ ਅਤੇ ਨਤੀਜਾ ਦੇਖੋ',
                  odia: 'ମୋର କୁଣ୍ଡଳୀ ଓ ଫଳାଫଳ ଦେଖନ୍ତୁ',
                  assamese: 'মোৰ কুণ্ডলী আৰু ফলাফল চাওক',
                  konkani: 'म्हाजी कुंडली आनी फळ पळयात',
                  nepali: 'मेरो कुण्डली र परिणाम हेर्नुहोस्',
                  meitei: 'ঐগী কুন্দলি অমসুং ফল য়েংবীয়ু',
                  mizo: 'Ka Horoscope en rawh',
                  kashmiri: 'مےٚ پَنُن کُنڈلی وُچھِو',
                  ladakhi: 'ངའི་སྐར་རྩིས་ལྟོས',
                ),
                style: const TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
              ),
            ),
          ),
          if (_profile != null && _isEditing) ...[
            const SizedBox(height: 12),
            Center(
              child: TextButton(
                onPressed: () => setState(() => _isEditing = false),
                child: Text(
                  strings.localized(
                    telugu: 'రద్దు (వెనుకకు)',
                    english: 'Cancel (Go Back)',
                    hindi: 'रद्द करें (वापस जाएं)',
                    tamil: 'ரத்து',
                    kannada: 'ರದ್ದು',
                    malayalam: 'റദ്ദാക്കുക',
                    marathi: 'रद्द करा',
                    gujarati: 'રદ કરો',
                    bengali: 'বাতিল',
                    punjabi: 'ਰੱਦ ਕਰੋ',
                    odia: 'ବାତିଲ୍',
                    assamese: 'বাতিল কৰক',
                    konkani: 'रद्द करात',
                    nepali: 'रद्द गर्नुहोस्',
                    meitei: 'ত্থোকপা',
                    mizo: 'Țhulh',
                    kashmiri: 'مَنسوخ',
                    ladakhi: 'ཕྱིར་འཐེན',
                  ),
                  style: const TextStyle(color: Colors.white70),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // -------------------------------------------------------------
  // Full Kundali & Transit View
  // -------------------------------------------------------------
  Widget _buildKundaliReportView(PersonalKundaliData data) {
    final strings = context.strings;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 80),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 1. Janma Details Summary Card
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF1E293B), Color(0xFF0F172A)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.5)),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      strings.localized(
                        telugu: '🕉️ మీ వైదిక జన్మ కుండలి',
                        english: '🕉️ Your Vedic Natal Chart',
                        hindi: '🕉️ आपकी वैदिक जन्म कुंडली',
                        tamil: '🕉️ உங்கள் வேத ஜாதகம்',
                        kannada: '🕉️ ನಿಮ್ಮ ವೈದಿಕ ಜನ್ಮ ಕುಂಡಲಿ',
                        malayalam: '🕉️ നിങ്ങളുടെ വേദിക് ജാതകം',
                        marathi: '🕉️ तुमची वैदिक जन्मकुंडली',
                        gujarati: '🕉️ તમારી વૈદિક જન્મ કુંડળી',
                        bengali: '🕉️ আপনার বৈদিক জন্ম কুণ্ডলী',
                        punjabi: '🕉️ ਤੁਹਾਡੀ ਵੈਦਿਕ ਜਨਮ ਕੁੰਡਲੀ',
                        odia: '🕉️ ଆପଣଙ୍କ ବୈଦିକ ଜନ୍ମ କୁଣ୍ଡଳୀ',
                        assamese: '🕉️ আপোনাৰ বৈদিক জন্ম কুণ্ডলী',
                        konkani: '🕉️ तुमची वैदीक जल्म कुंडली',
                        nepali: '🕉️ तपाईंको वैदिक जन्म कुण्डली',
                        meitei: '🕉️ নহাক্কী বৈদিক কুন্দলি',
                        mizo: '🕉️ I Vedic Natal Chart',
                        kashmiri: '🕉️ تُہنٛز کُنڈلی',
                        ladakhi: '🕉️ ཁྱེད་ཀྱི་སྐར་རྩིས',
                      ),
                      style: const TextStyle(
                        color: Color(0xFFF59E0B),
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.edit_note, color: Color(0xFFF59E0B)),
                      tooltip: PanchangamLocalization.editDetailsTooltip(context),
                      onPressed: () {
                        setState(() {
                          _isEditing = true;
                          _formDob = _profile!.dateOfBirth;
                          _formHour = _profile!.birthHour;
                          _formMinute = _profile!.birthMinute;
                          _formExactTime = _profile!.hasExactTime;
                          _placeController.text = _profile!.birthPlaceName;
                          _nameController.text = _profile!.userName;
                        });
                      },
                    ),
                  ],
                ),
                const Divider(color: Color(0xFF334155)),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildPillItem(
                      PanchangamLocalization.lagnaLabel(context),
                      PanchangamAstronomicalTranslations.getRasi(context, data.lagnaIndex),
                      data.isBirthTimeEstimated ? PanchangamLocalization.chandraLagna(context) : '${data.lagnaDegree.toStringAsFixed(1)}°',
                    ),
                    _buildPillItem(
                      PanchangamLocalization.rasiLabel(context),
                      PanchangamAstronomicalTranslations.getRasi(context, data.janmaRasiIndex),
                      data.janmaRasiEnglish,
                    ),
                    _buildPillItem(
                      PanchangamLocalization.nakshatram(context),
                      PanchangamAstronomicalTranslations.getNakshatram(context, data.janmaNakshatraIndex),
                      PanchangamLocalization.pada(context, data.nakshatraPada),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 2. Running Mahadasha & Antardasha Banner
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFA855F7).withValues(alpha: 0.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.hourglass_top_rounded, color: Color(0xFFA855F7), size: 18),
                    const SizedBox(width: 8),
                    Text(
                      strings.localized(
                        telugu: 'ప్రస్తుతం నడుస్తున్న దశా కాలం (Vimshottari Dasha)',
                        english: 'Running Vimshottari Mahadasha',
                        hindi: 'वर्तमान विंशोत्तरी महादशा',
                        tamil: 'தற்போதைய மகாதிசை',
                        kannada: 'ಪ್ರಸ್ತುತ ಮಹಾದಶಾ ಕಾಲ',
                        malayalam: 'നിലവിലെ ദശാകാലം',
                        marathi: 'सध्याची विंशोत्तरी महादशा',
                        gujarati: 'વર્તમાન વિંશોત્તરી મહાદશા',
                        bengali: 'বর্তমান বিংশোত্তরী মহাদশা',
                        punjabi: 'ਚੱਲ ਰਹੀ ਮਹਾਦਸ਼ਾ',
                        odia: 'ବର୍ତ୍ତମାନର ମହାଦଶା',
                        assamese: 'বৰ্তমানৰ মহাদশা',
                        konkani: 'सद्याची महादशा',
                        nepali: 'वर्तमान महादशा',
                        meitei: 'হৌজিক চত্থরিবা মহাদসা',
                        mizo: 'Kal mek Mahadasha',
                        kashmiri: 'مَہادَشا',
                        ladakhi: 'ད་ལྟའི་དུས་སྐོར',
                      ),
                      style: const TextStyle(
                        color: Color(0xFFA855F7),
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${PanchangamAstronomicalTranslations.getDashaLord(context, data.runningMahaDashaLordIndex)} — ${PanchangamAstronomicalTranslations.getDashaLord(context, data.runningAntarDashaLordIndex)}',
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  PanchangamLocalization.dashaRemaining(context, data.dashaYearsRemaining),
                  style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 3. Chandrashtamam Alert (Only if active)
          if (data.isChandrashtamam) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFF450A0A),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.redAccent, width: 1.5),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(Icons.warning_amber_rounded, color: Colors.redAccent, size: 24),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          strings.localized(
                            telugu: '⚠️ చంద్రాష్టమ హెచ్చరిక (Chandrashtamam Active)',
                            english: '⚠️ Chandrashtama Alert (Active Today)',
                            hindi: '⚠️ चंद्राष्टम चेतावनी (आज सक्रिय)',
                            tamil: '⚠️ சந்திராஷ்டமம் எச்சரிக்கை',
                            kannada: '⚠️ ಚಂದ್ರಾಷ್ಟಮ ಎಚ್ಚರಿಕೆ',
                            malayalam: '⚠️ ചന്ദ്രാഷ്ടമ മുന്നറിയിപ്പ്',
                            marathi: '⚠️ चंद्राष्टम इशारा',
                            gujarati: '⚠️ ચંદ્રાષ્ટમ ચેતવણી',
                            bengali: '⚠️ চন্দ্রাষ্টম সতর্কতা',
                            punjabi: '⚠️ ਚੰਦਰਾਸ਼ਟਮ ਚੇਤਾਵਨੀ',
                            odia: '⚠️ ଚନ୍ଦ୍ରାଷ୍ଟମ ଚେତାବନୀ',
                            assamese: '⚠️ চন্দ্ৰাষ্টম সতৰ্কবাণী',
                            konkani: '⚠️ चंद्राष्टम शिटकावणी',
                            nepali: '⚠️ चन्द्राष्टम चेतावनी',
                            meitei: '⚠️ চন্দ্রিমা অষ্টমা চেকশিনৱা',
                            mizo: '⚠️ Chandrashtama Alert',
                            kashmiri: '⚠️ خَبردار',
                            ladakhi: '⚠️ གཟབ་དགོས་པའི་ཉེན་བརྡ',
                          ),
                          style: const TextStyle(
                            color: Colors.redAccent,
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          PanchangamLocalization.chandrashtamamAlertBody(context),
                          style: const TextStyle(color: Color(0xFFFECACA), fontSize: 12, height: 1.35),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],

          // 4. Transit Planetary Status (Saturn & Jupiter)
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF334155)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(PanchangamLocalization.saturnGochara(context), style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11)),
                      const SizedBox(height: 4),
                      Text(
                        PanchangamLocalization.sadeSatiStatus(context, data.sadeSatiStatusIndex),
                        style: const TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF1E293B),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFF334155)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(PanchangamLocalization.jupiterBalam(context), style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11)),
                      const SizedBox(height: 4),
                      Text(
                        PanchangamLocalization.guruBalamStatus(context, data.guruBalamStatusIndex),
                        style: const TextStyle(color: Color(0xFF10B981), fontSize: 12, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // 5. Daily Auspicious Planetary Strength Score Meter
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFF59E0B).withValues(alpha: 0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      strings.localized(
                        telugu: 'నేటి గోచార గ్రహబల సూచిక',
                        english: 'Daily Transit Planetary Index',
                        hindi: 'दैनिक गोचर ग्रह बल सूचकांक',
                        tamil: 'இன்றைய கிரக பல குறியீடு',
                        kannada: 'ಇಂದಿನ ಗ್ರಹಬಲ ಸೂಚ್ಯಂಕ',
                        malayalam: 'ഗ്രഹബല സൂചിക',
                        marathi: 'दैनिक गोचर ग्रहबल निर्देशांक',
                        gujarati: 'દૈનિક ગ્રહ બળ સૂચકાંક',
                        bengali: 'দৈনিক গ্রহ বল সূচক',
                        punjabi: 'ਗ੍ਰਹਿ ਬਲ ਸੂਚਕ',
                        odia: 'ଗ୍ରହବଳ ସୂଚକାଙ୍କ',
                        assamese: 'গ্ৰহবল সূচক',
                        konkani: 'ग्रहबळ निर्देशांक',
                        nepali: 'ग्रहबल सूचकांक',
                        meitei: 'গ্রহগী শক্তিগী চাং',
                        mizo: 'Planetary Index',
                        kashmiri: 'سِتارَن ہُنٛد زور',
                        ladakhi: 'གཟའ་སྐར་སྟོབས་ཤུགས',
                      ),
                      style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF59E0B),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '${data.dailyAuspiciousScore}%',
                        style: const TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: LinearProgressIndicator(
                    value: data.dailyAuspiciousScore / 100.0,
                    minHeight: 8,
                    backgroundColor: const Color(0xFF334155),
                    valueColor: AlwaysStoppedAnimation<Color>(
                      data.dailyAuspiciousScore >= 70
                          ? const Color(0xFF10B981)
                          : (data.dailyAuspiciousScore >= 50 ? const Color(0xFFF59E0B) : Colors.redAccent),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  PanchangamLocalization.dailyHighlight(context, data.dailyAuspiciousScore),
                  style: const TextStyle(color: Color(0xFFF59E0B), fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 6. Detailed 4 Life Spheres
          _buildDetailCard(
            PanchangamLocalization.careerWorkTitle(context),
            PanchangamLocalization.careerWork(context, data.isChandrashtamam ? 0 : (data.dailyAuspiciousScore >= 70 ? 1 : 2)),
            const Color(0xFF38BDF8),
          ),
          const SizedBox(height: 10),
          _buildDetailCard(
            PanchangamLocalization.wealthFinanceTitle(context),
            PanchangamLocalization.wealthFinance(context, data.isChandrashtamam ? 0 : (data.dailyAuspiciousScore >= 70 ? 1 : 2)),
            const Color(0xFF10B981),
          ),
          const SizedBox(height: 10),
          _buildDetailCard(
            PanchangamLocalization.healthWellnessTitle(context),
            PanchangamLocalization.healthFamily(context, data.isChandrashtamam ? 0 : (data.dailyAuspiciousScore >= 70 ? 1 : 2)),
            const Color(0xFFEC4899),
          ),
          const SizedBox(height: 10),
          _buildDetailCard(
            PanchangamLocalization.familyRelationshipsTitle(context),
            PanchangamLocalization.healthFamily(context, data.isChandrashtamam ? 0 : (data.dailyAuspiciousScore >= 70 ? 2 : 1)),
            const Color(0xFFA855F7),
          ),
          const SizedBox(height: 16),

          // 7. Auspicious & Cautionary Hours
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF1E293B),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFF334155)),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.star, color: Color(0xFF10B981), size: 18),
                    const SizedBox(width: 8),
                    Text(PanchangamLocalization.favorableTimeLabel(context), style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13)),
                    Expanded(
                      child: Text(
                        data.favorableHoursTelugu,
                        style: const TextStyle(color: Color(0xFF10B981), fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.warning, color: Colors.redAccent, size: 18),
                    const SizedBox(width: 8),
                    Text(PanchangamLocalization.cautionTimeLabel(context), style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 13)),
                    Expanded(
                      child: Text(
                        data.cautionHoursTelugu,
                        style: const TextStyle(color: Colors.redAccent, fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // 8. Personal Remedy & Shloka
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFF2E1065), Color(0xFF1E1B4B)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFA855F7).withValues(alpha: 0.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.self_improvement, color: Color(0xFFA855F7), size: 20),
                    const SizedBox(width: 8),
                    Text(
                      PanchangamLocalization.shantiAndWorshipTitle(context),
                      style: const TextStyle(color: Color(0xFFA855F7), fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  '${PanchangamLocalization.deityPrayerLabel(context)}${PanchangamLocalization.remedyDevata(context, data.remedyDevataIndex)}',
                  style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 4),
                Text(
                  '${PanchangamLocalization.dailyMantraLabel(context)}${context.strings.isTelugu ? data.remedyMantraTelugu : data.remedyMantraEnglish}',
                  style: const TextStyle(color: Color(0xFFF59E0B), fontSize: 13, fontStyle: FontStyle.italic),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 8.5. 1-Click WhatsApp Status Poster Share Button
          if (widget.onShareRequested != null) ...[
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () => widget.onShareRequested!(data, _profile),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF25D366),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 24),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
                  elevation: 4,
                ),
                icon: Image.asset(
                  'assets/branding/whatsapp_icon.png',
                  width: 25,
                  height: 25,
                  fit: BoxFit.contain,
                  errorBuilder: (_, _, _) => const Icon(Icons.share, size: 22),
                ),
                label: Text(
                  PanchangamLocalization.simpleShareButton(context),
                  style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16.5, letterSpacing: 0.4),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],

          // 9. Mandatory Google Play Legal Safety Disclaimer
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFF0F172A),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFF64748B).withValues(alpha: 0.5)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(Icons.gavel_rounded, color: Color(0xFF94A3B8), size: 16),
                    const SizedBox(width: 6),
                    Text(
                      PanchangamLocalization.legalDisclaimerTitle(context),
                      style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  PanchangamLocalization.horoscopeLegalDisclaimer(context),
                  style: const TextStyle(color: Color(0xFF64748B), fontSize: 11.5, height: 1.4),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // 10. Privacy & Data Control Action Buttons
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFF59E0B),
                  side: const BorderSide(color: Color(0xFFF59E0B)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: () {
                  setState(() {
                    _isEditing = true;
                    _formDob = _profile!.dateOfBirth;
                    _formHour = _profile!.birthHour;
                    _formMinute = _profile!.birthMinute;
                    _formExactTime = _profile!.hasExactTime;
                    _placeController.text = _profile!.birthPlaceName;
                    _nameController.text = _profile!.userName;
                  });
                },
                icon: const Icon(Icons.edit, size: 16),
                label: Text(PanchangamLocalization.modifyDetailsLabel(context)),
              ),
              const SizedBox(width: 14),
              OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.redAccent,
                  side: const BorderSide(color: Colors.redAccent),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                ),
                onPressed: _confirmDeleteData,
                icon: const Icon(Icons.delete_outline, size: 16),
                label: Text(PanchangamLocalization.deleteDataLabel(context)),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildDetailCard(String title, String content, Color accentColor) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFF1E293B),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFF334155)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(color: accentColor, fontSize: 13, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Text(
            content,
            style: const TextStyle(color: Color(0xFFE2E8F0), fontSize: 13, height: 1.35),
          ),
        ],
      ),
    );
  }

  Widget _buildPillItem(String label, String value, String sub) {
    return Column(
      children: [
        Text(label, style: const TextStyle(color: Color(0xFF94A3B8), fontSize: 11)),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(color: Colors.white, fontSize: 15, fontWeight: FontWeight.bold),
        ),
        Text(sub, style: const TextStyle(color: Color(0xFFF59E0B), fontSize: 11)),
      ],
    );
  }
}

