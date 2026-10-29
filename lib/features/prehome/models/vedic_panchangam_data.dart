/// Location for astronomical and sunrise/sunset calculations
class PanchangamLocation {
  const PanchangamLocation({
    required this.id,
    required this.nameTelugu,
    required this.nameEnglish,
    required this.latitude,
    required this.longitude,
    this.ianaTimezone = 'Asia/Kolkata',
  });

  final String id;
  final String nameTelugu;
  final String nameEnglish;
  final double latitude;
  final double longitude;
  final String ianaTimezone;
}

/// Complete astronomical and Vedic elements for a single day
class PanchangamDayData {
  const PanchangamDayData({
    required this.date,
    required this.location,
    required this.samvatsaram,
    required this.ayanam,
    required this.ruthu,
    required this.masam,
    required this.paksham,
    required this.tithi,
    required this.tithiEndTime,
    required this.vaaram,
    required this.nakshatram,
    required this.nakshatraEndTime,
    required this.nakshatraPada,
    required this.yogam,
    required this.karanam,
    required this.sunriseTime,
    required this.sunsetTime,
    required this.rahuKalam,
    required this.yamagandam,
    required this.gulikaKalam,
    required this.abhijitMuhurtham,
    required this.amritaKalam,
    required this.durmuhurtham,
    required this.varjyam,
    required this.brahmaMuhurtham,
    required this.moonRasiIndex,
    required this.specialOccasion,
    this.samvatsaraIndex = 0,
    this.isUttarayanam = true,
    this.solarMonthIndex = 0,
    this.ruthuIndex = 0,
    this.masamIndex = 0,
    this.isShukla = true,
    this.tithiIndex = 0,
    this.tithiEndDateTime,
    this.isTithiNextDaySunrise = false,
    this.isTithiTomorrow = false,
    this.nakshatraIndex = 0,
    this.nakshatraEndDateTime,
    this.isNakshatraNextDaySunrise = false,
    this.isNakshatraTomorrow = false,
    this.yogaIndex = 0,
    this.karanaIndex = 0,
    this.weekdayIndex = 1,
  });

  final DateTime date;
  final PanchangamLocation location;
  final String samvatsaram;
  final String ayanam;
  final String ruthu;
  final String masam;
  final String paksham;
  final String tithi;
  final String tithiEndTime;
  final String vaaram;
  final String nakshatram;
  final String nakshatraEndTime;
  final int nakshatraPada;
  final String yogam;
  final String karanam;
  final String sunriseTime;
  final String sunsetTime;
  final String rahuKalam;
  final String yamagandam;
  final String gulikaKalam;
  final String abhijitMuhurtham;
  final String amritaKalam;
  final String durmuhurtham;
  final String varjyam;
  final String brahmaMuhurtham;
  final int moonRasiIndex; // 0=Mesha, 1=Vrishabha...
  final String? specialOccasion;
  final int samvatsaraIndex;
  final bool isUttarayanam;
  final int solarMonthIndex;
  final int ruthuIndex;
  final int masamIndex;
  final bool isShukla;
  final int tithiIndex;
  final DateTime? tithiEndDateTime;
  final bool isTithiNextDaySunrise;
  final bool isTithiTomorrow;
  final int nakshatraIndex;
  final DateTime? nakshatraEndDateTime;
  final bool isNakshatraNextDaySunrise;
  final bool isNakshatraTomorrow;
  final int yogaIndex;
  final int karanaIndex;
  final int weekdayIndex;
}

/// Daily Vedic Astrology & Horoscope prediction for a single Rasi
class RasiPhalamData {
  const RasiPhalamData({
    required this.rasiIndex,
    required this.rasiTelugu,
    required this.rasiEnglish,
    required this.symbol,
    required this.generalOverview,
    required this.careerWork,
    required this.wealthFinance,
    required this.healthFamily,
    required this.luckyNumber,
    required this.luckyColor,
    required this.favorableDirection,
    required this.isChandrashtamam,
    required this.remedyDevata,
    required this.favorableRating, // 1 to 5 stars
    this.houseCategory = 3,
    this.luckyColorIndex = 0,
    this.favorableDirectionIndex = 0,
    this.remedyDevataIndex = 0,
  });

