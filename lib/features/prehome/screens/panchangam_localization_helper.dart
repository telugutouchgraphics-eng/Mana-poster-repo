import 'package:flutter/widgets.dart';
import 'package:mana_poster/app/localization/app_language.dart';
import 'package:mana_poster/features/prehome/models/vedic_panchangam_data.dart';
import 'package:mana_poster/features/prehome/screens/panchangam_astronomical_translations.dart';

/// Centralized 18-Language Localization Helper for Panchangam & Horoscope
class PanchangamLocalization {
  PanchangamLocalization._();

  static String today(BuildContext context) {
    return context.strings.localized(
      telugu: 'నేడు',
      english: 'Today',
      hindi: 'आज',
      tamil: 'இன்று',
      kannada: 'ಇಂದು',
      malayalam: 'ഇന്ന്',
      marathi: 'आज',
      gujarati: 'આજે',
      bengali: 'আজ',
      punjabi: 'ਅੱਜ',
      odia: 'ଆଜି',
      assamese: 'আজি',
      konkani: 'आयज',
      nepali: 'आज',
      meitei: 'ঙসি',
      mizo: 'Vawiin',
      kashmiri: 'اَز',
      ladakhi: 'དེ་རིང',
    );
  }

  static String yesterday(BuildContext context) {
    return context.strings.localized(
      telugu: 'నిన్న',
      english: 'Yesterday',
      hindi: 'कल',
      tamil: 'நேற்று',
      kannada: 'ನಿನ್ನೆ',
      malayalam: 'ഇന്നലെ',
      marathi: 'काल',
      gujarati: 'ગઈકાલે',
      bengali: 'গতকাল',
      punjabi: 'ਕੱਲ੍ਹ',
      odia: 'ଗତକାଲି',
      assamese: 'কালি',
      konkani: 'काल',
      nepali: 'हिजो',
      meitei: 'ঙরাং',
      mizo: 'Nimin',
      kashmiri: 'راتھ',
      ladakhi: 'ཁ་སང',
    );
  }

  static String tomorrow(BuildContext context) {
    return context.strings.localized(
      telugu: 'రేపు',
      english: 'Tomorrow',
      hindi: 'कल',
      tamil: 'நாளை',
      kannada: 'ನಾಳೆ',
      malayalam: 'നാളെ',
      marathi: 'उद्या',
      gujarati: 'આવતીકાલે',
      bengali: 'আগামীকাল',
      punjabi: 'ਭਲਕੇ',
      odia: 'ଆସନ୍ତାକାଲି',
      assamese: 'কাইলৈ',
      konkani: 'फाल्यां',
      nepali: 'भोलि',
      meitei: 'হয়েং',
      mizo: 'Naktuk',
      kashmiri: 'پگاہ',
      ladakhi: 'ཐོ་རེངས',
    );
  }

  static String tithi(BuildContext context) {
    return context.strings.localized(
      telugu: '📅 తిథి',
      english: '📅 Tithi',
      hindi: '📅 तिथि',
      tamil: '📅 திதி',
      kannada: '📅 ತಿಥಿ',
      malayalam: '📅 തിഥി',
      marathi: '📅 तिथी',
      gujarati: '📅 તિથિ',
      bengali: '📅 তিথি',
      punjabi: '📅 ਤਿਥੀ',
      odia: '📅 ତିଥି',
      assamese: '📅 তিথি',
      konkani: '📅 तिथी',
      nepali: '📅 तिथि',
      meitei: '📅 তিথি',
      mizo: '📅 Tithi',
      kashmiri: '📅 تِتھ',
      ladakhi: '📅 ཚེས་པ',
    );
  }

  static String nakshatram(BuildContext context) {
    return context.strings.localized(
      telugu: '⭐ నక్షత్రం',
      english: '⭐ Nakshatram',
      hindi: '⭐ नक्षत्र',
      tamil: '⭐ நட்சத்திரம்',
      kannada: '⭐ ನಕ್ಷತ್ರ',
      malayalam: '⭐ നക്ഷത്രം',
      marathi: '⭐ नक्षत्र',
      gujarati: '⭐ નક્ષત્ર',
      bengali: '⭐ নক্ষত্র',
      punjabi: '⭐ ਨਛੱਤਰ',
      odia: '⭐ ନକ୍ଷତ୍ର',
      assamese: '⭐ নক্ষত্ৰ',
      konkani: '⭐ नक्षत्र',
      nepali: '⭐ नक्षत्र',
      meitei: '⭐ থৌগল',
      mizo: '⭐ Nakshatra',
      kashmiri: '⭐ نَکچھتَر',
      ladakhi: '⭐ སྐར་མ',
    );
  }

  static String pada(BuildContext context, int padaNumber) {
    final suffix = context.strings.localized(
      telugu: 'వ పాదం',
      english: 'Pada',
      hindi: 'चरण',
      tamil: 'பாதம்',
      kannada: 'ನೇ ಪಾದ',
      malayalam: 'പാദം',
      marathi: 'चरण',
      gujarati: 'ચરણ',
      bengali: 'পদ',
      punjabi: 'ਪਾਦ',
      odia: 'ପାଦ',
      assamese: 'পদ',
      konkani: 'चरण',
      nepali: 'चरण',
      meitei: 'পাদা',
      mizo: 'Pada',
      kashmiri: 'پاد',
      ladakhi: 'རྐང་པ',
    );
    return '$padaNumber $suffix';
  }

  static String yogam(BuildContext context) {
    return context.strings.localized(
      telugu: '🧘 యోగం',
      english: '🧘 Yogam',
      hindi: '🧘 योग',
      tamil: '🧘 யோகம்',
      kannada: '🧘 ಯೋಗ',
      malayalam: '🧘 യോഗം',
      marathi: '🧘 योग',
      gujarati: '🧘 યોગ',
      bengali: '🧘 যোগ',
      punjabi: '🧘 ਯੋਗ',
      odia: '🧘 ଯୋଗ',
      assamese: '🧘 যোগ',
      konkani: '🧘 योग',
      nepali: '🧘 योग',
      meitei: '🧘 য়োগ',
      mizo: '🧘 Yogam',
      kashmiri: '🧘 یوگ',
      ladakhi: '🧘 སྦྱོར་བ',
    );
  }

  static String karanam(BuildContext context) {
    return context.strings.localized(
      telugu: '🦁 కరణం',
      english: '🦁 Karanam',
      hindi: '🦁 करण',
      tamil: '🦁 கரணம்',
      kannada: '🦁 ಕರಣ',
      malayalam: '🦁 കരണം',
      marathi: '🦁 करण',
      gujarati: '🦁 કરણ',
      bengali: '🦁 করণ',
      punjabi: '🦁 ਕਰਨ',
      odia: '🦁 କରଣ',
      assamese: '🦁 কৰণ',
      konkani: '🦁 करण',
      nepali: '🦁 करण',
      meitei: '🦁 করণ',
      mizo: '🦁 Karanam',
      kashmiri: '🦁 کَرن',
      ladakhi: '🦁 བྱེད་པ',
    );
  }

  static String vaaram(BuildContext context) {
    return context.strings.localized(
      telugu: '🗓️ వారం',
      english: '🗓️ Day',
      hindi: '🗓️ वार',
      tamil: '🗓️ கிழமை',
      kannada: '🗓️ ವಾರ',
      malayalam: '🗓️ ആഴ്ച',
      marathi: '🗓️ वार',
      gujarati: '🗓️ વાર',
      bengali: '🗓️ বার',
      punjabi: '🗓️ ਵਾਰ',
      odia: '🗓️ ବାର',
      assamese: '🗓️ বাৰ',
      konkani: '🗓️ वार',
      nepali: '🗓️ बार',
      meitei: '🗓️ নুমিৎ',
      mizo: '🗓️ Ni',
      kashmiri: '🗓️ دوہ',
      ladakhi: '🗓️ གཟའ',
    );
  }

  static String abhijitMuhurtham(BuildContext context) {
    return context.strings.localized(
      telugu: '🌟 అభిజిత్ ముహూర్తం (విజయ సమయం)',
      english: '🌟 Abhijit Muhurtham (Victory Window)',
      hindi: '🌟 अभिजित मुहूर्त (विजय समय)',
      tamil: '🌟 அபிஜித் முகூர்த்தம்',
      kannada: '🌟 ಅಭಿಜಿತ್ ಮುಹೂರ್ತ',
      malayalam: '🌟 അഭിജിത്ത് മുഹൂർത്തം',
      marathi: '🌟 अभिजित मुहूर्त',
      gujarati: '🌟 અભિજિત મુહૂર્ત',
      bengali: '🌟 অভিজিৎ মুহূর্ত',
      punjabi: '🌟 ਅਭਿਜੀਤ ਮੁਹੂਰਤ',
      odia: '🌟 ଅଭିଜିତ୍ ମୁହୂର୍ତ୍ତ',
      assamese: '🌟 অভিজিৎ মুহূৰ্ত',
      konkani: '🌟 अभिजित मुहूर्त',
      nepali: '🌟 अभिजित मुहूर्त',
      meitei: '🌟 অভিজিৎ মুহুর্থ',
      mizo: '🌟 Abhijit Muhurtham',
      kashmiri: '🌟 اَبھِجِت مُہوٗرَتھ',
      ladakhi: '🌟 རྒྱལ་བའི་དུས་ཚོད',
    );
  }

  static String amritaKalam(BuildContext context) {
    return context.strings.localized(
      telugu: '🪔 అమృత కాలం',
      english: '🪔 Amrita Kalam',
      hindi: '🪔 अमृत काल',
      tamil: '🪔 அமிர்த காலம்',
      kannada: '🪔 ಅಮೃತ ಕಾಲ',
      malayalam: '🪔 അമൃത കാലം',
      marathi: '🪔 अमृत काळ',
      gujarati: '🪔 અમૃત કાળ',
      bengali: '🪔 অমৃত কাল',
      punjabi: '🪔 ਅੰਮ੍ਰਿਤ ਕਾਲ',
      odia: '🪔 ଅମୃତ କାଳ',
      assamese: '🪔 অমৃত কাল',
      konkani: '🪔 अमृत काळ',
      nepali: '🪔 अमृत काल',
      meitei: '🪔 অমৃতা কাল',
      mizo: '🪔 Amrita Kalam',
      kashmiri: '🪔 اَمرِتھ کال',
      ladakhi: '🪔 བདུད་རྩིའི་དུས',
    );
  }

  static String brahmaMuhurtham(BuildContext context) {
    return context.strings.localized(
      telugu: '🌅 బ్రహ్మ ముహూర్తం',
      english: '🌅 Brahma Muhurtham',
      hindi: '🌅 ब्रह्म मुहूर्त',
      tamil: '🌅 பிரம்ம முகூர்த்தம்',
      kannada: '🌅 ಬ್ರಹ್ಮ ಮುಹೂರ್ತ',
      malayalam: '🌅 ബ്രഹ്മ മുഹൂർത്തം',
      marathi: '🌅 ब्राह्म मुहूर्त',
      gujarati: '🌅 બ્રહ્મ મુહૂર્ત',
      bengali: '🌅 ব্রহ্ম মুহূর্ত',
      punjabi: '🌅 ਬ੍ਰਹਮ ਮੁਹੂਰਤ',
      odia: '🌅 ବ୍ରାହ୍ମ ମୁହୂର୍ତ୍ତ',
      assamese: '🌅 ব্ৰাহ্ম মুহূৰ্ত',
      konkani: '🌅 ब्राह्म मुहूर्त',
      nepali: '🌅 ब्रह्म मुहूर्त',
      meitei: '🌅 ব্রহ্মা মুহুর্থ',
      mizo: '🌅 Brahma Muhurtham',
      kashmiri: '🌅 برَہما مُہوٗرَتھ',
      ladakhi: '🌅 ཚངས་པའི་དུས་ཚོད',
    );
  }

  static String rahuKalam(BuildContext context) {
    return context.strings.localized(
      telugu: '⚠️ రాహు కాలం',
      english: '⚠️ Rahu Kalam',
      hindi: '⚠️ राहु काल',
      tamil: '⚠️ ராகு காலம்',
      kannada: '⚠️ ರಾಹು ಕಾಲ',
      malayalam: '⚠️ രാഹു കാലം',
      marathi: '⚠️ राहु काळ',
      gujarati: '⚠️ રાહુ કાળ',
      bengali: '⚠️ রাহু কাল',
      punjabi: '⚠️ ਰਾਹੂ ਕਾਲ',
      odia: '⚠️ ରାହୁ କାଳ',
      assamese: '⚠️ ৰাহু কাল',
      konkani: '⚠️ राहू काळ',
      nepali: '⚠️ राहु काल',
      meitei: '⚠️ রাহূ কাল',
      mizo: '⚠️ Rahu Kalam',
      kashmiri: '⚠️ راہُو کال',
      ladakhi: '⚠️ སྒྲ་གཅན་དུས',
    );
  }

  static String yamagandam(BuildContext context) {
    return context.strings.localized(
      telugu: '⏳ యమగండం',
      english: '⏳ Yamagandam',
      hindi: '⏳ यमगण्ड',
      tamil: '⏳ எமகண்டம்',
      kannada: '⏳ ಯಮಗಂಡ',
      malayalam: '⏳ യമഗണ്ഡം',
      marathi: '⏳ यमगंड',
      gujarati: '⏳ યમગંડ',
      bengali: '⏳ যমগণ্ড',
      punjabi: '⏳ ਯਮਗੰਡ',
      odia: '⏳ ଯମଗଣ୍ଡ',
      assamese: '⏳ যমগণ্ড',
      konkani: '⏳ यमगंड',
      nepali: '⏳ यमगण्ड',
      meitei: '⏳ য়মগন্দা',
      mizo: '⏳ Yamagandam',
      kashmiri: '⏳ یَم گَنڈ',
      ladakhi: '⏳ གཤིན་རྗེའི་དུས',
    );
  }

  static String gulikaKalam(BuildContext context) {
    return context.strings.localized(
      telugu: '⌛ గుళిక కాలం',
      english: '⌛ Gulika Kalam',
      hindi: '⌛ गुलिक काल',
      tamil: '⌛ குளிகை காலம்',
      kannada: '⌛ ಗುಳಿಕ ಕಾಲ',
      malayalam: '⌛ ഗുളിക കാലം',
      marathi: '⌛ गुलिक काळ',
      gujarati: '⌛ ગુલિક કાળ',
      bengali: '⌛ গুলিক কাল',
      punjabi: '⌛ ਗੁਲਿਕ ਕਾਲ',
      odia: '⌛ ଗୁଳିକ କାଳ',
      assamese: '⌛ গুলিক কাল',
      konkani: '⌛ गुलिक काळ',
      nepali: '⌛ गुलिक काल',
      meitei: '⌛ গুলিকা কাল',
      mizo: '⌛ Gulika Kalam',
      kashmiri: '⌛ گُلِک کال',
      ladakhi: '⌛ གུ་ལི་ཀའི་དུས',
    );
  }

  static String durmuhurtham(BuildContext context) {
    return context.strings.localized(
      telugu: '🚫 దుర్ముహూర్తం',
      english: '🚫 Durmuhurtham',
      hindi: '🚫 दुर्मुहूर्त',
      tamil: '🚫 துர்முகூர்த்தம்',
      kannada: '🚫 ದುರ್ಮುಹೂರ್ತ',
      malayalam: '🚫 ദുർമുഹൂർത്തം',
      marathi: '🚫 दुर्मुहूर्त',
      gujarati: '🚫 દુરમુહૂર્ત',
      bengali: '🚫 দুর্মুহূর্ত',
      punjabi: '🚫 ਦੁਰਮੁਹੂਰਤ',
      odia: '🚫 ଦୁର୍ମୁହୂର୍ତ୍ତ',
      assamese: '🚫 দুৰ্মুহূৰ্ত',
      konkani: '🚫 दुर्मुहूर्त',
      nepali: '🚫 दुर्मुहूर्त',
      meitei: '🚫 দুর্মুহুর্থ',
      mizo: '🚫 Durmuhurtham',
      kashmiri: '🚫 دُرمُہوٗرَتھ',
      ladakhi: '🚫 ངན་པའི་དུས་ཚོད',
    );
  }

  static String varjyam(BuildContext context) {
    return context.strings.localized(
      telugu: '🛑 వర్జ్యం',
      english: '🛑 Varjyam',
      hindi: '🛑 वर्ज्यम',
      tamil: '🛑 வர்ஜ்யம்',
      kannada: '🛑 ವರ್ಜ್ಯಂ',
      malayalam: '🛑 വർജ്യം',
      marathi: '🛑 वर्ज्य',
      gujarati: '🛑 વર્જ્યમ',
      bengali: '🛑 বর্জ্যম',
      punjabi: '🛑 ਵਰਜਿਅਮ',
      odia: '🛑 ବର୍ଜ୍ୟମ୍',
      assamese: '🛑 বৰ্জ্যম',
      konkani: '🛑 वर्ज्य',
      nepali: '🛑 वर्ज्य',
      meitei: '🛑 ৱার্জ্যম',
      mizo: '🛑 Varjyam',
      kashmiri: '🛑 وَرجیَم',
      ladakhi: '🛑 སྤང་བྱའི་དུས',
    );
  }

  static String chandrashtamamAlertBody(BuildContext context) {
    return context.strings.localized(
      telugu: 'నేడు మీకు చంద్రాష్టమ ప్రభావం ఉంది. ముఖ్యమైన నిర్ణయాలు, నూతన ప్రయాణాలు వాయిదా వేయడం మంచిది.',
      english: 'Chandrashtama is active today. Consider deferring critical decisions or major travel.',
      hindi: 'आज चंद्राष्टम का प्रभाव है। महत्वपूर्ण निर्णय और नई यात्राएं टालना उचित रहेगा।',
      tamil: 'இன்று சந்திராஷ்டம தாக்கம் உள்ளது. முக்கிய முடிவுகள் மற்றும் பயணங்களை தள்ளிவைப்பது நல்லது.',
      kannada: 'ಇಂದು ಚಂದ್ರಾಷ್ಟಮ ಪ್ರಭಾವವಿದೆ. ಪ್ರಮುಖ ನಿರ್ಧಾರಗಳು ಹಾಗೂ ಹೊಸ ಪ್ರಯಾಣಗಳನ್ನು ಮುಂದೂಡುವುದು ಒಳಿತು.',
      malayalam: 'ഇന്ന് ചന്ദ്രാഷ്ടമ സ്വാധീനമുണ്ട്. പ്രധാന തീരുമാനങ്ങളും യാത്രകളും മാറ്റിവെക്കുന്നത് ഉചിതമാണ്.',
      marathi: 'आज चंद्राष्टमचा प्रभाव आहे. महत्त्वाचे निर्णय आणि नवीन प्रवास पुढे ढकलणे योग्य राहील.',
      gujarati: 'આજે ચંદ્રાષ્ટમનો પ્રભાવ છે. મહત્વપૂર્ણ નિર્ણયો અને નવી યાત્રાઓ મુલતવી રાખવી હિતાવહ છે.',
      bengali: 'আজ চন্দ্রাষ্টমের প্রভাব রয়েছে। গুরুত্বপূর্ণ সিদ্ধান্ত ও নতুন যাত্রা স্থগিত রাখা শ্রেয়।',
      punjabi: 'ਅੱਜ ਚੰਦਰਾਸ਼ਟਮ ਦਾ ਪ੍ਰਭਾਵ ਹੈ। ਅਹਿਮ ਫੈਸਲੇ ਅਤੇ ਨਵੀਆਂ ਯਾਤਰਾਵਾਂ ਟਾਲਣਾ ਬਿਹਤਰ ਰਹੇਗਾ।',
      odia: 'ଆଜି ଚନ୍ଦ୍ରାଷ୍ଟମର ପ୍ରଭାବ ରହିଛି। ଗୁରୁତ୍ୱପୂର୍ଣ୍ଣ ନିଷ୍ପତ୍ତି ଏବଂ ନୂତନ ଯାତ୍ରା ସ୍ଥଗିତ ରଖିବା ଭଲ।',
      assamese: 'আজি চন্দ্ৰাষ্টমৰ প্ৰভাৱ আছে। গুৰুত্বপূৰ্ণ সিদ্ধান্ত আৰু নতুন যাত্ৰা পিছুওৱা ভাল।',
      konkani: 'आयज चंद्राष्टम प्रभाव आसा. म्हत्वाचे निर्णय आनी नवे प्रवास फुडें धुकलप बरें.',
      nepali: 'आज चन्द्राष्टमको प्रभाव छ। महत्त्वपूर्ण निर्णय र नयाँ यात्राहरू स्थगित गर्नु उचित हुन्छ।',
      meitei: 'ঙসি চন্দরাষ্টমগী চৈথেং লৈ। মরুওইবা ৱারেপশিং অমসুং অনৌবা খোঙচৎ থিংদোকপা ফৈ।',
      mizo: 'Vawiin hian Chandrashtama nghawng a awm. Thutlukna lian leh zinna te sawn hlat a tha.',
      kashmiri: 'اَز چھُ چندرٛاشٹم اثر۔ اَہَم فٲصلہٕ تہٕ سفر مُلتوی کَرُن گۆژھ۔',
      ladakhi: 'དེ་རིང་ཟླ་བའི་ཉེན་ཚབས་ཡོད། གལ་ཆེའི་ཐག་གཅོད་དང་འགྲུལ་བཞུད་ཕྱིར་འཐེན་བྱེད་རྒྱུ་ལེགས།',
    );
  }

