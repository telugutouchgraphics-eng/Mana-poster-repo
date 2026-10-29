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

  static String luckyColor(BuildContext context) {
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

  static String favorableDirection(BuildContext context) {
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

  static String rasiTitle(BuildContext context, String rasiTelugu, String rasiEnglish) {
    return context.strings.localized(
      telugu: '$rasiTelugu రాశి ($rasiEnglish)',
      english: '$rasiEnglish ($rasiTelugu)',
      hindi: '$rasiTelugu राशि ($rasiEnglish)',
      tamil: '$rasiTelugu ராசி ($rasiEnglish)',
      kannada: '$rasiTelugu ರಾಶಿ ($rasiEnglish)',
      malayalam: '$rasiTelugu രാശി ($rasiEnglish)',
      marathi: '$rasiTelugu रास ($rasiEnglish)',
      gujarati: '$rasiTelugu રાશિ ($rasiEnglish)',
      bengali: '$rasiTelugu রাশি ($rasiEnglish)',
      punjabi: '$rasiTelugu ਰਾਸ਼ੀ ($rasiEnglish)',
      odia: '$rasiTelugu ରାଶି ($rasiEnglish)',
      assamese: '$rasiTelugu ৰাশি ($rasiEnglish)',
      konkani: '$rasiTelugu रास ($rasiEnglish)',
      nepali: '$rasiTelugu राशि ($rasiEnglish)',
      meitei: '$rasiTelugu রাসি ($rasiEnglish)',
      mizo: '$rasiEnglish ($rasiTelugu)',
      kashmiri: '$rasiTelugu راش ($rasiEnglish)',
      ladakhi: '$rasiTelugu སྐར་མ ($rasiEnglish)',
    );
  }

  static String rasiDailyHoroscope(BuildContext context, String rasiName) {
    return context.strings.localized(
      telugu: '$rasiName రాశి దినఫలం',
      english: '$rasiName Daily Horoscope',
      hindi: '$rasiName दैनिक राशिफल',
      tamil: '$rasiName தினசரி ராசிபலன்',
      kannada: '$rasiName ದಿನ ಭವಿಷ್ಯ',
      malayalam: '$rasiName ദിവസേനയുള്ള രാശിഫലം',
      marathi: '$rasiName दैनिक राशीभविष्य',
      gujarati: '$rasiName દૈનિક રાશિફળ',
      bengali: '$rasiName দৈনিক রাশিফল',
      punjabi: '$rasiName ਰੋਜ਼ਾਨਾ ਰਾਸ਼ੀਫਲ',
      odia: '$rasiName ଦୈନିକ ରାଶିଫଳ',
      assamese: '$rasiName দৈনিক ৰাশিফল',
      konkani: '$rasiName दिसाळें राशीभविष्य',
      nepali: '$rasiName दैनिक राशिफल',
      meitei: '$rasiName নুমিৎ খুদিংগী রাসিফল',
      mizo: '$rasiName Ni tin Horoscope',
      kashmiri: '$rasiName روزانہ راشِ پھل',
      ladakhi: '$rasiName ཉིན་རེའི་སྐར་རྩིས',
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
      meitei: 'জ্যোতিষগী ৱাফমশিং অসি অরিবা বৈদিক কাংলোনদা য়ুম্ফم ওইরগা ইকায়খুম্নবগা লোয়ননা ফোংদোকপনি।',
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
}