  final int rasiIndex;
  final String rasiTelugu;
  final String rasiEnglish;
  final String symbol;
  final String generalOverview;
  final String careerWork;
  final String wealthFinance;
  final String healthFamily;
  final int luckyNumber;
  final String luckyColor;
  final String favorableDirection;
  final bool isChandrashtamam;
  final String remedyDevata;
  final int favorableRating;
  final int houseCategory;
  final int luckyColorIndex;
  final int favorableDirectionIndex;
  final int remedyDevataIndex;
}

/// Upcoming traditional Hindu festivals and vratams
class FestivalEventData {
  const FestivalEventData({
    required this.titleTelugu,
    required this.titleEnglish,
    required this.date,
    required this.significanceTelugu,
    required this.significanceEnglish,
    this.badgeText,
    this.festivalIndex = 0,
    this.daysAway = 0,
  });

  final String titleTelugu;
  final String titleEnglish;
  final DateTime date;
  final String significanceTelugu;
  final String significanceEnglish;
  final String? badgeText;
  final int festivalIndex;
  final int daysAway;
}

/// User Birth Details Profile for Personalized Kundali & Horoscope
class UserBirthProfile {
  const UserBirthProfile({
    required this.dateOfBirth,
    this.birthHour = 12,
    this.birthMinute = 0,
    this.hasExactTime = true,
    required this.birthPlaceName,
    required this.latitude,
    required this.longitude,
    this.ianaTimezone = 'Asia/Kolkata',
    this.userName = '',
    this.gender = '',
  });

  final DateTime dateOfBirth;
  final int birthHour;
  final int birthMinute;
  final bool hasExactTime;
  final String birthPlaceName;
  final double latitude;
  final double longitude;
  final String ianaTimezone;
  final String userName;
  final String gender;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'dob': dateOfBirth.toIso8601String(),
      'hour': birthHour,
      'minute': birthMinute,
      'exactTime': hasExactTime,
      'place': birthPlaceName,
      'lat': latitude,
      'lng': longitude,
      'tz': ianaTimezone,
      'name': userName,
      'gender': gender,
    };
  }

  factory UserBirthProfile.fromMap(Map<String, dynamic> map) {
    return UserBirthProfile(
      dateOfBirth: DateTime.tryParse(map['dob']?.toString() ?? '') ?? DateTime(1995, 1, 1),
      birthHour: (map['hour'] as num?)?.toInt() ?? 12,
      birthMinute: (map['minute'] as num?)?.toInt() ?? 0,
      hasExactTime: map['exactTime'] as bool? ?? true,
      birthPlaceName: map['place']?.toString() ?? '',
      latitude: (map['lat'] as num?)?.toDouble() ?? 0.0,
      longitude: (map['lng'] as num?)?.toDouble() ?? 0.0,
      ianaTimezone: map['tz']?.toString() ?? 'Asia/Kolkata',
      userName: map['name']?.toString() ?? '',
      gender: map['gender']?.toString() ?? '',
    );
  }

  UserBirthProfile copyWith({
    DateTime? dateOfBirth,
    int? birthHour,
    int? birthMinute,
    bool? hasExactTime,
    String? birthPlaceName,
    double? latitude,
    double? longitude,
    String? ianaTimezone,
    String? userName,
    String? gender,
  }) {
    return UserBirthProfile(
      dateOfBirth: dateOfBirth ?? this.dateOfBirth,
      birthHour: birthHour ?? this.birthHour,
      birthMinute: birthMinute ?? this.birthMinute,
      hasExactTime: hasExactTime ?? this.hasExactTime,
      birthPlaceName: birthPlaceName ?? this.birthPlaceName,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      ianaTimezone: ianaTimezone ?? this.ianaTimezone,
      userName: userName ?? this.userName,
      gender: gender ?? this.gender,
    );
  }
}