  static String favorableRatingLabel(BuildContext context) {
    return context.strings.localized(
      telugu: 'అనుకూలత',
      english: 'Favorable Rating',
      hindi: 'अनुकूलता',
      tamil: 'பொருத்தம்',
      kannada: 'ಅನುಕೂಲತೆ',
      malayalam: 'അനുകൂലത',
      marathi: 'अनुकूलता',
      gujarati: 'અનુકૂળતા',
      bengali: 'অনুকূলতা',
      punjabi: 'ਅਨੁਕੂਲਤਾ',
      odia: 'ଅନୁକୂଳତା',
      assamese: 'অনুকূলতা',
      konkani: 'अनुकूलता',
      nepali: 'अनुकूलता',
      meitei: 'কান্নবা',
      mizo: 'Tha',
      kashmiri: 'مَوافق',
      ladakhi: 'འོས་བབས',
    );
  }

  static String generalOverviewSection(BuildContext context) {
    return context.strings.localized(
      telugu: '🌟 సాధారణ ఫలితం',
      english: '🌟 General Overview',
      hindi: '🌟 सामान्य फल',
      tamil: '🌟 பொது பலன்',
      kannada: '🌟 ಸಾಮಾನ್ಯ ಫಲಿತಾಂಶ',
      malayalam: '🌟 പൊതുഫലം',
      marathi: '🌟 सामान्य फळ',
      gujarati: '🌟 સામાન્ય ફળ',
      bengali: '🌟 সাধারণ ফলাফল',
      punjabi: '🌟 ਆਮ ਫਲ',
      odia: '🌟 ସାଧାରଣ ଫଳାଫଳ',
      assamese: '🌟 সাধাৰণ ফল',
      konkani: '🌟 सामान्य फळ',
      nepali: '🌟 सामान्य फल',
      meitei: '🌟 অপুনবা মহৈ',
      mizo: '🌟 Tlangpui chanchin',
      kashmiri: '🌟 عام اثر',
      ladakhi: '🌟 སྤྱིའི་འབྲས་བུ',
    );
  }

  static String careerSection(BuildContext context) {
    return context.strings.localized(
      telugu: '💼 ఉద్యోగం & వ్యాపారం',
      english: '💼 Career & Business',
      hindi: '💼 नौकरी और व्यवसाय',
      tamil: '💼 தொழில் மற்றும் வியாபாரம்',
      kannada: '💼 ಉದ್ಯೋಗ ಮತ್ತು ವ್ಯವಹಾರ',
      malayalam: '💼 തൊഴിലും ബിസിനസും',
      marathi: '💼 नोकरी आणि व्यवसाय',
      gujarati: '💼 નોકરી અને વેપાર',
      bengali: '💼 চাকরি ও ব্যবসা',
      punjabi: '💼 ਨੌਕਰੀ ਅਤੇ ਕਾਰੋਬਾਰ',
      odia: '💼 ଚାକିରି ଏବଂ ବ୍ୟବସାୟ',
      assamese: '💼 চাকৰি আৰু ব্যৱসায়',
      konkani: '💼 नोकरी आनी वेपार',
      nepali: '💼 जागिर र व्यवसाय',
      meitei: '💼 থবক অমসুং ললোন-ইতিক',
      mizo: '💼 Hna leh Sumdawnna',
      kashmiri: '💼 نوکری تہٕ کٲروبار',
      ladakhi: '💼 ལས་ཀ་དང་ཚོང་ལས',
    );
  }

  static String wealthSection(BuildContext context) {
    return context.strings.localized(
      telugu: '💰 ధన లాభం & ఆర్థికం',
      english: '💰 Wealth & Finance',
      hindi: '💰 धन लाभ और वित्त',
      tamil: '💰 தன லாபம் மற்றும் நிதி',
      kannada: '💰 ಧನ ಲಾಭ ಮತ್ತು ಆರ್ಥಿಕತೆ',
      malayalam: '💰 ധനലാഭവും സാമ്പത്തികവും',
      marathi: '💰 धनलाभ आणि वित्त',
      gujarati: '💰 ધન લાભ અને નાણાંકીય',
      bengali: '💰 ধন লাভ ও অর্থ',
      punjabi: '💰 ਧਨ ਲਾਭ ਅਤੇ ਵਿੱਤ',
      odia: '💰 ଧନ ଲାଭ ଏବଂ ଆର୍ଥିକ',
      assamese: '💰 ধন লাভ আৰু বিত্ত',
      konkani: '💰 धनलाभ आनी अर्थिक',
      nepali: '💰 धन लाभ र वित्त',
      meitei: '💰 শেন্থোক অমসুং শেল-থুম',
      mizo: '💰 Sum leh Pai',
      kashmiri: '💰 مالی حالت تہٕ نَفَہ',
      ladakhi: '💰 ནོར་དཔལ་འབྱོར',
    );
  }

  static String familySection(BuildContext context) {
    return context.strings.localized(
      telugu: '🏠 కుటుంబం & ఆరోగ్యం',
      english: '🏠 Family & Health',
      hindi: '🏠 परिवार और स्वास्थ्य',
      tamil: '🏠 குடும்பம் மற்றும் ஆரோக்கியம்',
      kannada: '🏠 ಕುಟುಂಬ ಮತ್ತು ಆರೋಗ್ಯ',
      malayalam: '🏠 കുടുംബവും ആരോഗ്യവും',
      marathi: '🏠 कुटुंब आणि आरोग्य',
      gujarati: '🏠 પરિવાર અને સ્વાસ્થ્ય',
      bengali: '🏠 পরিবার ও স্বাস্থ্য',
      punjabi: '🏠 ਪਰਿਵਾਰ ਅਤੇ ਸਿਹਤ',
      odia: '🏠 ପରିବାର ଏବଂ ସ୍ୱାସ୍ଥ୍ୟ',
      assamese: '🏠 পৰিয়াল আৰু স্বাস্থ্য',
      konkani: '🏠 कुटुंब आनी भलायकी',
      nepali: '🏠 परिवार र स्वास्थ्य',
      meitei: '🏠 ইমুং অমসুং হকশেল',
      mizo: '🏠 Chhungkua leh Hriselna',
      kashmiri: '🏠 خاندانہٕ تہٕ صِحَت',
      ladakhi: '🏠 ཁྱིམ་ཚང་དང་འཕྲོད་བསྟེན',
    );
  }

  static String luckyNumber(BuildContext context) {
    return context.strings.localized(
      telugu: '🔢 లక్కీ నంబర్',
      english: '🔢 Lucky Number',
      hindi: '🔢 लकी नंबर',
      tamil: '🔢 அதிர்ஷ்ட எண்',
      kannada: '🔢 ಅದೃಷ್ಟ ಸಂಖ್ಯೆ',
      malayalam: '🔢 ഭാഗ്യ സംഖ്യ',
      marathi: '🔢 लकी नंबर',
      gujarati: '🔢 લકી નંબર',
      bengali: '🔢 শুভ সংখ্যা',
      punjabi: '🔢 ਲੱਕੀ ਨੰਬਰ',
      odia: '🔢 ଶୁଭ ସଂଖ୍ୟା',
      assamese: '🔢 শুভ সংখ্যা',
      konkani: '🔢 भाग्यवंत नंबर',
      nepali: '🔢 भाग्यशाली नम्बर',
      meitei: '🔢 লাইবাক ফবা মশিং',
      mizo: '🔢 Number vannei',
      kashmiri: '🔢 جان نمبر',
      ladakhi: '🔢 ལམ་འགྲོའི་ཨང་གྲངས',
    );
  }

  static String luckyColor(BuildContext context, [int? colorIndex]) {
    if (colorIndex != null) {
      return PanchangamAstronomicalTranslations.getColor(context, colorIndex);
    }
    return context.strings.localized(
      telugu: '🎨 లక్కీ కలర్',
      english: '🎨 Lucky Color',
      hindi: '🎨 लकी रंग',
      tamil: '🎨 அதிர்ஷ்ட நிறம்',
      kannada: '🎨 ಅದೃಷ್ಟ ಬಣ್ಣ',
      malayalam: '🎨 ഭാഗ്യ നിറം',
      marathi: '🎨 लकी रंग',
      gujarati: '🎨 લકી રંગ',
      bengali: '🎨 শুভ রঙ',
      punjabi: '🎨 ਲੱਕੀ ਰੰਗ',
      odia: '🎨 ଶୁଭ ରଙ୍ଗ',
      assamese: '🎨 শুভ ৰং',
      konkani: '🎨 भाग्यवंत रंग',
      nepali: '🎨 भाग्यशाली रङ',
      meitei: '🎨 লাইবাক ফবা মচু',
      mizo: '🎨 Rawng vannei',
      kashmiri: '🎨 جان رَنٛگ',
      ladakhi: '🎨 ལམ་འགྲོའི་ཚོན་མདོག',
    );
  }

  static String favorableDirection(BuildContext context, [int? directionIndex]) {
    if (directionIndex != null) {
      return PanchangamAstronomicalTranslations.getDirection(context, directionIndex);
    }
    return context.strings.localized(
      telugu: '🧭 అనుకూల దిశ',
      english: '🧭 Favorable Direction',
      hindi: '🧭 अनुकूल दिशा',
      tamil: '🧭 சாதகமான திசை',
      kannada: '🧭 ಅನುಕೂಲಕರ ದಿಕ್ಕು',
      malayalam: '🧭 അനുകൂല ദിശ',
      marathi: '🧭 अनुकूल दिशा',
      gujarati: '🧭 અનુકૂળ દિશા',
      bengali: '🧭 অনুকূল দিক',
      punjabi: '🧭 ਅਨੁਕੂਲ ਦਿਸ਼ਾ',
      odia: '🧭 ଅନୁକୂଳ ଦିଗ',
      assamese: '🧭 অনুকূল দিশ',
      konkani: '🧭 अनुकूल दिशा',
      nepali: '🧭 अनुकूल दिशा',
      meitei: '🧭 কান্নবা মাইকৈ',
      mizo: '🧭 Hmun tha',
      kashmiri: '🧭 جان دِش',
      ladakhi: '🧭 མཐུན་པའི་ཕྱོགས',
    );
  }

  static String dailyPrayer(BuildContext context) {
    return context.strings.localized(
      telugu: 'నేటి దైవారాధన',
      english: 'Daily Prayer',
      hindi: 'आज की पूजा',
      tamil: 'இன்றைய வழிபாடு',
      kannada: 'ಇಂದಿನ ದೇವತಾ ಆರಾಧನೆ',
      malayalam: 'ഇന്നത്തെ പ്രാർത്ഥന',
      marathi: 'आजची पूजा',
      gujarati: 'આજની પૂજા',
      bengali: 'আজকের পূজা',
      punjabi: 'ਅੱਜ ਦੀ ਪੂਜਾ',
      odia: 'ଆଜିର ଈଶ୍ୱର ଆରାଧନା',
      assamese: 'আজিৰ পূজা',
      konkani: 'आयची पूजा',
      nepali: 'आजको पूजा',
      meitei: 'ঙসিগী লাই খুরুম্বা',
      mizo: 'Vawiin ṭawngṭaina',
      kashmiri: 'اَزِچ پوٗزا',
      ladakhi: 'དེ་རིང་གི་མཆོད་པ',
    );
  }

  static String posterTitle(BuildContext context) {
    return context.strings.localized(
      telugu: 'నేటి శుభ పంచాంగం & రాశి ఫలాలు',
      english: 'Daily Panchangam & Horoscope',
      hindi: 'आज का शुभ पंचांग और राशिफल',
      tamil: 'இன்றைய பஞ்சாங்கம் மற்றும் ராசி பலன்',
      kannada: 'ಇಂದಿನ ಶುಭ ಪಂಚಾಂಗ ಮತ್ತು ರಾಶಿ ಭವಿಷ್ಯ',
      malayalam: 'ഇന്നത്തെ ശുഭ പഞ്ചാംഗവും രാശിഫലവും',
      marathi: 'आजचे शुभ पंचांग आणि राशी भविष्य',
      gujarati: 'આજનું શુભ પંચાંગ અને રાશિફળ',
      bengali: 'আজকের শুভ পঞ্চাঙ্গ ও রাশিফল',
      punjabi: 'ਅੱਜ ਦਾ ਸ਼ੁਭ ਪੰਚਾਂਗ ਅਤੇ ਰਾਸ਼ੀਫਲ',
      odia: 'ଆଜିର ଶୁଭ ପଞ୍ଚାଙ୍ଗ ଏବଂ ରାଶିଫଳ',
      assamese: 'আজিৰ শুভ পঞ্চাঙ্গ আৰু ৰাশিফল',
      konkani: 'आयचें शुभ पंचांग आनी राशीभविष्य',
      nepali: 'आजको शुभ पञ्चाङ्ग र राशिफल',
      meitei: 'ঙসিগী অফবা পনচাং অমসুং রাসিফল',
      mizo: 'Vawiin Panchangam leh Horoscope',
      kashmiri: 'اَزُک شُبھ پنچانگ تہٕ راشِ پھل',
      ladakhi: 'དེ་རིང་གི་ལོ་ཐོ་དང་སྐར་རྩིས',
    );
  }

  static String posterFooter(BuildContext context) {
    return context.strings.localized(
      telugu: 'Mana Poster App • డౌన్‌లోడ్ చేయండి',
      english: 'Mana Poster App • Download Now',
      hindi: 'Mana Poster App • अभी डाउनलोड करें',
      tamil: 'Mana Poster App • பதிவிறக்கவும்',
      kannada: 'Mana Poster App • ಡೌನ್‌ಲೋಡ್ ಮಾಡಿ',
      malayalam: 'Mana Poster App • ഡൗൺലോഡ് ചെയ്യുക',
      marathi: 'Mana Poster App • डाउनलोड करा',
      gujarati: 'Mana Poster App • ડાઉનલોડ કરો',
      bengali: 'Mana Poster App • ডাউনলোড করুন',
      punjabi: 'Mana Poster App • ਡਾਊਨਲੋਡ ਕਰੋ',
      odia: 'Mana Poster App • ଡାଉନଲୋଡ୍ କରନ୍ତୁ',
      assamese: 'Mana Poster App • ডাউনলোড কৰক',
      konkani: 'Mana Poster App • डाऊनलोड करात',
      nepali: 'Mana Poster App • डाउनलोड गर्नुहोस्',
      meitei: 'Mana Poster App • দাউনলোদ তৌবীয়ু',
      mizo: 'Mana Poster App • Download rawh',
      kashmiri: 'Mana Poster App • ڈاوُنلوڈ کٔرِو',
      ladakhi: 'Mana Poster App • ཕབ་ལེན་གནང་',
    );
  }

  static String currentAreaPlaceholder(BuildContext context) {
    return context.strings.localized(
      telugu: 'ప్రస్తుత ప్రాంతం',
      english: 'Current Location',
      hindi: 'वर्तमान स्थान',
      tamil: 'தற்போதைய இடம்',
      kannada: 'ಪ್ರಸ್ತುತ ಸ್ಥಳ',
      malayalam: 'നിലവിലെ സ്ഥലം',
      marathi: 'सध्याचे स्थान',
      gujarati: 'વર્તમાન સ્થળ',
      bengali: 'বর্তমান অবস্থান',
      punjabi: 'ਮੌਜੂਦਾ ਸਥਾਨ',
      odia: 'ବର୍ତ୍ତମାନର ସ୍ଥାନ',
      assamese: 'বৰ্তমানৰ স্থান',
      konkani: 'सद्याचो जागो',
      nepali: 'हालको स्थान',
      meitei: 'হৌজিক্কী মফম',
      mizo: 'Awmmekna hmun',
      kashmiri: 'مَوجوٗدٕ جاے',
      ladakhi: 'ད་ལྟའི་གནས་ཡུལ',
    );
  }

    static int _rasiNameToIndex(String name) {
    const names = [
      'మేషం', 'వృషభం', 'మిథునం', 'కర్కాటకం', 'సింహం', 'కన్య',
      'తుల', 'వృశ్చికం', 'ధనుస్సు', 'మకరం', 'కుంభం', 'మీనం'
    ];
    const enNames = [
      'aries', 'taurus', 'gemini', 'cancer', 'leo', 'virgo',
      'libra', 'scorpio', 'sagittarius', 'capricorn', 'aquarius', 'pisces'
    ];
    final trimmed = name.trim().toLowerCase();
    final enIdx = enNames.indexOf(trimmed);
    if (enIdx != -1) return enIdx;
    final teIdx = names.indexOf(name.trim());
    if (teIdx != -1) return teIdx;
    return 0;
  }

  static String rasiName(BuildContext context, int rasiIndex) =>
      PanchangamAstronomicalTranslations.getRasi(context, rasiIndex);

  static String rasiTitle(BuildContext context, dynamic rasi, [String? rasiEnglish]) {
    final int index = rasi is int ? rasi : (rasiEnglish != null ? _rasiNameToIndex(rasiEnglish) : (rasi is String ? _rasiNameToIndex(rasi) : 0));
    final locRasi = rasiName(context, index);
    return context.strings.localized(
      telugu: '$locRasi రాశి',
      english: locRasi,
      hindi: '$locRasi राशि',
      tamil: '$locRasi ராசி',
      kannada: '$locRasi ರಾಶಿ',
      malayalam: '$locRasi രാശി',
      marathi: '$locRasi रास',
      gujarati: '$locRasi રાશિ',
      bengali: '$locRasi রাশি',
      punjabi: '$locRasi ਰਾਸ਼ੀ',
      odia: '$locRasi ରାଶି',
      assamese: '$locRasi ৰাশি',
      konkani: '$locRasi रास',
      nepali: '$locRasi राशि',
      meitei: '$locRasi রাসি',
      mizo: locRasi,
      kashmiri: '$locRasi راشِ',
      ladakhi: '$locRasi རཱཤི',
    );
  }

  static String rasiDailyHoroscope(BuildContext context, dynamic rasi) {
    final int index = rasi is int ? rasi : (rasi is String ? _rasiNameToIndex(rasi) : 0);
    final locRasi = rasiName(context, index);
    return context.strings.localized(
      telugu: '$locRasi రాశి దినఫలం',
      english: '$locRasi Daily Horoscope',
      hindi: '$locRasi दैनिक राशिफल',
      tamil: '$locRasi தினசரி ராசிபலன்',
      kannada: '$locRasi ದಿನ ಭವಿಷ್ಯ',
      malayalam: '$locRasi ദിവസേനയുള്ള രാശിഫലം',
      marathi: '$locRasi दैनिक राशीभविष्य',
      gujarati: '$locRasi દૈનિક રાશિફળ',
      bengali: '$locRasi দৈনিক রাশিফল',
      punjabi: '$locRasi ਰੋਜ਼ਾਨਾ ਰਾਸ਼ੀਫਲ',
      odia: '$locRasi ଦୈନିକ ରାଶିଫଳ',
      assamese: '$locRasi দৈনিক ৰাশিফল',
      konkani: '$locRasi दिसाळें राशीभविष्य',
      nepali: '$locRasi दैनिक राशिफल',
      meitei: '$locRasi নুমিৎ খুদিংগী রাসিফল',
      mizo: '$locRasi Daily Horoscope',
      kashmiri: '$locRasi روزانہ راشِ پھل',
      ladakhi: '$locRasi ཉིན་རེའི་སྐར་རྩིས',
    );
  }

static String detectingLocationTitle(BuildContext context) {
    return context.strings.localized(
      telugu: '📍 మీ రియల్ లొకేషన్‌ను గుర్తిస్తున్నాం...',
      english: '📍 Detecting your live GPS location...',
      hindi: '📍 आपका वास्तविक स्थान खोजा जा रहा है...',
      tamil: '📍 உங்கள் நேரலை இருப்பிடம் கண்டறியப்படுகிறது...',
      kannada: '📍 ನಿಮ್ಮ ನೈಜ ಸ್ಥಳವನ್ನು ಗುರುತಿಸಲಾಗುತ್ತಿದೆ...',
      malayalam: '📍 നിങ്ങളുടെ യഥാർത്ഥ ലൊക്കേഷൻ കണ്ടെത്തുന്നു...',
      marathi: '📍 तुमचे अचूक स्थान शोधत आहोत...',
      gujarati: '📍 તમારું વાસ્તવિક સ્થાન શોધાઈ રહ્યું છે...',
      bengali: '📍 আপনার লাইভ অবস্থান শনাক্ত করা হচ্ছে...',
      punjabi: '📍 ਤੁਹਾਡਾ ਅਸਲ ਸਥਾਨ ਲੱਭਿਆ ਜਾ ਰਿਹਾ ਹੈ...',
      odia: '📍 ଆପଣଙ୍କ ପ୍ରକୃତ ସ୍ଥାନ ଚିହ୍ନଟ କରାଯାଉଛି...',
      assamese: '📍 আপোনাৰ প্ৰকৃত স্থান চিনাক্ত কৰা হৈছে...',
      konkani: '📍 तुमचें खरें स्थान सोदतात...',
      nepali: '📍 तपाईंको वास्तविक स्थान पत्ता लगाइँदैछ...',
      meitei: '📍 নহাক্কী অশেংবা মফম থিদোক্লি...',
      mizo: '📍 I awmna hmun diktak zawn mek a ni...',
      kashmiri: '📍 تُہنٛز صٔحیح جاے لَبنہٕ خٲطِر کوشِش...',
      ladakhi: '📍 ཁྱེད་རང་གི་ངོ་མའི་གནས་ཡུལ་འཚོལ་བཞིན་པ...',
    );
  }

  static String detectingLocationSubtitle(BuildContext context) {
    return context.strings.localized(
      telugu: 'ఖచ్చితమైన సూర్యోదయం మరియు శుభ ముహూర్తాల గణన కోసం...',
      english: 'Computing precise sunrise and auspicious muhurthams...',
      hindi: 'सटीक सूर्योदय और शुभ मुहूर्त की गणना के लिए...',
      tamil: 'துல்லியமான சூரிய உதயம் மற்றும் சுப முகூர்த்தங்களை கணக்கிட...',
      kannada: 'ನಿಖರವಾದ ಸೂರ್ಯೋದಯ ಮತ್ತು ಶುಭ ಮುಹೂರ್ತಗಳ ಲೆಕ್ಕಾಚಾರಕ್ಕಾಗಿ...',
      malayalam: 'കൃത്യമായ സൂര്യോദയവും ശുഭ മുഹൂർത്തങ്ങളും കണക്കാക്കാൻ...',
      marathi: 'अचूक सूर्योदय आणि शुभ मुहूर्तांची गणना करण्यासाठी...',
      gujarati: 'ચોક્કસ સૂર્યોદય અને શુભ મુહૂર્તની ગણતરી માટે...',
      bengali: 'সঠিক সূর্যোদয় ও শুভ মুহূর্ত গণনার জন্য...',
      punjabi: 'ਸਹੀ ਸੂਰਜ ਚੜ੍ਹਨ ਅਤੇ ਸ਼ੁਭ ਸਮੇਂ ਦੀ ਗਣਨਾ ਲਈ...',
      odia: 'ସଠିକ୍ ସୂର୍ଯ୍ୟୋଦୟ ଏବଂ ଶୁଭ ମୁହୂର୍ତ୍ତ ଗଣନା ପାଇଁ...',
      assamese: 'সঠিক সূৰ্যোদয় আৰু শুভ মুহূৰ্ত গণনাৰ বাবে...',
      konkani: 'योग्य सूर्योदय आनी शुभ मुहूर्त मेजपा खातीर...',
      nepali: 'सटीक सूर्योदय र शुभ मुहूर्त गणनाका लागि...',
      meitei: 'চুম্না নুমিত থোকপা অমসুং শুভা মুহূর্ত লৈনবা...',
      mizo: 'Panchangam leh hun tha diktak chhut nan...',
      kashmiri: 'صٔحیح طُلوٗع تہٕ جان وَقٕت حِساب کَرنہٕ خٲطِر...',
      ladakhi: 'ཉི་ཤར་དང་བཟང་པོའི་དུས་ཚོད་བརྩི་ཕྱིར...',
    );
  }

  static String locationRequiredTitle(BuildContext context) {
    return context.strings.localized(
      telugu: '📍 లొకేషన్ వివరాలు అవసరం',
      english: '📍 Location Details Required',
      hindi: '📍 स्थान विवरण आवश्यक है',
      tamil: '📍 இருப்பிட விவரங்கள் தேவை',
      kannada: '📍 ಸ್ಥಳದ ವಿವರಗಳು ಅಗತ್ಯವಿದೆ',
      malayalam: '📍 ലൊക്കേഷൻ വിവരങ്ങൾ ആവശ്യമാണ്',
      marathi: '📍 स्थान तपशील आवश्यक आहे',
      gujarati: '📍 સ્થાનની વિગતો જરૂરી છે',
      bengali: '📍 অবস্থানের বিবরণ প্রয়োজন',
      punjabi: '📍 ਸਥਾਨ ਦੇ ਵੇਰਵੇ ਲੋੜੀਂਦੇ ਹਨ',
      odia: '📍 ସ୍ଥାନ ବିବରଣୀ ଆବଶ୍ୟକ',
      assamese: '📍 স্থানৰ বিৱৰণ প্ৰয়োজন',
      konkani: '📍 स्थान तपशील जाय',
      nepali: '📍 स्थान विवरण आवश्यक छ',
      meitei: '📍 মফমগী অকুপ্পা মরোল দরকার লৈ',
      mizo: '📍 Awmna hmun hriat a ngai',
      kashmiri: '📍 جاے ہِنٛز تفصیل ضۆروٗری',
      ladakhi: '📍 ས་གནས་ཀྱི་གནས་ཚུལ་དགོས',
    );
  }

  static String locationRequiredDesc(BuildContext context) {
    return context.strings.localized(
      telugu: 'మీ ప్రాంతానికి ఖచ్చితమైన సూర్యోదయం, రాహుకాలం, మరియు శుభ ముహూర్తాలను గణించడానికి మీ డివైస్ GPS లేదా మీ ఊరి పేరు అవసరం.',
      english: 'Your device GPS or town name is required to compute precise sunrise, Rahu Kalam, and auspicious muhurthams for your exact area.',
      hindi: 'आपके क्षेत्र के लिए सटीक सूर्योदय, राहुकाल और शुभ मुहूर्त की गणना के लिए आपके डिवाइस जीपीएस या शहर के नाम की आवश्यकता है।',
      tamil: 'உங்கள் பகுதிக்கான சரியான சூரிய உதயம் மற்றும் முஹூர்த்தங்களை கணக்கிட ஜிபிஎஸ் அல்லது ஊர் பெயர் தேவை.',
      kannada: 'ನಿಮ್ಮ ಪ್ರದೇಶದ ಸೂರ್ಯೋದಯ ಮತ್ತು ಮುಹೂರ್ತಗಳನ್ನು ಲೆಕ್ಕಹಾಕಲು ಜಿಪಿಎಸ್ ಅಥವಾ ಊರಿನ ಹೆಸರು ಅಗತ್ಯವಿದೆ.',
      malayalam: 'നിങ്ങളുടെ പ്രദേശത്തെ കൃത്യമായ സൂര്യോദയവും മുഹൂർത്തങ്ങളും കണക്കാക്കാൻ ലൊക്കേഷൻ ആവശ്യമാണ്.',
      marathi: 'तुमच्या भागातील अचूक सूर्योदय आणि मुहूर्त काढण्यासाठी स्थान आवश्यक आहे.',
      gujarati: 'તમારા વિસ્તારના સૂર્યોદય અને મુહૂર્તની ગણતરી માટે જીપીએસ અથવા શહેરનું નામ જરૂરી છે.',
      bengali: 'আপনার এলাকার সঠিক সূর্যোদয় ও মুহূর্ত গণনার জন্য জিপিএস বা শহরের নাম প্রয়োজন।',
      punjabi: 'ਤੁਹਾਡੇ ਖੇਤਰ ਲਈ ਸਹੀ ਸਮੇਂ ਦੀ ਗਣਨਾ ਲਈ ਜੀਪੀਐਸ ਜਾਂ ਸ਼ਹਿਰ ਦਾ ਨਾਂ ਲੋੜੀਂਦਾ ਹੈ।',
      odia: 'ଆପଣଙ୍କ ଅଞ୍ଚଳ ପାଇଁ ସଠିକ୍ ସୂର୍ଯ୍ୟୋଦୟ ଓ ମୁହୂର୍ତ୍ତ ଗଣନା ପାଇଁ ସ୍ଥାନ ଆବଶ୍ୟକ।',
      assamese: 'আপোনাৰ অঞ্চলৰ সঠিক সময় গণনাৰ বাবে স্থানৰ প্ৰয়োজন।',
      konkani: 'तुमच्या वाठारा खातीर योग्य वेळ मेजपा खातीर स्थान जाय.',
      nepali: 'तपाईंको क्षेत्रको लागि सही समय गणना गर्न स्थान आवश्यक छ।',
      meitei: 'নহাক্কী মফমগী মতম লৈনবা জিপিএস দরকার লৈ।',
      mizo: 'I awmna hmuna hun diktak chhut nan location a ngai.',
      kashmiri: 'تُہنٛزِ جاے ہُنٛد صٔحیح وَقٕت کَڈنہٕ خٲطِر جاے ضۆروٗری۔',
      ladakhi: 'ཁྱེད་རང་གི་ས་གནས་ཀྱི་དུས་ཚོད་བརྩི་ཕྱིར་ས་གནས་དགོས།',
    );
  }

  static String detectGpsButton(BuildContext context) {
    return context.strings.localized(
      telugu: '📍 నా రియల్ GPS లొకేషన్ గుర్తించు',
      english: '📍 Detect My Live GPS Location',
      hindi: '📍 मेरा लाइव जीपीएस खोजें',
      tamil: '📍 நேரலை ஜிபிஎஸ் கண்டறி',
      kannada: '📍 ಲೈವ್ ಜಿಪಿಎಸ್ ಗುರುತಿಸಿ',
      malayalam: '📍 തത്സമയ ജിപിഎസ് കണ്ടെത്തുക',
      marathi: '📍 थेट जीपीएस शोधा',
      gujarati: '📍 લાઈવ જીપીએસ શોધો',
      bengali: '📍 লাইভ জিপিএস শনাক্ত করুন',
      punjabi: '📍 ਲਾਈਵ ਜੀਪੀਐਸ ਲੱਭੋ',
      odia: '📍 ଲାଇଭ୍ ଜିପିଏସ୍ ଚିହ୍ନଟ କରନ୍ତୁ',
      assamese: '📍 লাইভ জিপিএছ চিনাক্ত কৰক',
      konkani: '📍 थेट जीपीएस सोदात',
      nepali: '📍 प्रत्यक्ष जीपीएस पत्ता लगाउनुहोस्',
      meitei: '📍 লাইভ জিপিএস থিদোকপীয়ু',
      mizo: '📍 Live GPS hmang rawh',
      kashmiri: '📍 لایِو جی پی ایس لَبِو',
      ladakhi: '📍 ལམ་སེང་གི་ཇི་པི་ཨེས་འཚོལ',
    );
  }

  static String searchCityButton(BuildContext context) {
    return context.strings.localized(
      telugu: '🔍 ఊరు / నగరం పేరు వెతకండి',
      english: '🔍 Search Town / City',
      hindi: '🔍 शहर या गाँव खोजें',
      tamil: '🔍 நகரம் அல்லது கிராமம் தேடவும்',
      kannada: '🔍 ಊರು ಅಥವಾ ನಗರ ಹುಡುಕಿ',
      malayalam: '🔍 നഗരമോ ഗ്രാമമോ തിരയുക',
      marathi: '🔍 शहर किंवा गाव शोधा',
      gujarati: '🔍 શહેર અથવા ગામ શોધો',
      bengali: '🔍 শহর বা গ্রাম খুঁজুন',
      punjabi: '🔍 ਸ਼ਹਿਰ ਜਾਂ ਪਿੰਡ ਲੱਭੋ',
      odia: '🔍 ସହର କିମ୍ବା ଗ୍ରାମ ଖୋଜନ୍ତୁ',
      assamese: '🔍 চহৰ বা গাঁও বিচাৰক',
      konkani: '🔍 शहार वा गांव सोदात',
      nepali: '🔍 शहर वा गाउँ खोज्नुहोस्',
      meitei: '🔍 সহর নত্রগা খুঙ্গং থিবীয়ু',
      mizo: '🔍 Khua emaw Veng zawnna',
      kashmiri: '🔍 شَہَر یا گام ژھارِو',
      ladakhi: '🔍 གྲོང་ཁྱེར་རམ་གྲོང་གསེབ་འཚོལ',
    );
  }

  static String searchCityHint(BuildContext context) {
    return context.strings.localized(
      telugu: 'మీ ఊరు లేదా నగరం పేరు టైప్ చేయండి...',
      english: 'Type town or city name (e.g. Ongole, Dallas)...',
      hindi: 'अपने शहर या गाँव का नाम लिखें...',
      tamil: 'நகரம் அல்லது ஊர் பெயரை உள்ளிடவும்...',
      kannada: 'ನಿಮ್ಮ ಊರು ಅಥವಾ ನಗರದ ಹೆಸರನ್ನು ಟೈಪ್ ಮಾಡಿ...',
      malayalam: 'നഗരത്തിന്റെയോ ഗ്രാമത്തിന്റെയോ പേര് നൽകുക...',
      marathi: 'तुमच्या शहराचे किंवा गावाचे नाव टाईप करा...',
      gujarati: 'તમારા શહેર અથવા ગામનું નામ લખો...',
      bengali: 'আপনার শহর বা গ্রামের নাম লিখুন...',
      punjabi: 'ਆਪਣੇ ਸ਼ਹਿਰ ਜਾਂ ਪਿੰਡ ਦਾ ਨਾਂ ਦਰਜ ਕਰੋ...',
      odia: 'ଆପଣଙ୍କ ସହର କିମ୍ବା ଗ୍ରାମର ନାମ ଲେଖନ୍ତୁ...',
      assamese: 'আপোনাৰ চহৰ বা গাঁৱৰ নাম লিখক...',
      konkani: 'तुमच्या शहाराचें नांव बरयात...',
      nepali: 'आफ्नो शहर वा गाउँको नाम लेख्नुहोस्...',
      meitei: 'নহাক্কী সহরগী মমিং ইবীয়ু...',
      mizo: 'I awmna khaw hming chhu rawh...',
      kashmiri: 'پَنُن شَہَر یا گامُک ناو لؠکھِو...',
      ladakhi: 'གྲོང་ཁྱེར་གྱི་མིང་འབྲི་བ...',
    );
  }

  static String searchingLocation(BuildContext context) {
    return context.strings.localized(
      telugu: 'లొకేషన్ శోధిస్తున్నాం...',
      english: 'Searching location...',
      hindi: 'स्थान खोजा जा रहा है...',
      tamil: 'இருப்பிடம் தேடப்படுகிறது...',
      kannada: 'ಸ್ಥಳ ಹುಡುಕಲಾಗುತ್ತಿದೆ...',
      malayalam: 'ലൊക്കേഷൻ തിരയുന്നു...',
      marathi: 'स्थान शोधत आहोत...',
      gujarati: 'સ્થાન શોધાઈ રહ્યું છે...',
      bengali: 'অবস্থান খোঁজা হচ্ছে...',
      punjabi: 'ਸਥਾਨ ਲੱਭਿਆ ਜਾ ਰਿਹਾ ਹੈ...',
      odia: 'ସ୍ଥାନ ଖୋଜାଯାଉଛି...',
      assamese: 'স্থান বিচৰা হৈছে...',
      konkani: 'स्थान सोदतात...',
      nepali: 'स्थान खोजिँदैछ...',
      meitei: 'মফম থিরি...',
      mizo: 'Hmun zawn mek a ni...',
      kashmiri: 'جاے ژھارنہٕ چَھ یِوان...',
      ladakhi: 'ས་གནས་འཚོལ་བཞིན་པ...',
    );
  }