/// Comprehensive Personalized Vedic Kundali & Daily Gochara Transit Report
class PersonalKundaliData {
  const PersonalKundaliData({
    required this.lagnaIndex,
    required this.lagnaNameTelugu,
    required this.lagnaNameEnglish,
    required this.lagnaDegree,
    required this.janmaRasiIndex,
    required this.janmaRasiTelugu,
    required this.janmaRasiEnglish,
    required this.janmaNakshatraIndex,
    required this.janmaNakshatraTelugu,
    required this.janmaNakshatraEnglish,
    required this.nakshatraPada,
    required this.runningMahaDashaLordTelugu,
    required this.runningMahaDashaLordEnglish,
    required this.runningAntarDashaLordTelugu,
    required this.runningAntarDashaLordEnglish,
    required this.dashaYearsRemaining,
    required this.isChandrashtamam,
    required this.sadeSatiStatusTelugu,
    required this.sadeSatiStatusEnglish,
    required this.guruBalamStatusTelugu,
    required this.guruBalamStatusEnglish,
    required this.dailyAuspiciousScore,
    required this.dailyHighlightTelugu,
    required this.dailyHighlightEnglish,
    required this.careerWorkTelugu,
    required this.careerWorkEnglish,
    required this.wealthFinanceTelugu,
    required this.wealthFinanceEnglish,
    required this.healthWellnessTelugu,
    required this.healthWellnessEnglish,
    required this.familyRelationshipsTelugu,
    required this.familyRelationshipsEnglish,
    required this.favorableHoursTelugu,
    required this.favorableHoursEnglish,
    required this.cautionHoursTelugu,
    required this.cautionHoursEnglish,
    required this.remedyDevataTelugu,
    required this.remedyDevataEnglish,
    required this.remedyMantraTelugu,
    required this.remedyMantraEnglish,
    required this.isBirthTimeEstimated,
    required this.disclaimerTelugu,
    required this.disclaimerEnglish,
    this.runningMahaDashaLordIndex = 0,
    this.runningAntarDashaLordIndex = 0,
    this.sadeSatiStatusIndex = 0,
    this.guruBalamStatusIndex = 0,
    this.remedyDevataIndex = 0,
  });

  final int lagnaIndex;
  final String lagnaNameTelugu;
  final String lagnaNameEnglish;
  final double lagnaDegree;
  final int janmaRasiIndex;
  final String janmaRasiTelugu;
  final String janmaRasiEnglish;
  final int janmaNakshatraIndex;
  final String janmaNakshatraTelugu;
  final String janmaNakshatraEnglish;
  final int nakshatraPada;
  final String runningMahaDashaLordTelugu;
  final String runningMahaDashaLordEnglish;
  final String runningAntarDashaLordTelugu;
  final String runningAntarDashaLordEnglish;
  final double dashaYearsRemaining;
  final bool isChandrashtamam;
  final String sadeSatiStatusTelugu;
  final String sadeSatiStatusEnglish;
  final String guruBalamStatusTelugu;
  final String guruBalamStatusEnglish;
  final int dailyAuspiciousScore;
  final String dailyHighlightTelugu;
  final String dailyHighlightEnglish;
  final String careerWorkTelugu;
  final String careerWorkEnglish;
  final String wealthFinanceTelugu;
  final String wealthFinanceEnglish;
  final String healthWellnessTelugu;
  final String healthWellnessEnglish;
  final String familyRelationshipsTelugu;
  final String familyRelationshipsEnglish;
  final String favorableHoursTelugu;
  final String favorableHoursEnglish;
  final String cautionHoursTelugu;
  final String cautionHoursEnglish;
  final String remedyDevataTelugu;
  final String remedyDevataEnglish;
  final String remedyMantraTelugu;
  final String remedyMantraEnglish;
  final bool isBirthTimeEstimated;
  final String disclaimerTelugu;
  final String disclaimerEnglish;
  final int runningMahaDashaLordIndex;
  final int runningAntarDashaLordIndex;
  final int sadeSatiStatusIndex;
  final int guruBalamStatusIndex;
  final int remedyDevataIndex;
}