  static String noLocationFound(BuildContext context) {
    return context.strings.localized(
      telugu: 'ఈ పేరుతో లొకేషన్ దొరకలేదు, దయచేసి పేరు సరిచూసి మళ్లీ ప్రయత్నించండి.',
      english: 'No location found for this name. Please check spelling and try again.',
      hindi: 'इस नाम का कोई स्थान नहीं मिला। कृपया दोबारा प्रयास करें।',
      tamil: 'இருப்பிடம் கிடைக்கவில்லை. மீண்டும் முயற்சிக்கவும்.',
      kannada: 'ಸ್ಥಳ ಕಂಡುಬಂದಿಲ್ಲ. ದಯವಿಟ್ಟು ಮತ್ತೊಮ್ಮೆ ಪ್ರಯತ್ನಿಸಿ.',
      malayalam: 'ലൊക്കേഷൻ കണ്ടെത്താനായില്ല. വീണ്ടും ശ്രമിക്കുക.',
      marathi: 'स्थान सापडले नाही. कृपया पुन्हा प्रयत्न करा.',
      gujarati: 'સ્થાન મળ્યું નથી. ફરી પ્રયાસ કરો.',
      bengali: 'কোন অবস্থান পাওয়া যায়নি। আবার চেষ্টা করুন।',
      punjabi: 'ਕੋਈ ਸਥਾਨ ਨਹੀਂ ਮਿਲਿਆ। ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।',
      odia: 'କୌଣସି ସ୍ଥାନ ମିଳିଲା ନାହିଁ। ପୁନର୍ବାର ଚେଷ୍ଟା କରନ୍ତୁ।',
      assamese: 'কোনো স্থান পোৱা নগ’ল। পুনৰ চেষ্টা কৰক।',
      konkani: 'स्थान मेळ्ळें ना. परत यत्न करात.',
      nepali: 'कुनै स्थान फेला परेन। पुन: प्रयास गर्नुहोस्।',
      meitei: 'মফম ফংদে। অমুক্কা হন্না হোৎনবীয়ু।',
      mizo: 'Hmun hmuh a ni lo. Khawngaihin ti nawn leh rawh.',
      kashmiri: 'کانٛہہ جاے مِلیے نَہ۔ دُبارٕ کوشِش کٔرِو۔',
      ladakhi: 'ས་གནས་མ་རྙེད། ཡང་བསྐྱར་འབད་བརྩོན་གནང་རོགས།',
    );
  }

  static String selectLocation(BuildContext context) {
    return context.strings.localized(
      telugu: 'లొకేషన్ ఎంచుకోండి',
      english: 'Select Location',
      hindi: 'स्थान चुनें',
      tamil: 'இருப்பிடத்தைத் தேர்ந்தெடுக்கவும்',
      kannada: 'ಸ್ಥಳವನ್ನು ಆಯ್ಕೆಮಾಡಿ',
      malayalam: 'സ്ഥലം തിരഞ്ഞെടുക്കുക',
      marathi: 'स्थान निवडा',
      gujarati: 'સ્થાન પસંદ કરો',
      bengali: 'অবস্থান নির্বাচন করুন',
      punjabi: 'ਸਥਾਨ ਚੁਣੋ',
      odia: 'ସ୍ଥାନ ବାଛନ୍ତୁ',
      assamese: 'স্থান বাছক',
      konkani: 'स्थान वेंचून काढा',
      nepali: 'स्थान चयन गर्नुहोस्',
      meitei: 'মফম খনবীয়ু',
      mizo: 'Hmun thlang rawh',
      kashmiri: 'جاے ژآرو',
      ladakhi: 'ས་གནས་འདེམས་པ',
    );
  }

  static String audioMuteTooltip(BuildContext context) {
    return context.strings.localized(
      telugu: 'భక్తి సంగీతం ఆపండి (Mute)',
      english: 'Mute Spiritual Audio',
      hindi: 'भक्ति संगीत बंद करें',
      tamil: 'பக்தி இசையை முடக்கு',
      kannada: 'ಭಕ್ತಿ ಸಂಗೀತ ನಿಲ್ಲಿಸಿ',
      malayalam: 'ഭക്തി സംഗീതം നിശബ്ദമാക്കുക',
      marathi: 'भक्ती संगीत बंद करा',
      gujarati: 'ભક્તિ સંગીત બંધ કરો',
      bengali: 'ভক্তি সঙ্গীত বন্ধ করুন',
      punjabi: 'ਭਗਤੀ ਸੰਗੀਤ ਬੰਦ ਕਰੋ',
      odia: 'ଭକ୍ତି ସଙ୍ଗୀତ ବନ୍ଦ କରନ୍ତୁ',
      assamese: 'ভক্তি সঙ্গীত বন্ধ কৰক',
      konkani: 'भक्ती संगीत बंद करात',
      nepali: 'भक्ति संगीत बन्द गर्नुहोस्',
      meitei: 'ভক্তিসঙ্গীত থিংবীয়ু',
      mizo: 'Pathian hla ti tawp rawh',
      kashmiri: 'بَھگتی موٗسیٖقی کٔرِو بَند',
      ladakhi: 'དད་པའི་རོལ་མོ་ཁ་བསྡུམས',
    );
  }

  static String audioPlayTooltip(BuildContext context) {
    return context.strings.localized(
      telugu: 'భక్తి సంగీతం ప్లే చేయండి (Play)',
      english: 'Play Spiritual Audio',
      hindi: 'भक्ति संगीत चलाएं',
      tamil: 'பக்தி இசையை இயக்கு',
      kannada: 'ಭಕ್ತಿ ಸಂಗೀತ ಪ್ಲೇ ಮಾಡಿ',
      malayalam: 'ഭക്തി സംഗീതം കേൾക്കുക',
      marathi: 'भक्ती संगीत सुरू करा',
      gujarati: 'ભક્તિ સંગીત ચાલુ કરો',
      bengali: 'ভক্তি সঙ্গীত চালান',
      punjabi: 'ਭਗਤੀ ਸੰਗੀਤ ਚਲਾਓ',
      odia: 'ଭକ୍ତି ସଙ୍ଗୀତ ଚଲାନ୍ତୁ',
      assamese: 'ভক্তি সঙ্গীত চলাওক',
      konkani: 'भक्ती संगीत सुरू करात',
      nepali: 'भक्ति संगीत बजाउनुहोस्',
      meitei: 'ভক্তিসঙ্গীত খোয়াহল্লু',
      mizo: 'Pathian hla play rawh',
      kashmiri: 'بَھگتی موٗسیٖقی کٔرِو چالوٗ',
      ladakhi: 'དད་པའི་རོལ་མོ་གཏོང་བ',
    );
  }

  static String editDetailsTooltip(BuildContext context) {
    return context.strings.localized(
      telugu: 'వివరాలు సవరించు',
      english: 'Edit Details',
      hindi: 'विवरण संपादित करें',
      tamil: 'விவரங்களைத் திருத்தவும்',
      kannada: 'ವಿವರಗಳನ್ನು ಸಂಪಾದಿಸಿ',
      malayalam: 'വിവരങ്ങൾ തിരുത്തുക',
      marathi: 'तपशील संपादित करा',
      gujarati: 'વિગતો સંપાદિત કરો',
      bengali: 'বিবরণ সম্পাদনা করুন',
      punjabi: 'ਵੇਰਵੇ ਸੋਧੋ',
      odia: 'ବିବରଣୀ ସମ୍ପାଦନ କରନ୍ତୁ',
      assamese: 'বিৱৰণ সম্পাদনা কৰক',
      konkani: 'तपशील संपादित करात',
      nepali: 'विवरण सम्पादन गर्नुहोस्',
      meitei: 'মরোল শেমদোকপীয়ু',
      mizo: 'Thil ziah thlak rawh',
      kashmiri: 'تَفصیٖل سُمبَلِو',
      ladakhi: 'ཞིབ་ཕྲ་བཟོ་བཅོས་བྱེད',
    );
  }

  static String chandraLagna(BuildContext context) {
    return context.strings.localized(
      telugu: 'చంద్ర లగ్నం',
      english: 'Chandra Lagna',
      hindi: 'चन्द्र लग्न',
      tamil: 'சந்திர லக்னம்',
      kannada: 'ಚಂದ್ರ ಲಗ್ನ',
      malayalam: 'ചന്ദ്ര ലഗ്നം',
      marathi: 'चंद्र लग्न',
      gujarati: 'ચંદ્ર લગ્ન',
      bengali: 'চন্দ্র লগ্ন',
      punjabi: 'ਚੰਦਰ ਲਗਨ',
      odia: 'ଚନ୍ଦ୍ର ଲଗ୍ନ',
      assamese: 'চন্দ্ৰ লগ্ন',
      konkani: 'चंद्र लग्न',
      nepali: 'चन्द्र लग्न',
      meitei: 'চন্দ্র লগ্ন',
      mizo: 'Chandra Lagna',
      kashmiri: 'چَندرٛ لَگن',
      ladakhi: 'ཟླ་བའི་ལགྣ',
    );
  }

  static String dashaRemaining(BuildContext context, double years) {
    final yr = years.toStringAsFixed(1);
    return context.strings.localized(
      telugu: 'ఈ దశ ముగింపుకు ఇంకా సుమారు $yr సంవత్సరాలు ఉంది.',
      english: 'Approximately $yr years remaining in this dasha.',
      hindi: 'इस दशा की समाप्ति में लगभग $yr वर्ष शेष हैं।',
      tamil: 'இந்த தசை முடிவடைய இன்னும் சுமார் $yr ஆண்டுகள் உள்ளன.',
      kannada: 'ಈ ದಶೆ ಮುಕ್ತಾಯಕ್ಕೆ ಇನ್ನು ಸುಮಾರು $yr ವರ್ಷಗಳಿವೆ.',
      malayalam: 'ഈ ദശ അവസാനിക്കാൻ ഏകദേശം $yr വർഷങ്ങൾ ബാക്കിയുണ്ട്.',
      marathi: 'या दशेच्या समाप्तीसाठी अजून सुमारे $yr वर्षे बाकी आहेत.',
      gujarati: 'આ દશાની સમાપ્તિ માટે આશરે $yr વર્ષ બાકી છે.',
      bengali: 'এই দশার সমাপ্তির জন্য প্রায় $yr বছর বাকি রয়েছে।',
      punjabi: 'ਇਸ ਦਸ਼ਾ ਦੇ ਸਮਾਪਤ ਹੋਣ ਲਈ ਲਗਭਗ $yr ਸਾਲ ਬਾਕੀ ਹਨ।',
      odia: 'ଏହି ଦଶା ସମାପ୍ତ ହେବା ପାଇଁ ପ୍ରାୟ $yr ବର୍ଷ ବାକି ଅଛି।',
      assamese: 'এই দশা সমাপ্তিৰ বাবে প্ৰায় $yr বছৰ বাকী আছে।',
      konkani: 'ह्या दशेच्या समाप्ती खातीर सुमार $yr वर्सां बाकी आसात.',
      nepali: 'यो दशा समाप्त हुन लगभग $yr वर्ष बाँकी छ।',
      meitei: 'দসাগী মতম লোইশিনবদা চাউরাক্না চহি $yr ৱাৎলি।',
      mizo: 'He dasha tawp nan kum $yr vel a la awm.',
      kashmiri: 'یَتھ دَشا مَنٛز چھِ تَقریٖبَن $yr ؤری باقی۔',
      ladakhi: 'དུས་སྐོར་འདི་མཇུག་བསྡུ་བར་ལོ་ $yr ཙམ་ལྷག་ཡོད།',
    );
  }

  static String saturnGochara(BuildContext context) {
    return context.strings.localized(
      telugu: 'శని గోచారం (Saturn)',
      english: 'Saturn Transit (Gochara)',
      hindi: 'शनि गोचर (Saturn)',
      tamil: 'சனி பெயர்ச்சி (Saturn)',
      kannada: 'ಶನಿ ಗೋಚಾರ (Saturn)',
      malayalam: 'ശനി ഗോചാരം (Saturn)',
      marathi: 'शनी गोचर (Saturn)',
      gujarati: 'શનિ ગોચર (Saturn)',
      bengali: 'শনি গোচর (Saturn)',
      punjabi: 'ਸ਼ਨੀ ਗੋਚਰ (Saturn)',
      odia: 'ଶନି ଗୋଚର (Saturn)',
      assamese: 'শনি গোচৰ (Saturn)',
      konkani: 'शनी गोचर (Saturn)',
      nepali: 'शनि गोचर (Saturn)',
      meitei: 'শনি গোচর (Saturn)',
      mizo: 'Saturn Gochara',
      kashmiri: 'شَنی گوچَر (Saturn)',
      ladakhi: 'སྤེན་པའི་རྒྱུ་ལམ (Saturn)',
    );
  }

  static String jupiterBalam(BuildContext context) {
    return context.strings.localized(
      telugu: 'గురు బలం (Jupiter)',
      english: 'Jupiter Strength (Guru Balam)',
      hindi: 'गुरु बल (Jupiter)',
      tamil: 'குரு பலம் (Jupiter)',
      kannada: 'ಗುರು ಬಲ (Jupiter)',
      malayalam: 'ഗുരു ബലം (Jupiter)',
      marathi: 'गुरु बल (Jupiter)',
      gujarati: 'ગુરુ બળ (Jupiter)',
      bengali: 'গুরু বল (Jupiter)',
      punjabi: 'ਗੁਰੂ ਬਲ (Jupiter)',
      odia: 'ଗୁରୁ ବଳ (Jupiter)',
      assamese: 'গুৰু বল (Jupiter)',
      konkani: 'गुरु बळ (Jupiter)',
      nepali: 'गुरु बल (Jupiter)',
      meitei: 'গুরু বল (Jupiter)',
      mizo: 'Jupiter Balam',
      kashmiri: 'گُروٗ بَل (Jupiter)',
      ladakhi: 'ཕུར་བུའི་ནུས་སྟོབས (Jupiter)',
    );
  }

  static String careerWorkTitle(BuildContext context) {
    return context.strings.localized(
      telugu: '💼 ఉద్యోగం & వ్యాపారం (Career)',
      english: '💼 Career & Profession',
      hindi: '💼 करियर और व्यवसाय',
      tamil: '💼 தொழில் மற்றும் வியாபாரம்',
      kannada: '💼 ಉದ್ಯೋಗ ಮತ್ತು ವ್ಯಾಪಾರ',
      malayalam: '💼 തൊഴിലും ബിസിനസും',
      marathi: '💼 करिअर आणि व्यवसाय',
      gujarati: '💼 કારકિર્દી અને વ્યવસાય',
      bengali: '💼 ক্যারিয়ার ও ব্যবসা',
      punjabi: '💼 ਕਰੀਅਰ ਅਤੇ ਕਾਰੋਬਾਰ',
      odia: '💼 ଚାକିରି ଏବଂ ବ୍ୟବସାୟ',
      assamese: '💼 কেৰিয়াৰ আৰু ব্যৱসায়',
      konkani: '💼 नोकरी आनी वेवसाय',
      nepali: '💼 करियर र व्यवसाय',
      meitei: '💼 থবক অমসুং ললোন-ইতিক',
      mizo: '💼 Hna leh Sumdawnna',
      kashmiri: '💼 پیٚشہٕ تہٕ تِجارَت',
      ladakhi: '💼 ལས་ཀ་དང་ཚོང་ལས',
    );
  }

  static String wealthFinanceTitle(BuildContext context) {
    return context.strings.localized(
      telugu: '💰 ధనం & ఆర్థికం (Finance)',
      english: '💰 Wealth & Finance',
      hindi: '💰 धन और वित्त',
      tamil: '💰 தனம் மற்றும் நிதி',
      kannada: '💰 ಧನ ಮತ್ತು ಆರ್ಥಿಕತೆ',
      malayalam: '💰 ധനവും സാമ്പത്തികവും',
      marathi: '💰 धन आणि वित्त',
      gujarati: '💰 નાણાં અને આર્થિક',
      bengali: '💰 ধন ও অর্থ',
      punjabi: '💰 ਧਨ ਅਤੇ ਵਿੱਤ',
      odia: '💰 ଧନ ଏବଂ ଆର୍ଥିକ',
      assamese: '💰 ধন আৰু বিত্ত',
      konkani: '💰 धन आनी अर्थिक',
      nepali: '💰 धन र वित्त',
      meitei: '💰 শেল-থুমগী ফিভম',
      mizo: '💰 Sum leh Pai',
      kashmiri: '💰 دَولَتھ تہٕ پۆنسہٕ',
      ladakhi: '💰 ནོར་དངུལ་དང་དཔལ་འབྱོར',
    );
  }

  static String healthWellnessTitle(BuildContext context) {
    return context.strings.localized(
      telugu: '🧘 ఆరోగ్యం & మనశ్శాంతి (Health)',
      english: '🧘 Health & Wellness',
      hindi: '🧘 स्वास्थ्य और शांति',
      tamil: '🧘 ஆரோக்கியம் மற்றும் மன அமைதி',
      kannada: '🧘 ಆರೋಗ್ಯ ಮತ್ತು ಮನಃಶಾಂತಿ',
      malayalam: '🧘 ആരോഗ്യവും സമാധാനവും',
      marathi: '🧘 आरोग्य आणि मनःशांती',
      gujarati: '🧘 આરોગ્ય અને માનસિક શાંતિ',
      bengali: '🧘 স্বাস্থ্য ও মানসিক শান্তি',
      punjabi: '🧘 ਸਿਹਤ ਅਤੇ ਮਾਨਸਿਕ ਸ਼ਾਂਤੀ',
      odia: '🧘 ସ୍ୱାସ୍ଥ୍ୟ ଏବଂ ମାନସିକ ଶାନ୍ତି',
      assamese: '🧘 স্বাস্থ্য আৰু মানসিক শান্তি',
      konkani: '🧘 भलायकी आनी मनशांती',
      nepali: '🧘 स्वास्थ्य र मनशान्ति',
      meitei: '🧘 হকশেল অমসুং শান্তিকায়বা',
      mizo: '🧘 Hriselna leh Thlamuanna',
      kashmiri: '🧘 سَہَتھ تہٕ دِلی اَمن',
      ladakhi: '🧘 འཕྲོད་བསྟེན་དང་ཞི་བདེ',
    );
  }

  static String familyRelationshipsTitle(BuildContext context) {
    return context.strings.localized(
      telugu: '👨‍👩‍👦 కుటుంబం & దాంపత్యం (Family)',
      english: '👨‍👩‍👦 Family & Relationships',
      hindi: '👨‍👩‍👦 परिवार और संबंध',
      tamil: '👨‍👩‍👦 குடும்பம் மற்றும் உறவுகள்',
      kannada: '👨‍👩‍👦 ಕುಟುಂಬ ಮತ್ತು ಬಾಂಧವ್ಯ',
      malayalam: '👨‍👩‍👦 കുടുംബവും ബന്ധങ്ങളും',
      marathi: '👨‍👩‍👦 कुटुंब आणि नातेसंबंध',
      gujarati: '👨‍👩‍👦 પરિવાર અને સંબંધો',
      bengali: '👨‍👩‍👦 পরিবার ও সম্পর্ক',
      punjabi: '👨‍👩‍👦 ਪਰਿਵਾਰ ਅਤੇ ਰਿਸ਼ਤੇ',
      odia: '👨‍👩‍👦 ପରିବାର ଏବଂ ସମ୍ପର୍କ',
      assamese: '👨‍👩‍👦 পৰিয়াল আৰু সম্পৰ্ক',
      konkani: '👨‍👩‍👦 कुटुंब आनी संबंद',
      nepali: '👨‍👩‍👦 परिवार र सम्बन्ध',
      meitei: '👨‍👩‍👦 ইমুং-মনুং অমসুং মরী',
      mizo: '👨‍👩‍👦 Chhungkua leh Inlaichinna',
      kashmiri: '👨‍👩‍👦 کُنٛبہٕ تہٕ رِشتہٕ',
      ladakhi: '👨‍👩‍👦 ཁྱིམ་ཚང་དང་འབྲེལ་བ',
    );
  }

  static String favorableTimeLabel(BuildContext context) {
    return context.strings.localized(
      telugu: 'అనుకూల సమయం: ',
      english: 'Favorable Hours: ',
      hindi: 'अनुकूल समय: ',
      tamil: 'சாதகமான நேரம்: ',
      kannada: 'ಅನುಕೂಲಕರ ಸಮಯ: ',
      malayalam: 'അനുകൂല സമയം: ',
      marathi: 'अनुकूल वेळ: ',
      gujarati: 'અનુકૂળ સમય: ',
      bengali: 'অনুকূল সময়: ',
      punjabi: 'ਅਨੁਕੂਲ ਸਮਾਂ: ',
      odia: 'ଅନୁକୂଳ ସମୟ: ',
      assamese: 'অনুকূল সময়: ',
      konkani: 'अनुकूल वेळ: ',
      nepali: 'अनुकूल समय: ',
      meitei: 'অফবা মতম: ',
      mizo: 'Huna duhawm: ',
      kashmiri: 'جان وَقٕت: ',
      ladakhi: 'བཟང་པོའི་དུས: ',
    );
  }

  static String cautionTimeLabel(BuildContext context) {
    return context.strings.localized(
      telugu: 'జాగ్రత్త సమయం: ',
      english: 'Caution Hours: ',
      hindi: 'सावधानी का समय: ',
      tamil: 'எச்சரிக்கை நேரம்: ',
      kannada: 'ಎಚ್ಚರಿಕೆಯ ಸಮಯ: ',
      malayalam: 'ജാഗ്രത പാലിക്കേണ്ട സമയം: ',
      marathi: 'सावधानतेची वेळ: ',
      gujarati: 'સાવધાનીનો સમય: ',
      bengali: 'সতর্কতার সময়: ',
      punjabi: 'ਸਾਵਧਾਨੀ ਦਾ ਸਮਾਂ: ',
      odia: 'ସତର୍କତା ସମୟ: ',
      assamese: 'সাৱধানতাৰ সময়: ',
      konkani: 'शिटकावणेची वेळ: ',
      nepali: 'सतर्कताको समय: ',
      meitei: 'চেকশিনবা মতম: ',
      mizo: 'Fimkhur hun: ',
      kashmiri: 'خَبرداری وَقٕت: ',
      ladakhi: 'གཟབ་གཟིང་དུས: ',
    );
  }

  static String shantiAndWorshipTitle(BuildContext context) {
    return context.strings.localized(
      telugu: 'నేటి దశా శాంతి & ఇష్టదైవ ఆరాధన',
      english: 'Daily Dasha Shanti & Personal Deity Worship',
      hindi: 'दशा शांति और इष्टदेव पूजा',
      tamil: 'திசா சாந்தி மற்றும் இஷ்டதெய்வ வழிபாடு',
      kannada: 'ದಶಾ ಶಾಂತಿ ಮತ್ತು ಇಷ್ಟದೈವ ಆರಾಧನೆ',
      malayalam: 'ദശാ ശാന്തിയും ഇഷ്‌ടദൈവ ആരാധനയും',
      marathi: 'दशा शांती आणि इष्टदेव पूजा',
      gujarati: 'દશા શાંતિ અને ઇષ્ટદેવ પૂજા',
      bengali: 'দশা শান্তি ও ইষ্টদেবতা পূজা',
      punjabi: 'ਦਸ਼ਾ ਸ਼ਾਂਤੀ ਅਤੇ ਇਸ਼ਟਦੇਵ ਪੂਜਾ',
      odia: 'ଦଶା ଶାନ୍ତି ଏବଂ ଇଷ୍ଟଦେବତା ଆରାଧନା',
      assamese: 'দশা শান্তি আৰু ইষ্টদেৱতা পূজা',
      konkani: 'दशा शांती आनी इष्टदेवता पुजा',
      nepali: 'दशा शान्ति र इष्टदेव पूजा',
      meitei: 'দসা শান্তি অমসুং ঈরোই খুরুম্বা',
      mizo: 'Vawiin Pathian Biakna leh Thlamuanna',
      kashmiri: 'دَشا شانتی تہٕ اِشت دیوتا پوجا',
      ladakhi: 'དུས་སྐོར་ཞི་བ་དང་ཡི་དམ་མཆོད་པ',
    );
  }

  static String deityPrayerLabel(BuildContext context) {
    return context.strings.localized(
      telugu: 'దైవ ప్రార్థన: ',
      english: 'Deity Prayer: ',
      hindi: 'देव प्रार्थना: ',
      tamil: 'தெய்வ வழிபாடு: ',
      kannada: 'ದೈವ ಪ್ರಾರ್ಥನೆ: ',
      malayalam: 'ദൈവ പ്രാർത്ഥന: ',
      marathi: 'देव प्रार्थना: ',
      gujarati: 'ઈષ્ટદેવ પ્રાર્થના: ',
      bengali: 'দেব প্রার্থনা: ',
      punjabi: 'ਦੇਵ ਪ੍ਰਾਰਥਨਾ: ',
      odia: 'ଦୈବ ପ୍ରାର୍ଥନା: ',
      assamese: 'ঈশ্বৰ প্ৰাৰ্থনা: ',
      konkani: 'देव प्रार्थना: ',
      nepali: 'देव प्रार्थना: ',
      meitei: 'ঈশ্ৰর খুরুম্বা: ',
      mizo: 'Pathian Tawngtaina: ',
      kashmiri: 'دیوتا پارتھنا: ',
      ladakhi: 'ལྷ་གསོལ: ',
    );
  }

  static String dailyMantraLabel(BuildContext context) {
    return context.strings.localized(
      telugu: 'నిత్య మంత్రం: ',
      english: 'Daily Mantra: ',
      hindi: 'नित्य मंत्र: ',
      tamil: 'நித்ய மந்திரம்: ',
      kannada: 'ನಿತ್ಯ ಮಂತ್ರ: ',
      malayalam: 'നിത്യ മന്ത്രം: ',
      marathi: 'नित्य मंत्र: ',
      gujarati: 'નિત્ય મંત્ર: ',
      bengali: 'নিত্য মন্ত্র: ',
      punjabi: 'ਨਿਤ ਮੰਤਰ: ',
      odia: 'ନିତ୍ୟ ମନ୍ତ୍ର: ',
      assamese: 'নিত্য মন্ত্ৰ: ',
      konkani: 'नित्य मंत्र: ',
      nepali: 'नित्य मन्त्र: ',
      meitei: 'নোংমগী মন্ত্র: ',
      mizo: 'Ni tin Chhawn: ',
      kashmiri: 'نِت مَنتر: ',
      ladakhi: 'ཉིན་རེའི་གཟུངས: ',
    );
  }

  static String legalDisclaimerTitle(BuildContext context) {
    return context.strings.localized(
      telugu: 'చట్టపరమైన సూచన (Legal Disclaimer)',
      english: 'Legal Disclaimer',
      hindi: 'कानूनी अस्वीकरण (Legal Disclaimer)',
      tamil: 'சட்டப்பூர்வ அறிவிப்பு (Legal Disclaimer)',
      kannada: 'ಕಾನೂನು ಹಕ್ಕುತ್ಯಾಗ (Legal Disclaimer)',
      malayalam: 'നിയമപരമായ നിരാകരണം (Legal Disclaimer)',
      marathi: 'कायदेशीर अस्वीकरण (Legal Disclaimer)',
      gujarati: 'કાનૂની અસ્વીકરણ (Legal Disclaimer)',
      bengali: 'আইনি দাবিত্যাগ (Legal Disclaimer)',
      punjabi: 'ਕਾਨੂੰਨੀ ਬੇਦਾਅਵਾ (Legal Disclaimer)',
      odia: 'ଆଇନଗତ ପ୍ରତ୍ୟାଖ୍ୟାନ (Legal Disclaimer)',
      assamese: 'আইনী অস্বীকাৰ (Legal Disclaimer)',
      konkani: 'कायदेशीर न्हयकार (Legal Disclaimer)',
      nepali: 'कानूनी अस्वीकरण (Legal Disclaimer)',
      meitei: 'আইনগী ৱাফম (Legal Disclaimer)',
      mizo: 'Dan anga Hriattirna (Legal Disclaimer)',
      kashmiri: 'قانونی اِنکار (Legal Disclaimer)',
      ladakhi: 'ཁྲིམས་མཐུན་གསལ་བཤད (Legal Disclaimer)',
    );
  }

  static String horoscopeLegalDisclaimer(BuildContext context) {
    return context.strings.localized(
      telugu: 'జ్యోతిష్య ఫలితాలు సంప్రదాయ వైదిక జ్యోతిష్య విశ్వాసాల ఆధారంగా అందించబడుతున్నాయి. ఇవి ఖచ్చితమైన భవిష్యత్తు హామీలు కావు. ముఖ్యమైన ఆరోగ్య, ఆర్థిక లేదా వ్యక్తిగత నిర్ణయాలకు వీటిని ఏకైక ఆధారంగా ఉపయోగించవద్దు.',
      english: 'Astrological insights are provided based on traditional Vedic astrology principles for spiritual guidance only. They are not guaranteed predictions. Do not rely on them as the sole basis for critical medical, financial, or legal decisions.',
      hindi: 'ज्योतिषीय अंतर्दृष्टि केवल आध्यात्मिक मार्गदर्शन के लिए पारंपरिक वैदिक सिद्धांतों पर आधारित है। ये गारंटीकृत भविष्यवाणियां नहीं हैं। महत्वपूर्ण चिकित्सा या वित्तीय निर्णयों के लिए केवल इन पर निर्भर न रहें।',
      tamil: 'ஜோதிடக் கருத்துக்கள் பாரம்பரிய வேத நெறிமுறைகளின் அடிப்படையில் ஆன்மீக வழிகாட்டுதலுக்காக மட்டுமே வழங்கப்படுகின்றன. இவை உத்தரவாதமான கணிப்புகள் அல்ல.',
      kannada: 'ಜ್ಯೋತಿಷ್ಯ ಒಳನೋಟಗಳನ್ನು ಆಧ್ಯಾತ್ಮಿಕ ಮಾರ್ಗದರ್ಶನಕ್ಕಾಗಿ ಸಾಂಪ್ರದಾಯಿಕ ವೈದಿಕ ತತ್ವಗಳ ಆಧಾರದ ಮೇಲೆ ನೀಡಲಾಗುತ್ತದೆ. ಇವು ಖಚಿತ ಭವಿಷ್ಯವಾಣಿಗಳಲ್ಲ.',
      malayalam: 'ജ്യോതിഷ വിവരങ്ങൾ പരമ്പരാഗത വൈദിക തത്ത്വങ്ങളെ അടിസ്ഥാനമാക്കിയുള്ളതാണ്. ഇവ ഉറപ്പുള്ള പ്രവചനങ്ങളല്ല.',
      marathi: 'ज्योतिषीय माहिती केवळ आध्यात्मिक मार्गदर्शनासाठी पारंपारिक वैदिक तत्त्वांवर आधारित आहे. ही निश्चित भविष्यसूचक हमी नाही.',
      gujarati: 'જ્યોતિષીય માહિતી પરંપરાગત વૈદિક સિદ્ધાંતો પર આધારિત છે. આ કોઈ ગેરેંટીવાળી આગાહીઓ નથી.',
      bengali: 'জ্যোতিষ অন্তর্দৃষ্টি ঐতিহ্যগত বৈদিক নীতির উপর ভিত্তি করে শুধুমাত্র আধ্যাত্মিক নির্দেশনার জন্য প্রদান করা হয়েছে। এটি নিশ্চিত ভবিষ্যদ্বাণী নয়।',
      punjabi: 'ਜੋਤਿਸ਼ ਸੰਬੰਧੀ ਜਾਣਕਾਰੀ ਸਿਰਫ਼ ਅਧਿਆਤਮਿਕ ਮਾਰਗਦਰਸ਼ਨ ਲਈ ਰਵਾਇਤੀ ਵੈਦਿਕ ਸਿਧਾਂਤਾਂ ਤੇ ਆਧਾਰਿਤ ਹੈ। ਇਹ ਗਾਰੰਟੀਸ਼ੁਦਾ ਭਵਿੱਖਬਾਣੀਆਂ ਨਹੀਂ ਹਨ।',
      odia: 'ଜ୍ୟୋତିଷୀୟ ତଥ୍ୟ ପାରମ୍ପରିକ ବୈଦିକ ନୀତି ଉପରେ ଆଧାରିତ। ଏହା କୌଣସି ନିଶ୍ଚିତ ଭବିଷ୍ୟବାଣୀ ନୁହେଁ।',
      assamese: 'জ্যোতিষ অন্তৰ্দৃষ্টি পৰম্পৰাগত বৈদিক নীতিৰ ওপৰত ভিত্তি কৰি আধ্যাত্মিক পথপ্ৰদৰ্শনৰ বাবেহে প্ৰদান কৰা হৈছে।',
      konkani: 'ज्योतिषीय म्हायती पारंपारीक वैदीक तत्वांचेर आदारिल्ल्या आसा. ह्यो खात्रीचीं भाकितां न्हय.',
      nepali: 'ज्योतिषीय अन्तर्दृष्टि केवल आध्यात्मिक मार्गदर्शनका लागि परम्परागत वैदिक सिद्धान्तहरूमा आधारित छन्।',
      meitei: 'জ্যোতিষগী ৱাফমশিং অসি অরিবা বৈদিক কাংলোনদা য়ুম্ফম ওইরগা ইকায়খুম্নবগা লোয়ননা ফোংদোকপনি।',
      mizo: 'Astrology hi hmasang Vedic zirtirna atanga lak a ni a, thutlukna lian tham atan chauh innghahna tling a ni lo.',
      kashmiri: 'جوتیش مولوٗماتھ چَھ صِرِف روٗحانی رَہنُمٲیی خٲطِر روایتی ویدِک اَصوٗلَن پؠٹھ مَبنی۔',
      ladakhi: 'སྐར་རྩིས་ཀྱི་ལམ་སྟོན་འདི་དད་པའི་ཆེད་དུ་ཡིན་པས་གལ་ཆེའི་ཐག་གཅོད་ཀྱི་གཞི་འཛིན་སར་མི་རུང།',
    );
  }

  static String birthPlaceHint(BuildContext context) {
    return context.strings.localized(
      telugu: 'హైదరాబాద్ / తిరుపతి / మీ ఊరు...',
      english: 'City or town (e.g. Dallas, London, Guntur)...',
      hindi: 'शहर या गाँव (उदा. दिल्ली, मुंबई, जयपुर)...',
      tamil: 'நகரம் அல்லது ஊர் (உதா. சென்னை, மதுரை)...',
      kannada: 'ನಗರ ಅಥವಾ ಊರು (ಉದಾ. ಬೆಂಗಳೂರು, ಮೈಸೂರು)...',
      malayalam: 'നഗരമോ ഗ്രാമമോ (ഉദാ. കൊച്ചി, തൃശ്ശൂർ)...',
      marathi: 'शहर किंवा गाव (उदा. पुणे, नागपूर)...',
      gujarati: 'શહેર અથવા ગામ (દા.ત. અમદાવાદ, સુરત)...',
      bengali: 'শহর বা গ্রাম (উদা. কলকাতা, ঢাকা)...',
      punjabi: 'ਸ਼ਹਿਰ ਜਾਂ ਪਿੰਡ (ਉਦਾ. ਅੰਮ੍ਰਿਤਸਰ, ਜਲੰਧਰ)...',
      odia: 'ସହର କିମ୍ବା ଗ୍ରାମ (ଉଦା. ଭୁବନେଶ୍ୱର, କଟକ)...',
      assamese: 'চহৰ বা গাঁও (উদা. গুৱাহাটী, যোৰহাট)...',
      konkani: 'शहार वा गांव (उदा. पणजी, मडगांव)...',
      nepali: 'शहर वा गाउँ (उदा. काठमाडौं, पोखरा)...',
      meitei: 'সহর নত্রগা খুঙ্গং (ইম্ফাল)...',
      mizo: 'Khua emaw Veng (Aizawl)...',
      kashmiri: 'شَہَر یا گام (سِریٖنَگَر)...',
      ladakhi: 'གྲོང་ཁྱེར་རམ་གྲོང་གསེབ (གླེ)...',
    );
  }

  static String modifyDetailsLabel(BuildContext context) {
    return context.strings.localized(
      telugu: 'వివరాలు మార్చుకోండి',
      english: 'Edit Details',
      hindi: 'विवरण बदलें',
      tamil: 'விவரங்களை மாற்றவும்',
      kannada: 'ವಿವರಗಳನ್ನು ಬದಲಾಯಿಸಿ',
      malayalam: 'വിവരങ്ങൾ മാറ്റുക',
      marathi: 'तपशील बदला',
      gujarati: 'વિગતો બદલો',
      bengali: 'বিবরণ পরিবর্তন করুন',
      punjabi: 'ਵੇਰਵੇ ਬਦਲੋ',
      odia: 'ବିବରଣୀ ବଦଳାନ୍ତୁ',
      assamese: 'বিৱৰণ সলনি কৰক',
      konkani: 'तपशील बदला',
      nepali: 'विवरण परिवर्तन गर्नुहोस्',
      meitei: 'মরোল হোংদোকপীয়ু',
      mizo: 'Thil ziah thlak rawh',
      kashmiri: 'تَفصیٖل بَدلاوِو',
      ladakhi: 'ཞིབ་ཕྲ་སྒྱུར་བ',
    );
  }

  static String deleteDataLabel(BuildContext context) {
    return context.strings.localized(
      telugu: 'డేటా తొలగించు',
      english: 'Delete Data',
      hindi: 'डेटा हटाएं',
      tamil: 'தரவை நீக்கு',
      kannada: 'ಡೇಟಾ ಅಳಿಸಿ',
      malayalam: 'ഡാറ്റ ഇല്ലാതാക്കുക',
      marathi: 'डेटा हटवा',
      gujarati: 'ડેટા કાઢી નાખો',
      bengali: 'ডেটা মুছুন',
      punjabi: 'ਡੇਟਾ ਮਿਟਾਓ',
      odia: 'ଡାଟା ଡିଲିଟ୍ କରନ୍ତୁ',
      assamese: 'তথ্য বিলোপ কৰক',
      konkani: 'माहिती काडून उडयात',
      nepali: 'डाटा मेटाउनुहोस्',
      meitei: 'দেতা মুথত্পীয়ু',
      mizo: 'Data paih rawh',
      kashmiri: 'ڈیٹا ہَٹاوِو',
      ladakhi: 'གནས་ཚུལ་བསུབ་པ',
    );
  }

  // Astronomical Data Value Localizers
  static String vaaramValue(BuildContext context, int weekday) =>
      PanchangamAstronomicalTranslations.getVaaram(context, weekday);

  static String samvatsaram(BuildContext context, int samvatsaraIndex) =>
      PanchangamAstronomicalTranslations.getSamvatsaram(context, samvatsaraIndex);

  static String ayanam(BuildContext context, bool isUttarayanam) =>
      PanchangamAstronomicalTranslations.getAyanam(context, isUttarayanam);

  static String ruthu(BuildContext context, int ruthuIndex) =>
      PanchangamAstronomicalTranslations.getRuthu(context, ruthuIndex);

  static String masam(BuildContext context, int masamIndex) =>
      PanchangamAstronomicalTranslations.getMasam(context, masamIndex);

  static String paksham(BuildContext context, bool isShukla) =>
      PanchangamAstronomicalTranslations.getPaksham(context, isShukla);

  static String tithiValue(BuildContext context, int tithiIndex) =>
      PanchangamAstronomicalTranslations.getTithi(context, tithiIndex);

  static String nakshatramValue(BuildContext context, int nakshatraIndex) =>
      PanchangamAstronomicalTranslations.getNakshatram(context, nakshatraIndex);

  static String yogamValue(BuildContext context, int yogaIndex) =>
      PanchangamAstronomicalTranslations.getYogam(context, yogaIndex);

  static String karanamValue(BuildContext context, int karanaIndex) =>
      PanchangamAstronomicalTranslations.getKaranam(context, karanaIndex);

  static String formatEndTime(
    BuildContext context, {
    DateTime? time,
    bool isNextDaySunrise = false,
    bool isTomorrow = false,
    String fallback = '',
  }) =>
      PanchangamAstronomicalTranslations.formatEndTime(
        context,
        time: time,
        isNextDaySunrise: isNextDaySunrise,
        isTomorrow: isTomorrow,
        fallback: fallback,
      );

  static String locationName(BuildContext context, PanchangamLocation location) =>
      PanchangamAstronomicalTranslations.getLocationName(context, location);

  static String dashaLord(BuildContext context, int lordIndex) =>
      PanchangamAstronomicalTranslations.getDashaLord(context, lordIndex);



  static String remedyDevata(BuildContext context, int deityIndex) =>
      PanchangamAstronomicalTranslations.getDeity(context, deityIndex);

  static String generalOverview(BuildContext context, int categoryIndex) =>
      PanchangamAstronomicalTranslations.getGeneralOverview(context, categoryIndex);

  static String careerWork(BuildContext context, int categoryIndex) =>
      PanchangamAstronomicalTranslations.getCareer(context, categoryIndex);

  static String wealthFinance(BuildContext context, int categoryIndex) =>
      PanchangamAstronomicalTranslations.getWealth(context, categoryIndex);

  static String healthFamily(BuildContext context, int categoryIndex) =>
      PanchangamAstronomicalTranslations.getHealth(context, categoryIndex);

  static String sadeSatiStatus(BuildContext context, int statusIndex) {
    if (statusIndex == 1) {
      return context.strings.localized(
        telugu: 'ఏలినాటి శని ప్రభావం ఉంది',
        english: 'Sade Sati Phase Active',
        hindi: 'साढ़े साती का प्रभाव सक्रिय है',
        tamil: 'ஏழரை சனி தாக்கம் உள்ளது',
        kannada: 'ಏಳರೆ ಶನಿ ಪ್ರಭಾವವಿದೆ',
        malayalam: 'ഏഴര ശനി സ്വാധീനമുണ്ട്',
        marathi: 'साडेसातीचा प्रभाव सुरू आहे',
        gujarati: 'સાડા સાતીનો પ્રભાવ છે',
        bengali: 'সাড়ে সাতির প্রভাব সক্রিয়',
        punjabi: 'ਸਾਢੇਸਤੀ ਦਾ ਪ੍ਰਭਾਵ ਹੈ',
        odia: 'ସାଢ଼େସାତୀ ପ୍ରଭାବ ରହିଛି',
        assamese: 'সাঢ়ে সাতীৰ প্ৰভাৱ সক্ৰিয়',
        konkani: 'साडेसातीचो प्रभाव आसा',
        nepali: 'साढेसातीको प्रभाव सक्रिय छ',
        meitei: 'সাদে সাতিগী প্রভাব লৈ',
        mizo: 'Sade Sati a awm mek',
        kashmiri: 'ساڈھ ساستی ہُنٛد اَثَر',
        ladakhi: 'སྤེན་པའི་གནོད་པ་ཡོད',
      );
    }
    if (statusIndex == 2) {
      return context.strings.localized(
        telugu: 'అష్టమ శని ప్రభావం ఉంది (జాగ్రత్త అవసరం)',
        english: 'Ashtama Shani Influence (Caution Advised)',
        hindi: 'अष्टम शनि का प्रभाव (सावधानी आवश्यक)',
        tamil: 'அஷ்டம சனி தாக்கம் (எச்சரிக்கை தேவை)',
        kannada: 'ಅಷ್ಟಮ ಶನಿ ಪ್ರಭಾವ (ಎಚ್ಚರಿಕೆ ಅಗತ್ಯ)',
        malayalam: 'അഷ്ടമ ശനി സ്വാധീനം (ശ്രദ്ധിക്കുക)',
        marathi: 'अष्टम शनीचा प्रभाव (सावधगिरी बाळगा)',
        gujarati: 'અષ્ટમ શનિ પ્રભાવ (સાવચેતી જરૂરી)',
        bengali: 'অষ্টম শনির প্রভাব (সতর্কতা প্রয়োজন)',
        punjabi: 'ਅਸ਼ਟਮ ਸ਼ਨੀ ਪ੍ਰਭਾਵ (ਸਾਵਧਾਨੀ ਜ਼ਰੂਰੀ)',
        odia: 'ଅଷ୍ଟମ ଶନି ପ୍ରଭାବ (ସତର୍କତା ଆବଶ୍ୟକ)',
        assamese: 'অষ্টম শনিৰ প্ৰভাৱ (সতৰ্কতা প্ৰয়োজন)',
        konkani: 'अश्टम शनीचो प्रभाव (यतनाय घेयात)',
        nepali: 'अष्टम शनिको प्रभाव (सतर्कता आवश्यक)',
        meitei: 'অষ্টম শনিগী প্রভাব',
        mizo: 'Ashtama Shani a awm mek',
        kashmiri: 'اَشٹَم شَنِ اَثَر',
        ladakhi: 'སྤེན་པའི་ཉེན་ཁ་ཡོད',
      );
    }
    return context.strings.localized(
      telugu: 'ఏలినాటి శని ప్రభావం లేదు',
      english: 'No Sade Sati Influence',
      hindi: 'साढ़े साती का प्रभाव नहीं है',
      tamil: 'ஏழரை சனி தாக்கம் இல்லை',
      kannada: 'ಏಳರೆ ಶನಿ ಪ್ರಭಾವವಿಲ್ಲ',
      malayalam: 'ഏഴര ശനി സ്വാധീനമില്ല',
      marathi: 'साडेसातीचा प्रभाव नाही',
      gujarati: 'સાડા સાતીનો પ્રભાવ નથી',
      bengali: 'সাড়ে সাতির কোনো প্রভাব নেই',
      punjabi: 'ਸਾਢੇਸਤੀ ਦਾ ਕੋਈ ਪ੍ਰਭਾਵ ਨਹੀਂ',
      odia: 'ସାଢ଼େସାତୀ ପ୍ରଭାବ ନାହିଁ',
      assamese: 'সাঢ়ে সাতীৰ কোনো প্ৰভাৱ নাই',
      konkani: 'साडेसातीचो प्रभाव ना',
      nepali: 'साढेसातीको कुनै प्रभाव छैन',
      meitei: 'সাদে সাতিগী প্রভাব লৈতে',
      mizo: 'Sade Sati a awm lo',
      kashmiri: 'کانٛہہ ساڈھ ساستی اَثَر چھُ نہ',
      ladakhi: 'སྤེན་པའི་གནོད་པ་མེད',
    );
  }

  static String guruBalamStatus(BuildContext context, int statusIndex) {
    if (statusIndex == 0) {
      return context.strings.localized(
        telugu: 'గురు బలం సంపూర్ణంగా ఉంది',
        english: 'Favorable Jupiter Transit',
        hindi: 'शुभ गुरु बल प्राप्त है',
        tamil: 'சுப குரு பலம் உள்ளது',
        kannada: 'ಶುಭ ಗುರು ಬಲವಿದೆ',
        malayalam: 'അനുകൂല ഗുരു ബലമുണ്ട്',
        marathi: 'शुभ गुरुबल अनुकूल आहे',
        gujarati: 'શુભ ગુરુ બળ સાનુકૂળ છે',
        bengali: 'অনুকূল বৃহস্পতি বল রয়েছে',
        punjabi: 'ਸ਼ੁਭ ਗੁਰੂ ਬਲ ਅਨੁਕੂਲ ਹੈ',
        odia: 'ଅନୁକୂଳ ଗୁରୁ ବଳ ରହିଛି',
        assamese: 'অনুকূল বৃহস্পতি বল আছে',
        konkani: 'बरें गुरुबळ आसा',
        nepali: 'अनुकूल गुरु बल छ',
        meitei: 'অফবা বৃহস্পতিগী শক্তি লৈ',
        mizo: 'Jupiter chakna a tha',
        kashmiri: 'گُروٗ بَل چھُ اَصٕل',
        ladakhi: 'ཕུར་བུའི་སྟོབས་བཟང་',
      );
    }
    return context.strings.localized(
      telugu: 'సాధారణ గురు గోచారం (దైవారాధన శుభం)',
      english: 'Moderate Jupiter Transit (Prayer Beneficial)',
      hindi: 'सामान्य गुरु गोचर (पूजा लाभदायक)',
      tamil: 'சாதாரண குரு பெயர்ச்சி (வழிபாடு நல்லது)',
      kannada: 'ಸಾಮಾನ್ಯ ಗುರು ಗೋಚಾರ (ಪೂಜೆ ಶ್ರೇಯಸ್ಕರ)',
      malayalam: 'സാധാരണ ഗുരു ഗോചാരം (പ്രാർത്ഥന ഉത്തമം)',
      marathi: 'मध्यम गुरु गोचर (उपासना श्रेयस्कर)',
      gujarati: 'સામાન્ય ગુરુ ગોચર (પૂજા હિતાવહ)',
      bengali: 'সাধারণ বৃহস্পতি গোচর (প্রার্থনা শুভ)',
      punjabi: 'ਆਮ ਗੁਰੂ ਗੋਚਰ (ਪੂਜਾ ਲਾਭਕਾਰੀ)',
      odia: 'ସାଧାରଣ ଗୁରୁ ଗୋଚର (ପୂଜା ଶୁଭ)',
      assamese: 'সাধাৰণ বৃহস্পতি গোচৰ (প্ৰাৰ্থনা শুভ)',
      konkani: 'मध्यम गुरु गोचर (पुजा बरी)',
      nepali: 'सामान्य गुरु गोचर (पूजा शुभ)',
      meitei: 'সাধারন বৃহস্পতিগী খোঙচৎ',
      mizo: 'Jupiter a pangngai (Tawngtai a tha)',
      kashmiri: 'گُروٗ روزِ سادٕ (عِبادت اَصٕل)',
      ladakhi: 'ཕུར་བུ་འོས་འཚམ (གསོལ་འདེབས་བཟང)',
    );
  }

  static String dailyHighlight(BuildContext context, int score) {
    if (score >= 70) {
      return context.strings.localized(
        telugu: 'గ్రహబలం అత్యంత అనుకూలంగా ఉంది. ఆత్మవిశ్వాసంతో ముందడుగు వేయండి.',
        english: 'Planetary strength is highly favorable today. Move forward with confidence.',
        hindi: 'आज ग्रह बल अत्यंत अनुकूल है। आत्मविश्वास के साथ आगे बढ़ें।',
        tamil: 'இன்று கிரக பலம் மிகவும் சாதகமாக உள்ளது. தன்னம்பிக்கையுடன் செயல்படுங்கள்.',
        kannada: 'ಗ್ರಹಬಲವು ಅತ್ಯಂತ ಅನುಕೂಲಕರವಾಗಿದೆ. ಆತ್ಮವಿಶ್ವಾಸದಿಂದ ಮುನ್ನಡೆಯಿರಿ.',
        malayalam: 'ഗ്രഹബലം ഏറ്റവും അനുകൂലമാണ്. ആത്മവിശ്വാസത്തോടെ മുന്നേറുക.',
        marathi: 'आज ग्रहबल अत्यंत अनुकूल आहे. आत्मविश्वासाने पाऊल उचला.',
        gujarati: 'આજે ગ્રહ બળ ખૂબ અનુકૂળ છે. આત્મવિશ્વાસ સાથે આગળ વધો.',
        bengali: 'আজ গ্রহ বল অত্যন্ত অনুকূল। আত্মবিশ্বাসের সাথে এগিয়ে যান।',
        punjabi: 'ਅੱਜ ਗ੍ਰਹਿ ਬਲ ਬਹੁਤ ਅਨੁਕੂਲ ਹੈ। ਆਤਮ ਵਿਸ਼ਵਾਸ ਨਾਲ ਅੱਗੇ ਵਧੋ।',
        odia: 'ଆଜି ଗ୍ରହବଳ ଅତ୍ୟନ୍ତ ଅନୁକୂଳ ଅଛି। ଆତ୍ମବିଶ୍ୱାସର ସହିତ ଆଗକୁ ବଢ଼ନ୍ତୁ।',
        assamese: 'আজি গ্ৰহ বল অত্যন্ত অনুকূল। আত্মবিশ্বাসেৰে আগবাঢ়ক।',
        konkani: 'ग्रहबळ खूब अनुकूल आसा. आत्मविश्वासन फुडें वचात.',
        nepali: 'आज ग्रह बल धेरै अनुकूल छ। आत्मविश्वासका साथ अघि बढ्नुहोस्।',
        meitei: 'ঙসি গ্রহগী শক্তি য়াম্না ফৈ। থাজবগা লোয়ননা আগ থাংজিনবীয়ু।',
        mizo: 'Planet an tha hle. Inrintawk takin kal rawh.',
        kashmiri: 'اَز چھُ سِتارَن ہُنٛد زور اَصٕل۔ حَوصلہٕ سٕتۍ اگاہ کٔرِو۔',
        ladakhi: 'དེ་རིང་གཟའ་སྐར་སྟོབས་བཟང་བས་གདེང་ཚོད་ལྡན་པའི་སྒོ་ནས་མདུན་དུ་སྐྱོད',
      );
    }
    if (score >= 50) {
      return context.strings.localized(
        telugu: 'దినచర్య సాధారణంగా, ప్రశాంతంగా సాగుతుంది. ప్రణాళికతో పనిచేయండి.',
        english: 'A steady and peaceful day. Plan your activities carefully.',
        hindi: 'दिनचर्या सामान्य और शांत रहेगी। योजनाबद्ध तरीके से काम करें।',
        tamil: 'நாள் அமைதியாகவும் சுமுகமாகவும் இருக்கும். திட்டமிட்டு செயல்படவும்.',
        kannada: 'ದಿನಚರಿಯು ಸಾಮಾನ್ಯವಾಗಿ ಸಾಗಲಿದೆ. ಯೋಜನೆಯೊಂದಿಗೆ ಕಾರ್ಯನಿರ್ವಹಿಸಿ.',
        malayalam: 'ദിവസം ശാന്തമായി കടന്നുപോകും. കൃത്യമായ ആസൂത്രണം പാലിക്കുക.',
        marathi: 'दिवस शांत आणि स्थिर राहील. नियोजनानुसार काम करा.',
        gujarati: 'દિવસ સામાન્ય અને શાંત રહેશે. આયોજનપૂર્વક કાર્ય કરો.',
        bengali: 'দিনটি স্বাভাবিক ও শান্তিপূর্ণ থাকবে। পরিকল্পিতভাবে কাজ করুন।',
        punjabi: 'ਦਿਨ ਸ਼ਾਂਤ ਅਤੇ ਆਮ ਰਹੇਗਾ। ਯੋਜਨਾ ਨਾਲ ਕੰਮ ਕਰੋ।',
        odia: 'ଦିନଟି ସାଧାରଣ ଓ ଶାନ୍ତ ରହିବ। ଯୋଜନା ଅନୁସାରେ କାମ କରନ୍ତୁ।',
        assamese: 'দিনটো স্বাভাৱিক আৰু শান্তিপূৰ্ণ থাকিব। পৰিকল্পনামতে কাম কৰক।',
        konkani: 'दीस सामान्य आनी शांत रावतलो. येवजण करून वावर करात.',
        nepali: 'दिन सामान्य र शान्त रहनेछ। योजना अनुसार काम गर्नुहोस्।',
        meitei: 'নুমিৎ অসি শান্তিপুংফানা চত্থগনি। প্লান তৌদুনা থবক তৌবীয়ু।',
        mizo: 'Ni a muanawm ang. Ruahmanna fel takin thawk rawh.',
        kashmiri: 'دۄہ روزِ سادٕ تہٕ پُر اَمن۔ تَجویٖز مُطٲبِق کٲم کٔرِو۔',
        ladakhi: 'ཉིན་མོ་འདི་ཞི་འཇམ་ཡོད་པས་འཆར་གཞི་བཞིན་ལས་དོན་གཉེར',
      );
    }
    return context.strings.localized(
      telugu: 'ముఖ్యమైన నిర్ణయాలలో సంయమనం పాటించండి. దైవ ప్రార్థన శ్రేయస్కరం.',
      english: 'Exercise caution in major decisions. Prayer and patience are beneficial.',
      hindi: 'महत्वपूर्ण निर्णयों में धैर्य रखें। ईश्वर की प्रार्थना फलदायी होगी।',
      tamil: 'முக்கிய முடிவுகளில் பொறுமையைக் கடைப்பிடிக்கவும். இறை வழிபாடு நன்மை தரும்.',
      kannada: 'ಪ್ರಮುಖ ನಿರ್ಧಾರಗಳಲ್ಲಿ ತಾಳ್ಮೆಯಿರಲಿ. ದೈವ ಪ್ರಾರ್ಥನೆ ಶುಭಕರ.',
      malayalam: 'പ്രധാന തീരുമാനങ്ങളിൽ ക്ഷമ പാലിക്കുക. ഈശ്വര പ്രാർത്ഥന ഉത്തമം.',
      marathi: 'महत्त्वाच्या निर्णयात संयम ठेवा. ईशस्तवन लाभदायी ठरेल.',
      gujarati: 'મહત્વના નિર્ણયોમાં ધીરજ રાખો. ઈશ્વર પ્રાર્થના લાભદાયી રહેશે.',
      bengali: 'গুরুত্বপূর্ণ সিদ্ধান্তে ধৈর্য ধরুন। ঈশ্বর আরাধনা শুভ।',
      punjabi: 'ਵੱਡੇ ਫੈਸਲਿਆਂ ਵਿੱਚ ਸਬਰ ਰੱਖੋ। ਪ੍ਰਮਾਤਮਾ ਦੀ ਪ੍ਰਾਰਥਨਾ ਲਾਭਦਾਇਕ ਹੈ।',
      odia: 'ଗୁରୁତ୍ୱପୂର୍ଣ୍ଣ ନିଷ୍ପତ୍ତିରେ ଧୈର୍ଯ୍ୟ ରଖନ୍ତୁ। ଈଶ୍ୱର ପ୍ରାର୍ଥନା ଶୁଭ।',
      assamese: 'গুৰুত্বপূৰ্ণ সিদ্ধান্তত ধৈৰ্য্য ধৰক। ঈশ্বৰৰ প্ৰাৰ্থনা শুভ।',
      konkani: 'म्हत्वाच्या निर्णयांत सोंशीक रावात. देवाचें स्मरण बरें.',
      nepali: 'महत्वपूर्ण निर्णयहरूमा धैर्य राख्नुहोस्। ईश्वरको प्रार्थना लाभदायक छ।',
      meitei: 'মরুওইবা ৱারেপশিংদা চপনা লৈবীয়ু। ঈশ্বরগী থৌনিজবা ফৈ।',
      mizo: 'Thutluknaah fimkhur rawh. Tawngtai a tha e.',
      kashmiri: 'بَڈؠن فٲصلَن منٛز صَبر تھٲوِو۔ خۄداے سٕنٛز عِبادت اَصٕل۔',
      ladakhi: 'ཐག་གཅོད་ཆེན་པོར་གཟབ་ནན་དང་དཀོན་མཆོག་ལ་གསོལ་འདེབས་མཛོད',
    );
  }

  static String simpleShareButton(BuildContext context) {
    return context.strings.localized(
      telugu: 'షేర్',
      english: 'Share',
      hindi: 'शेयर',
      tamil: 'பகிர்',
      kannada: 'ಹಂಚಿಕೊಳ್ಳಿ',
      malayalam: 'പങ്കിടുക',
      marathi: 'शेअर',
      gujarati: 'શેર',
      bengali: 'শেয়ার',
      punjabi: 'ਸ਼ੇਅਰ',
      odia: 'ଶେୟାର',
      assamese: 'শ্বেয়াৰ',
      konkani: 'शेअर',
      nepali: 'सेयर',
      meitei: 'শিয়র',
      mizo: 'Share',
      kashmiri: 'شیئر',
      ladakhi: 'བགོ་འགྲེམས',
    );
  }

  static String jathakamShareButton(BuildContext context) {
    return context.strings.localized(
      telugu: '📲 నా జాతకం వాట్సాప్ లో షేర్ చేయండి',
      english: '📲 Share My Horoscope on WhatsApp',
      hindi: '📲 मेरी जन्म कुंडली व्हाट्सएप पर शेयर करें',
      tamil: '📲 எனது ஜாதகத்தை வாட்ஸ்அப்பில் பகிரவும்',
      kannada: '📲 ನನ್ನ ಜಾತಕವನ್ನು ವಾಟ್ಸಾಪ್‌ನಲ್ಲಿ ಹಂಚಿಕೊಳ್ಳಿ',
      malayalam: '📲 എന്റെ ജാതകം വാട്ട്സ്ആപ്പിൽ പങ്കിടുക',
      marathi: '📲 माझी जन्मकुंडली व्हॉट्सॲपवर शेअर करा',
      gujarati: '📲 મારી જન્મ કુંડળી વોટ્સએપ પર શેર કરો',
      bengali: '📲 আমার জন্ম কুণ্ডলী হোয়াটসঅ্যাপে শেয়ার করুন',
      punjabi: '📲 ਮੇਰੀ ਕੁੰਡਲੀ ਵਟਸਐਪ ਤੇ ਸਾਂਝੀ ਕਰੋ',
      odia: '📲 ମୋର କୁଣ୍ଡଳୀ ହ୍ୱାଟ୍ସଆପ୍‌ରେ ଶେୟାର କରନ୍ତୁ',
      assamese: '📲 মোৰ কুণ্ডলী হোৱাটছএপত শ্বেয়াৰ কৰক',
      konkani: '📲 म्हजी कुंडली व्हॉट्सॲपार वांटा',
      nepali: '📲 मेरो कुण्डली व्हाट्सएपमा सेयर गर्नुहोस्',
      meitei: '📲 ঐগী কুন্দলি হোৱাতসএপতা শিয়র তৌবীয়ু',
      mizo: '📲 Ka Horoscope hi WhatsApp-ah sem rawh',
      kashmiri: '📲 مؠأنۍ کُنڈلی کٔرِو واٹس ایپَس پؠٹھ شیئر',
      ladakhi: '📲 ངའི་སྐར་རྩིས་WhatsAppཐོག་བགོ་འགྲེམས་མཛོད',
    );
  }

  static String panchangamShareButton(BuildContext context) {
    return context.strings.localized(
      telugu: '📲 వాట్సాప్ పంచాంగం స్టేటస్ పోస్టర్ (1-Click Share)',
      english: '📲 Share Panchangam WhatsApp Status Poster',
      hindi: '📲 व्हाट्सएप पंचांग स्टेटस पोस्टर शेयर करें',
      tamil: '📲 வாட்ஸ்அப் பஞ்சாங்கம் ஸ்டேட்டஸ் போஸ்டர் பகிரவும்',
      kannada: '📲 ವಾಟ್ಸಾಪ್ ಪಂಚಾಂಗ ಸ್ಟೇಟಸ್ ಪೋಸ್ಟರ್ ಹಂಚಿಕೊಳ್ಳಿ',
      malayalam: '📲 വാട്ട്സ്ആപ്പ് പഞ്ചാംഗം സ്റ്റാറ്റസ് പോസ്റ്റർ പങ്കിടുക',
      marathi: '📲 व्हॉट्सॲप पंचांग स्टेटस पोस्टर शेअर करा',
      gujarati: '📲 વોટ્સએપ પંચાંગ સ્ટેટસ પોસ્ટર શેર કરો',
      bengali: '📲 হোয়াটসঅ্যাপ পঞ্চাঙ্গ স্ট্যাটাস পোস্টার শেয়ার করুন',
      punjabi: '📲 ਵਟਸਐਪ ਪੰਚਾਂਗ ਸਟੇਟਸ ਪੋਸਟਰ ਸਾਂਝਾ ਕਰੋ',
      odia: '📲 ହ୍ୱାଟ୍ସଆପ୍ ପଞ୍ଚାଙ୍ଗ ଷ୍ଟାଟସ୍ ପୋଷ୍ଟର ଶେୟାର କରନ୍ତୁ',
      assamese: '📲 হোৱাটছএপ পঞ্চাঙ্গ ষ্টেটাছ পোষ্টাৰ শ্বেয়াৰ কৰক',
      konkani: '📲 व्हॉट्सॲप पंचांग स्टेटस पोस्टर वांटा',
      nepali: '📲 व्हाट्सएप पञ्चाङ्ग स्टेटस पोस्टर सेयर गर्नुहोस्',
      meitei: '📲 হোৱাতসএপ পঞ্চাঙ্গ স্তেতস পোস্তর শিয়র তৌবীয়ু',
      mizo: '📲 WhatsApp Panchangam Status Poster sem rawh',
      kashmiri: '📲 واٹس ایپ پنچانگ سٹیٹَس پوسٹَر شیئر کٔرِو',
      ladakhi: '📲 ལོ་ཐོའི་WhatsAppབྱང་བུ་བགོ་འགྲེམས་མཛོད',
    );
  }

  static String rasiPhalamShareButton(BuildContext context) {
    return context.strings.localized(
      telugu: '📲 రాశి ఫలాలు వాట్సాప్ స్టేటస్ పోస్టర్',
      english: '📲 Share Daily Horoscope WhatsApp Status',
      hindi: '📲 दैनिक राशिफल व्हाट्सएप स्टेटस शेयर करें',
      tamil: '📲 தினசரி ராசிபலன் வாட்ஸ்அப் ஸ்டேட்டஸ் பகிரவும்',
      kannada: '📲 ದಿನ ಭವಿಷ್ಯ ವಾಟ್ಸಾಪ್ ಸ್ಟೇಟಸ್ ಹಂಚಿಕೊಳ್ಳಿ',
      malayalam: '📲 രാശിഫലം വാട്ട്സ്ആപ്പ് സ്റ്റാറ്റസ് പങ്കിടുക',
      marathi: '📲 राशीभविष्य व्हॉट्सॲप स्टेटस शेअर करा',
      gujarati: '📲 રાશિફળ વોટ્સએપ સ્ટેટસ શેર કરો',
      bengali: '📲 রাশিফল হোয়াটসঅ্যাপ স্ট্যাটাস শেয়ার করুন',
      punjabi: '📲 ਰਾਸ਼ੀਫਲ ਵਟਸਐਪ ਸਟੇਟਸ ਸਾਂਝਾ ਕਰੋ',
      odia: '📲 ରାଶିଫଳ ହ୍ୱାଟ୍ସଆପ୍ ଷ୍ଟାଟସ୍ ଶେୟାର କରନ୍ତୁ',
      assamese: '📲 ৰাশিফল হোৱাটছএপ ষ্টেটাছ শ্বেয়াৰ কৰক',
      konkani: '📲 राशीभविष्य व्हॉट्सॲप स्टेटस वांटा',
      nepali: '📲 राशिफल व्हाट्सएप स्टेटस सेयर गर्नुहोस्',
      meitei: '📲 রাশিফল হোৱাতসএপ স্তেতস শিয়র তৌবীয়ু',
      mizo: '📲 Horoscope WhatsApp Status sem rawh',
      kashmiri: '📲 راشِ پھَل واٹس ایپ سٹیٹَس شیئر کٔرِو',
      ladakhi: '📲 སྐར་རྩིས་WhatsAppབྱང་བུ་བགོ་འགྲེམས་མཛོད',
    );
  }

  static String jathakamPosterTitle(BuildContext context) {
    return context.strings.localized(
      telugu: 'మీ వైదిక జన్మ కుండలి & జాతక చక్రం',
      english: 'Your Vedic Horoscope & Natal Chart',
      hindi: 'आपकी वैदिक जन्म कुंडली और राशिफल',
      tamil: 'உங்கள் வேத ஜாதகம் & பிறப்பு விளக்கப்படம்',
      kannada: 'ನಿಮ್ಮ ವೈದಿಕ ಜನ್ಮ ಕುಂಡಲಿ ಮತ್ತು ಜಾತಕ',
      malayalam: 'നിങ്ങളുടെ വേദിക് ജാതകവും ജനന ചാർട്ടും',
      marathi: 'तुमची वैदिक जन्मकुंडली आणि राशीभविष्य',
      gujarati: 'તમારી વૈદિક જન્મ કુંડળી અને રાશિફળ',
      bengali: 'আপনার বৈদিক জন্ম কুণ্ডলী ও রাশিফল',
      punjabi: 'ਤੁਹਾਡੀ ਵੈਦਿਕ ਜਨਮ ਕੁੰਡਲੀ ਅਤੇ ਰਾਸ਼ੀਫਲ',
      odia: 'ଆପଣଙ୍କ ବୈଦିକ ଜନ୍ମ କୁଣ୍ଡଳୀ ଓ ରାଶିଫଳ',
      assamese: 'আপোনাৰ বৈদিক জন্ম কুণ্ডলী আৰু ৰাশিফল',
      konkani: 'तुमची वैदीक जल्म कुंडली आनी राशीभविष्य',
      nepali: 'तपाईंको वैदिक जन्म कुण्डली र राशिफल',
      meitei: 'নহাক্কী বৈদিক কুন্দলি অমসুং রাশিফল',
      mizo: 'I Vedic Horoscope leh Pian Ni Chart',
      kashmiri: 'تُہنٛز کُنڈلی تہٕ راشِ پھَل',
      ladakhi: 'ཁྱེད་ཀྱི་སྐར་རྩིས་དང་སྐྱེས་ཐོ',
    );
  }

  static String lagnaLabel(BuildContext context) {
    return context.strings.localized(
      telugu: 'లగ్నం', english: 'Lagna', hindi: 'लग्न', tamil: 'லக்னம்',
      kannada: 'ಲಗ್ನ', malayalam: 'ലഗ്നം', marathi: 'लग्न', gujarati: 'લગ્ન',
      bengali: 'লগ্ন', punjabi: 'ਲਗਨ', odia: 'ଲଗ୍ନ', assamese: 'লগ্ন',
      konkani: 'लग्न', nepali: 'लग्न', meitei: 'লগ্ন', mizo: 'Lagna',
      kashmiri: 'لَگن', ladakhi: 'ལགྣ',
    );
  }

  static String rasiLabel(BuildContext context) {
    return context.strings.localized(
      telugu: 'జన్మ రాశి', english: 'Moon Sign (Rasi)', hindi: 'जन्म राशि', tamil: 'ஜென்ம ராசி',
      kannada: 'ಜನ್ಮ ರಾಶಿ', malayalam: 'ജന്മരാശി', marathi: 'जन्म रास', gujarati: 'જન્મ રાશિ',
      bengali: 'জন্ম রাশি', punjabi: 'ਜਨਮ ਰਾਸ਼ੀ', odia: 'ଜନ୍ମ ରାଶି', assamese: 'জন্ম ৰাশি',
      konkani: 'जल्म रास', nepali: 'जन्म राशि', meitei: 'পোকপগী রাশি', mizo: 'Rasi',
      kashmiri: 'زَنٛم راشِ', ladakhi: 'སྐྱེས་རཱཤི',
    );
  }
  static String festivalTitle(BuildContext context, int festivalIndex) =>
      PanchangamAstronomicalTranslations.getFestival(context, festivalIndex);

  static String festivalBadge(BuildContext context, int daysAway) =>
      PanchangamAstronomicalTranslations.getFestivalBadge(context, daysAway);

  static String festivalSignificance(BuildContext context) =>
      PanchangamAstronomicalTranslations.getFestivalSignificance(context);

  static String sharePopupTitle(BuildContext context) {
    return context.strings.localized(
      telugu: 'వాట్సాప్ లో షేర్ చేయండి',
      english: 'Share on WhatsApp',
      hindi: 'व्हाट्सएप पर शेयर करें',
      tamil: 'வாட்ஸ்அப்பில் பகிரவும்',
      kannada: 'ವಾಟ್ಸಾಪ್‌ನಲ್ಲಿ ಹಂಚಿಕೊಳ್ಳಿ',
      malayalam: 'വാട്ട്‌സ്ആപ്പിൽ പങ്കിടുക',
      marathi: 'व्हॉट्सअ‍ॅपवर शेअर करा',
      gujarati: 'વોટ્સએપ પર શેર કરો',
      bengali: 'হোয়াটসঅ্যাপে শেয়ার করুন',
      punjabi: 'ਵਟਸਐਪ \'ਤੇ ਸ਼ੇਅਰ ਕਰੋ',
      odia: 'ହ୍ୱାଟ୍ସଆପ୍‌ରେ ଶେୟାର କରନ୍ତୁ',
      assamese: 'হোৱাটছএপত শ্বেয়াৰ কৰক',
      konkani: 'व्हॉट्सअ‍ॅपाचेर शेअर करात',
      nepali: 'व्हाट्सएपमा सेयर गर्नुहोस्',
      meitei: 'ৱাটসএপতা শিয়র তৌবিয়ু',
      mizo: 'WhatsApp-ah share rawh',
      kashmiri: 'واٹس ایپَس پؠٹھ کٔرِو شیئر',
      ladakhi: 'WhatsApp nang na share byed',
    );
  }

  static String sharePopupSubtitle(BuildContext context) {
    return context.strings.localized(
      telugu: 'మీరు ఎలా షేర్ చేయాలనుకుంటున్నారో ఎంచుకోండి',
      english: 'Choose how you want to share',
      hindi: 'चुनें कि आप कैसे शेयर करना चाहते हैं',
      tamil: 'நீங்கள் எவ்வாறு பகிர விரும்புகிறீர்கள் என்பதைத் தேர்வுசெய்க',
      kannada: 'ನೀವು ಹೇಗೆ ಹಂಚಿಕೊಳ್ಳಲು ಬಯಸುತ್ತೀರಿ ಎಂಬುದನ್ನು ಆಯ್ಕೆಮಾಡಿ',
      malayalam: 'നിങ്ങൾ എങ്ങനെ പങ്കിടാൻ ആഗ്രഹിക്കുന്നുവെന്ന് തിരഞ്ഞെടുക്കുക',
      marathi: 'तुम्ही कसे शेअर करू इच्छिता ते निवडा',
      gujarati: 'તમે કેવી રીતે શેર કરવા માંગો છો તે પસંદ કરો',
      bengali: 'আপনি কীভাবে শেয়ার করতে চান তা চয়ন করুন',
      punjabi: 'ਚੁਣੋ ਕਿ ਤੁਸੀਂ ਕਿਵੇਂ ਸ਼ੇਅਰ ਕਰਨਾ ਚਾਹੁੰਦੇ ਹੋ',
      odia: 'ଆପଣ କିପରି ଶେୟାର କରିବାକୁ ଚାହାଁନ୍ତି ବାଛନ୍ତୁ',
      assamese: 'আপুনি কেনেকৈ শ্বেয়াৰ কৰিব বিচাৰে বাছক',
      konkani: 'तुमी कशें शेअर करूंक सोदतात तें वेंचून काडात',
      nepali: 'तपाईं कसरी सेयर गर्न चाहनुहुन्छ छान्नुहोस्',
      meitei: 'নহাক্না করম্না শিয়র তৌবা পাম্বগে খল্লু',
      mizo: 'I share duh dan thlang rawh',
      kashmiri: 'ژٲرِو تۄہہِ کِتھ کٔنۍ چھِو شیئر کَرُن یژھان',
      ladakhi: 'Rang gi khor tsul thon',
    );
  }

  static String freeShareHeading(BuildContext context) {
    return context.strings.localized(
      telugu: 'ఉచితంగా షేర్ చేయండి',
      english: 'Share for Free',
      hindi: 'मुफ्त में शेयर करें',
      tamil: 'இலவசமாக பகிரவும்',
      kannada: 'ಉಚಿತವಾಗಿ ಹಂಚಿಕೊಳ್ಳಿ',
      malayalam: 'സൗജന്യമായി പങ്കിടുക',
      marathi: 'मोफत शेअर करा',
      gujarati: 'મફતમાં શેર કરો',
      bengali: 'বিনামূল্যে শেয়ার করুন',
      punjabi: 'ਮੁਫ਼ਤ ਵਿੱਚ ਸ਼ੇਅਰ ਕਰੋ',
      odia: 'ମାଗଣାରେ ଶେୟାର କରନ୍ତୁ',
      assamese: 'বিনামূলীয়াকৈ শ্বেয়াৰ কৰক',
      konkani: 'फुकट शेअर करात',
      nepali: 'निःशुल्क सेयर गर्नुहोस्',
      meitei: 'মমাক নত্তনা শিয়র তৌবিয়ু',
      mizo: 'A thlawnin share rawh',
      kashmiri: 'مُفتس منٛز کٔرِو شیئر',
      ladakhi: 'Thong ba med par share byed',
    );
  }

  static String freeShareDescription(BuildContext context) {
    return context.strings.localized(
      telugu: 'చిన్న ప్రకటన (Ad) చూసి ఉచితంగా షేర్ చేయండి.',
      english: 'Watch a short ad to share for free.',
      hindi: 'मुफ्त में शेयर करने के लिए एक छोटा विज्ञापन देखें।',
      tamil: 'இலவசமாக பகிர ஒரு சிறிய விளம்பரத்தைப் பாருங்கள்.',
      kannada: 'ಉಚಿತವಾಗಿ ಹಂಚಿಕೊಳ್ಳಲು ಒಂದು ಸಣ್ಣ ಜಾಹೀರಾತು ವೀಕ್ಷಿಸಿ.',
      malayalam: 'സൗജന്യമായി പങ്കിടുന്നതിന് ചെറിയ പരസ്യം കാണുക.',
      marathi: 'मोफत शेअर करण्यासाठी एक छोटी जाहिरात पहा.',
      gujarati: 'મફતમાં શેર કરવા માટે એક નાની જાહેરાત જુઓ.',
      bengali: 'বিনামূল্যে শেয়ার করতে একটি ছোট বিজ্ঞাপন দেখুন।',
      punjabi: 'ਮੁਫ਼ਤ ਸ਼ੇਅਰ ਕਰਨ ਲਈ ਇੱਕ ਛੋਟਾ ਇਸ਼ਤਿਹਾਰ ਦੇਖੋ।',
      odia: 'ମାଗଣାରେ ଶେୟାର କରିବାକୁ ଏକ ଛୋଟ ବିଜ୍ଞାପନ ଦେଖନ୍ତୁ।',
      assamese: 'বিনামূলীয়াকৈ শ্বেয়াৰ কৰিবলৈ এটা চুটি বিজ্ঞাপন চাওক।',
      konkani: 'फुकट शेअर करपाक एक ल्हान जाहिरात पळयात.',
      nepali: 'निःशुल्क सेयर गर्न एउटा छोटो विज्ञापन हेर्नुहोस्।',
      meitei: 'মমাক নত্তনা শিয়র তৌনবা অপীকপা এদ অমা য়েংবীয়ু।',
      mizo: 'A thlawn a share turin ad tawi en rawh.',
      kashmiri: 'مُفت شیئر کرنہ خٲطر وُچھِو اَکھ لۄکُٹ اشتہار۔',
      ladakhi: 'Free share bya la ad thungnu zhig thos.',
    );
  }

  static String watchAdAndShareBtn(BuildContext context) {
    return context.strings.localized(
      telugu: 'ప్రకటన చూసి షేర్ చేయండి',
      english: 'Watch Ad & Share',
      hindi: 'विज्ञापन देखकर शेयर करें',
      tamil: 'விளம்பரம் பார்த்து பகிரவும்',
      kannada: 'ಜಾಹೀರಾತು ನೋಡಿ ಹಂಚಿಕೊಳ್ಳಿ',
      malayalam: 'പരസ്യം കണ്ട് പങ്കിടുക',
      marathi: 'जाहिरात पाहून शेअर करा',
      gujarati: 'જાહેરાત જોઈને શેર કરો',
      bengali: 'বিজ্ঞাপন দেখে শেয়ার করুন',
      punjabi: 'ਇਸ਼ਤਿਹਾਰ ਦੇਖ ਕੇ ਸ਼ੇਅਰ ਕਰੋ',
      odia: 'ବିଜ୍ଞାପନ ଦେଖି ଶେୟାର କରନ୍ତୁ',
      assamese: 'বিজ্ঞাপন চাই শ্বেয়াৰ কৰক',
      konkani: 'जाहिरात पळवून शेअर करात',
      nepali: 'विज्ञापन हेरेर सेयर गर्नुहोस्',
      meitei: 'এদ য়েংলগা শিয়র তৌবিয়ু',
      mizo: 'Ad en zawhah share rawh',
      kashmiri: 'اشتہار وُچھِتھ کٔرِو شیئر',
      ladakhi: 'Ad thos te share byed',
    );
  }

  static String proShareHeading(BuildContext context) {
    return context.strings.localized(
      telugu: 'ప్రకటనలు లేకుండా షేర్ చేయండి',
      english: 'Share Without Ads',
      hindi: 'बिना विज्ञापन के शेयर करें',
      tamil: 'விளம்பரங்கள் இல்லாமல் பகிரவும்',
      kannada: 'ಜಾಹೀರಾತುಗಳಿಲ್ಲದೆ ಹಂಚಿಕೊಳ್ಳಿ',
      malayalam: 'പരസ്യങ്ങളില്ലാതെ പങ്കിടുക',
      marathi: 'जाहिरातींशिवाय शेअर करा',
      gujarati: 'જાહેરાતો વિના શેર કરો',
      bengali: 'বিজ্ঞাপন ছাড়া শেয়ার করুন',
      punjabi: 'ਬਿਨਾਂ ਇਸ਼ਤਿਹਾਰਾਂ ਦੇ ਸ਼ੇਅਰ ਕਰੋ',
      odia: 'ବିନା ବିଜ୍ଞାପନରେ ଶେୟାର କରନ୍ତୁ',
      assamese: 'বিজ্ঞাপন নোহোৱাকৈ শ্বেয়াৰ কৰক',
      konkani: 'जाहिरातीं बगर शेअर करात',
      nepali: 'विज्ञापन बिना सेयर गर्नुहोस्',
      meitei: 'এদশিং য়াওদনা শিয়র তৌবিয়ু',
      mizo: 'Ad awm lovin share rawh',
      kashmiri: 'اشتہارَن وَرٲے کٔرِو شیئر',
      ladakhi: 'Ad med par share byed',
    );
  }

  static String proShareDescription(BuildContext context) {
    return context.strings.localized(
      telugu: 'యాడ్స్ లేని అనుభవం, మీ ఫోటో & పేరుతో అపరిమిత పోస్టర్లు (1 నెల / 1 సంవత్సరం ప్లాన్).',
      english: 'Ad-free experience, unlimited posters with your photo & name (1 Month / 1 Year plan).',
      hindi: 'विज्ञापन-मुक्त अनुभव, आपकी फोटो और नाम के साथ असीमित पोस्टर (1 माह / 1 वर्ष प्लान)।',
      tamil: 'விளம்பரமில்லா அனுபவம், உங்கள் புகைப்படம் மற்றும் பெயருடன் வரம்பற்ற போஸ்டர்கள் (1 மாதம் / 1 ஆண்டு திட்டம்).',
      kannada: 'ಜಾಹೀರಾತು ಮುಕ್ತ ಅನುಭವ, ನಿಮ್ಮ ಫೋಟೋ ಮತ್ತು ಹೆಸರಿನೊಂದಿಗೆ ಅನಿಯಮಿತ ಪೋಸ್ಟರ್‌ಗಳು (1 ತಿಂಗಳು / 1 ವರ್ಷ ಯೋಜನೆ).',
      malayalam: 'പരസ്യരഹിത അനുഭവം, നിങ്ങളുടെ ഫോട്ടോയും പേരും സഹിതം പരിധിയില്ലാത്ത പോസ്റ്ററുകൾ (1 മാസം / 1 വർഷം പ്ലാൻ).' ,
      marathi: 'जाहिरात-मुक्त अनुभव, तुमच्या फोटो आणि नावासह अमर्यादित पोस्टर्स (1 महिना / 1 वर्ष प्लॅन).',
      gujarati: 'જાહેરાત મુક્ત અનુભવ, તમારા ફોટો અને નામ સાથે અમર્યાદિત પોસ્ટર્સ (1 મહિનો / 1 વર્ષ પ્લાન).',
      bengali: 'বিজ্ঞাপনমুক্ত অভিজ্ঞতা, আপনার ছবি ও নামসহ আনলিমিটেড পোস্টার (১ মাস / ১ বছর প্ল্যান)।',
      punjabi: 'ਇਸ਼ਤਿਹਾਰ-ਮੁਕਤ ਅਨੁਭਵ, ਤੁਹਾਡੀ ਫੋਟੋ ਅਤੇ ਨਾਮ ਨਾਲ ਅਸੀਮਤ ਪੋਸਟਰ (1 ਮਹੀਨਾ / 1 ਸਾਲ ਪਲਾਨ)।',
      odia: 'ବିଜ୍ଞାପନ-ମୁକ୍ତ ଅନୁଭୂତି, ଆପଣଙ୍କ ଫଟୋ ଏବଂ ନାମ ସହ ଅସୀମିତ ପୋଷ୍ଟର୍ (୧ ମାସ / ୧ ବର୍ଷ ପ୍ଲାନ୍)।',
      assamese: 'বিজ্ঞাপনহীন অভিজ্ঞতা, আপোনাৰ ফটো আৰু নামৰ সৈতে সীমাহীন পোষ্টাৰ (১ মাহ / ১ বছৰৰ প্লেন)।',
      konkani: 'जाहिरात-मुक्त अणभव, तुमच्या फोटो आनी नांवासयत अमर्यादित पोस्टर्स (1 म्हयनो / 1 वर्स प्लॅन).',
      nepali: 'विज्ञापन-रहित अनुभव, आफ्नो फोटो र नामसहित असीमित पोस्टरहरू (१ महिना / १ वर्ष योजना)।',
      meitei: 'এদ-লৈতবা এক্সপীরিয়েন্স, নহাক্কী ফটো অমসুং মমিংগা লোয়ননা অহুমশুবা পোস্তরশিং (১ থা / ১ চহি প্লান)।',
      mizo: 'Ad awm lohna, i photo leh hming nen poster tam tak (thla 1 / kum 1 plan).',
      kashmiri: 'اشتہارَن وَرٲے تجرُبہ، تۄہندِس فوٹو تہ ناو سٲتھ بے شمار پوسٹر (1 رؠتھ / 1 ؤری پلٛان)۔',
      ladakhi: 'Ad med pai experience, rang gi photo dang ming che poster mangpo (zla-ba 1 / lo 1 plan).',
    );
  }

  static String subscribeNowBtn(BuildContext context) {
    return context.strings.localized(
      telugu: 'సబ్‌స్క్రయిబ్ చేసుకోండి',
      english: 'Subscribe Now',
      hindi: 'अभी सब्सक्राइब करें',
      tamil: 'இப்போதே சந்தா செலுத்துங்கள்',
      kannada: 'ಈಗಲೇ ಸಬ್‌ಸ್ಕ್ರೈಬ್ ಮಾಡಿ',
      malayalam: 'ഇപ്പോൾ സബ്സ്ക്രൈബ് ചെയ്യുക',
      marathi: 'आत्ताच सबस्क्राइब करा',
      gujarati: 'હવે સબ્સ્ક્રાઇબ કરો',
      bengali: 'এখনই সাবস্ক্রাইব করুন',
      punjabi: 'ਹੁਣੇ ਸਬਸਕ੍ਰਾਈਬ ਕਰੋ',
      odia: 'ବର୍ତ୍ତମାନ ସବସ୍କ୍ରାଇବ କରନ୍ତୁ',
      assamese: 'এতিয়াই চাবস্ক্ৰাইব কৰক',
      konkani: 'आताच सबस्क्राइब करात',
      nepali: 'अहिले सदस्यता लिनुहोस्',
      meitei: 'হৌজিক সাবস্ক্রাইব তৌবিয়ু',
      mizo: 'Tunah subscribe rawh',
      kashmiri: 'وۄنۍ کٔرِو سبسکرائب',
      ladakhi: 'Da-lta subscribe byed',
    );
  }

  static String preparingAdToast(BuildContext context) {
    return context.strings.localized(
      telugu: 'ప్రకటన సిద్ధమవుతోంది...',
      english: 'Preparing ad...',
      hindi: 'विज्ञापन तैयार हो रहा है...',
      tamil: 'விளம்பரம் தயாராகிறது...',
      kannada: 'ಜಾಹೀರಾತು ಸಿದ್ಧವಾಗುತ್ತಿದೆ...',
      malayalam: 'പരസ്യം തയ്യാറാകുന്നു...',
      marathi: 'जाहिरात तयार होत आहे...',
      gujarati: 'જાહેરાત તૈયાર થઈ રહી છે...',
      bengali: 'বিজ্ঞাপন তৈরি হচ্ছে...',
      punjabi: 'ਇਸ਼ਤਿਹਾਰ ਤਿਆਰ ਹੋ ਰਿਹਾ ਹੈ...',
      odia: 'ବିଜ୍ଞାପନ ପ୍ରସ୍ତୁତ ହେଉଛି...',
      assamese: 'বিজ্ঞাপন প্ৰস্তুত হৈছে...',
      konkani: 'जाहिरात तयार जाता...',
      nepali: 'विज्ञापन तयार हुँदैछ...',
      meitei: 'এদ শেম-শাবা তৌরি...',
      mizo: 'Ad buatsaih mek a ni...',
      kashmiri: 'اشتہار چھُ تیار گژھان...',
      ladakhi: 'Ad thungnu thon...',
    );
  }


  static String simplePopupTitle(BuildContext context) {
    return context.strings.localized(
      telugu: 'వాట్సాప్ షేర్',
      english: 'WhatsApp Share',
      hindi: 'व्हाट्सएप शेयर',
      tamil: 'வாட்ஸ்அப் பகிர்வு',
      kannada: 'ವಾಟ್ಸಾಪ್ ಹಂಚಿಕೆ',
      malayalam: 'വാട്ട്‌സ്ആപ്പ് ഷെയർ',
      marathi: 'व्हॉट्सअ‍ॅप शेअर',
      gujarati: 'વોટ્સએપ શેર',
      bengali: 'হোয়াটসঅ্যাপ শেয়ার',
      punjabi: 'ਵਟਸਐਪ ਸ਼ੇਅਰ',
      odia: 'ହ୍ୱାଟ୍ସଆପ୍ ଶେୟାର',
      assamese: 'হোৱাটছএপ শ্বেয়াৰ',
      konkani: 'व्हॉट्सअ‍ॅप शेअर',
      nepali: 'व्हाट्सएप सेयर',
      meitei: 'ৱাটসএপ শিয়র',
      mizo: 'WhatsApp Share',
      kashmiri: 'واٹس ایپ شیئر',
      ladakhi: 'WhatsApp Share',
    );
  }

  static String simplePopupSubtitle(BuildContext context) {
    return context.strings.localized(
      telugu: 'ఎలా షేర్ చేయాలనుకుంటున్నారు?',
      english: 'How would you like to share?',
      hindi: 'आप कैसे शेयर करना चाहते हैं?',
      tamil: 'எவ்வாறு பகிர விரும்புகிறீர்கள்?',
      kannada: 'ಹೇಗೆ ಹಂಚಿಕೊಳ್ಳಲು ಬಯಸುತ್ತೀರಿ?',
      malayalam: 'എങ്ങനെ പങ്കിടാൻ ആഗ്രഹിക്കുന്നു?',
      marathi: 'तुम्ही कसे शेअर करू इच्छिता?',
      gujarati: 'તમે કેવી રીતે શેર કરવા માંગો છો?',
      bengali: 'কীভাবে শেয়ার করতে চান?',
      punjabi: 'ਤੁਸੀਂ ਕਿਵੇਂ ਸ਼ੇਅਰ ਕਰਨਾ ਚਾਹੁੰਦੇ ਹੋ?',
      odia: 'କିପରି ଶେୟାର କରିବାକୁ ଚାହାଁନ୍ତି?',
      assamese: 'কেনেকৈ শ্বেয়াৰ কৰিব বিচাৰে?',
      konkani: 'कशें शेअर करूंक सोदतात?',
      nepali: 'कसरी सेयर गर्न चाहनुहुन्छ?',
      meitei: 'করম্না শিয়র তৌবা পাম্বগে?',
      mizo: 'I share duh dan thlang rawh',
      kashmiri: 'کِتھ کٔنۍ چھِو شیئر کَرُن یژھان؟',
      ladakhi: 'Tsul thon',
    );
  }

  static String simpleFreeShareBtn(BuildContext context) {
    return context.strings.localized(
      telugu: 'యాడ్ చూసి షేర్ చేయండి (ఉచితం)',
      english: 'Watch Ad & Share (Free)',
      hindi: 'विज्ञापन देखकर शेयर करें (मुफ्त)',
      tamil: 'விளம்பரம் பார்த்து பகிரவும் (இலவசம்)',
      kannada: 'ಜಾಹೀರಾತು ನೋಡಿ ಹಂಚಿಕೊಳ್ಳಿ (ಉಚಿತ)',
      malayalam: 'പരസ്യം കണ്ട് പങ്കിടുക (സൗജന്യം)',
      marathi: 'जाहिरात पाहून शेअर करा (मोफत)',
      gujarati: 'જાહેરાત જોઈને શેર કરો (મફત)',
      bengali: 'বিজ্ঞাপন দেখে শেয়ার করুন (ফ্রি)',
      punjabi: 'ਇਸ਼ਤਿਹਾਰ ਦੇਖ ਕੇ ਸ਼ੇਅਰ ਕਰੋ (ਮੁਫ਼ਤ)',
      odia: 'ବିଜ୍ଞାପନ ଦେଖି ଶେୟାର କରନ୍ତୁ (ମାଗଣା)',
      assamese: 'বিজ্ঞাপন চাই শ্বেয়াৰ কৰক (বিনামূলীয়া)',
      konkani: 'जाहिरात पळवून शेअर करात (फुकट)',
      nepali: 'विज्ञापन हेरेर सेयर गर्नुहोस् (निःशुल्क)',
      meitei: 'এদ য়েংলগা শিয়র তৌবিয়ু (ফ্রি)',
      mizo: 'Ad en zawhah share rawh (Free)',
      kashmiri: 'اشتہار وُچھِتھ کٔرِو شیئر (مُفت)',
      ladakhi: 'Ad thos te share byed (Free)',
    );
  }

  static String simpleProSubscribeBtn(BuildContext context) {
    return context.strings.localized(
      telugu: 'సబ్‌స్క్రయిబ్ - నో యాడ్స్',
      english: 'Subscribe - No Ads',
      hindi: 'सब्सक्राइब करें - कोई विज्ञापन नहीं',
      tamil: 'சந்தா செலுத்துங்கள் - விளம்பரமில்லை',
      kannada: 'ಸಬ್‌ಸ್ಕ್ರೈಬ್ - ಜಾಹೀರಾತುಗಳಿಲ್ಲ',
      malayalam: 'സബ്സ്ക്രൈബ് ചെയ്യുക - പരസ്യങ്ങളില്ല',
      marathi: 'सबस्क्राइब करा - जाहिराती नाहीत',
      gujarati: 'સબ્સ્ક્રાઇબ કરો - જાહેરાત મુક્ત',
      bengali: 'সাবস্ক্রাইব করুন - নো অ্যাডস',
      punjabi: 'ਸਬਸਕ੍ਰਾਈਬ ਕਰੋ - ਕੋਈ ਇਸ਼ਤਿਹਾਰ ਨਹੀਂ',
      odia: 'ସବସ୍କ୍ରାଇବ କରନ୍ତୁ - ନୋ ଆଡ୍ସ',
      assamese: 'চাবস্ক্ৰাইব কৰক - বিজ্ঞাপনহীন',
      konkani: 'सबस्क्राइब करात - जाहिराती ना',
      nepali: 'सदस्यता लिनुहोस् - विज्ञापन बिना',
      meitei: 'সাবস্ক্রাইব তৌবিয়ু - এদ লৈতবা',
      mizo: 'Subscribe rawh - Ad awm lo',
      kashmiri: 'سبسکرائب کٔرِو - اشتہارَن وَرٲے',
      ladakhi: 'Subscribe byed - Ad med',
    );
  }

  static String simpleCancelBtn(BuildContext context) {
    return context.strings.localized(
      telugu: 'రద్దు',
      english: 'Cancel',
      hindi: 'रद्द करें',
      tamil: 'ரத்து',
      kannada: 'ರದ್ದುಮಾಡಿ',
      malayalam: 'റദ്ദാക്കുക',
      marathi: 'रद्द करा',
      gujarati: 'રદ કરો',
      bengali: 'বাতিল',
      punjabi: 'ਰੱਦ ਕਰੋ',
      odia: 'ବାତିଲ୍ କରନ୍ତୁ',
      assamese: 'বাতিল কৰক',
      konkani: 'रद्द करात',
      nepali: 'रद्द गर्नुहोस्',
      meitei: 'তৌদবা',
      mizo: 'Sut rawh',
      kashmiri: 'کینسل',
      ladakhi: 'Cancel',
    );
  }

  static String subscriptionSuccessToast(BuildContext context) {
    return context.strings.localized(
      telugu: 'సబ్‌స్క్రిప్షన్ విజయవంతమైంది!',
      english: 'Subscription successful!',
      hindi: 'सदस्यता सफल!',
      tamil: 'சந்தா வெற்றிகரமாக முடிந்தது!',
      kannada: 'ಚಂದಾದಾರಿಕೆ ಯಶಸ್ವಿಯಾಗಿದೆ!',
      malayalam: 'സബ്‌സ്‌ക്രിപ്ഷൻ വിജയകരമായി!',
      marathi: 'सदस्यता यशस्वी!',
      gujarati: 'સબ્સ્ક્રિપ્શન સફળ થયું!',
      bengali: 'সাবস্ক্রিপশন সফল হয়েছে!',
      punjabi: 'ਸਬਸਕ੍ਰਿਪਸ਼ਨ ਸਫਲ ਰਹੀ!',
      odia: 'ସବସ୍କ୍ରିପସନ୍ ସଫଳ ହେଲା!',
      assamese: 'চাবস্ক্ৰিপচন সফল হ’ল!',
      konkani: 'वर्गणी यशस्वी जाली!',
      nepali: 'सदस्यता सफल भयो!',
      meitei: 'সবস্ক্রিপসন মায় পাক্লে!',
      mizo: 'Subscription a hlawhtling!',
      kashmiri: 'سبسکرپشن کامیاب!',
      ladakhi: 'མངགས་ཉོ་ལེགས་འགྲུབ་བྱུང!',
    );
  }

}
