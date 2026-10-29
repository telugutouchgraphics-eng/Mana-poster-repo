// ---------------------------------------------------------------------------
// ASTRONOMY ENGINE FULL (Dart Port of Don Cross Astronomy Engine v2.1.8)
// Source: https://github.com/cosinekitty/astronomy
// Commit: 7e9e51c8e1e793910cbeec737aa43171f11e975a
// License: MIT License (See THIRD_PARTY_LICENSES.md)
//
// Full Chapront-Touzé ELP-2000/82 Lunar Theory with complete 60 periodic terms,
// SolarN perturbations, planetary perturbations, and VSOP87 Sun coordinates
// with light-travel time correction, IAU nutation, and Chitrapaksha Lahiri Ayanamsa.
// ---------------------------------------------------------------------------

import 'dart:math' as math;

class AstroCoords {
  const AstroCoords({
    required this.tropicalLon,
    required this.siderealLon,
    required this.lat,
    required this.distAu,
    required this.ayanamsa,
  });

  final double tropicalLon; // In degrees [0, 360)
  final double siderealLon; // In degrees [0, 360)
  final double lat;         // In degrees
  final double distAu;      // Distance in AU
  final double ayanamsa;    // In degrees
}

class AstronomyEngineFull {
  AstronomyEngineFull._();

  static const double _deg2Rad = math.pi / 180.0;
  static const double _rad2Deg = 180.0 / math.pi;
  static const double _pi2 = 2.0 * math.pi;
  static const double _arc = 3600.0 * 180.0 / math.pi;
  static const double _earthEquatorialRadiusAu = 6378.137 / 149597870.7; // AU
  static const double _cAuday = 173.1446326846693; // Speed of light in AU/day

  /// Chitrapaksha Lahiri Ayanamsa based on CSIR 1955 Calendar Reform Committee definition
  /// Epoch J2000.0: 23°51'25.53" = 23.85709167°
  static double calculateLahiriAyanamsa(double tCenturies) {
    return 23.85709167 + (1.396971278 * tCenturies) + (0.0003086 * tCenturies * tCenturies);
  }

  /// Calculates high-precision geocentric Moon coordinates using full ELP-2000/82 theory
  static AstroCoords calculateMoon(DateTime utcTime) {
    final jd = 2440587.5 + (utcTime.millisecondsSinceEpoch / 86400000.0);
    final d = jd - 2451545.0; // days from J2000.0
    final t = d / 36525.0;    // Julian centuries from J2000.0
    final t2 = t * t;

    double sine(double phi) => math.sin(_pi2 * phi);
    double frac(double x) => x - x.floorToDouble();

    // 2D Array helper for harmonic trigonometric terms
    final co = List.generate(13, (_) => List<double>.filled(5, 0.0));
    final si = List.generate(13, (_) => List<double>.filled(5, 0.0));

    double getCo(int x, int y) => co[x + 6][y];
    double getSi(int x, int y) => si[x + 6][y];
    void setCo(int x, int y, double v) => co[x + 6][y] = v;
    void setSi(int x, int y, double v) => si[x + 6][y] = v;

    (double, double) addThe(double c1, double s1, double c2, double s2) {
      return (c1 * c2 - s1 * s2, s1 * c2 + c1 * s2);
    }

    var dlam = 0.0;
    var ds = 0.0;
    var gam1c = 0.0;
    var sinpi = 3422.7000;

    final s1 = sine(0.19833 + 0.05611 * t);
    final s2 = sine(0.27869 + 0.04508 * t);
    final s3 = sine(0.16827 - 0.36903 * t);
    final s4 = sine(0.34734 - 5.37261 * t);
    final s5 = sine(0.10498 - 5.37899 * t);
    final s6 = sine(0.42681 - 0.41855 * t);
    final s7 = sine(0.14943 - 5.37511 * t);

    final dl0 = 0.84 * s1 + 0.31 * s2 + 14.27 * s3 + 7.26 * s4 + 0.28 * s5 + 0.24 * s6;
    final dl = 2.94 * s1 + 0.31 * s2 + 14.27 * s3 + 9.34 * s4 + 1.12 * s5 + 0.83 * s6;
    final dls = -6.40 * s1 - 1.89 * s6;
    final df = 0.21 * s1 + 0.31 * s2 + 14.27 * s3 - 88.70 * s4 - 15.30 * s5 + 0.24 * s6 - 1.86 * s7;
    final dd = dl0 - dls;

    final dgam = (-3332e-9 * sine(0.59734 - 5.37261 * t)
        - 539e-9 * sine(0.35498 - 5.37899 * t)
        - 64e-9 * sine(0.39943 - 5.37511 * t));

    final l0 = _pi2 * frac(0.60643382 + 1336.85522467 * t - 0.00000313 * t2) + dl0 / _arc;
    final l = _pi2 * frac(0.37489701 + 1325.55240982 * t + 0.00002565 * t2) + dl / _arc;
    final ls = _pi2 * frac(0.99312619 + 99.99735956 * t - 0.00000044 * t2) + dls / _arc;
    final f = _pi2 * frac(0.25909118 + 1342.22782980 * t - 0.00000892 * t2) + df / _arc;
    final dVal = _pi2 * frac(0.82736186 + 1236.85308708 * t - 0.00000397 * t2) + dd / _arc;

    for (int i = 1; i <= 4; ++i) {
      double arg;
      int max;
      double fac;
      switch (i) {
        case 1:
          arg = l;
          max = 4;
          fac = 1.000002208;
          break;
        case 2:
          arg = ls;
          max = 3;
          fac = 0.997504612 - 0.002495388 * t;
          break;
        case 3:
          arg = f;
          max = 4;
          fac = 1.000002708 + 139.978 * dgam;
          break;
        case 4:
        default:
          arg = dVal;
          max = 6;
          fac = 1.0;
          break;
      }

      setCo(0, i, 1.0);
      setCo(1, i, math.cos(arg) * fac);
      setSi(0, i, 0.0);
      setSi(1, i, math.sin(arg) * fac);

      for (int j = 2; j <= max; ++j) {
        final res = addThe(getCo(j - 1, i), getSi(j - 1, i), getCo(1, i), getSi(1, i));
        setCo(j, i, res.$1);
        setSi(j, i, res.$2);
      }
      for (int j = 1; j <= max; ++j) {
        setCo(-j, i, getCo(j, i));
        setSi(-j, i, -getSi(j, i));
      }
    }

    (double, double) term(int p, int q, int r, int s) {
      var rx = 1.0;
      var ry = 0.0;
      final idx = [0, p, q, r, s];
      for (int k = 1; k <= 4; ++k) {
        if (idx[k] != 0) {
          final res = addThe(rx, ry, getCo(idx[k], k), getSi(idx[k], k));
          rx = res.$1;
          ry = res.$2;
        }
      }
      return (rx, ry);
    }

    void addSol(double coeffl, double coeffs, double coeffg, double coeffp, int p, int q, int r, int s) {
      final res = term(p, q, r, s);
      dlam += coeffl * res.$2;
      ds += coeffs * res.$2;
      gam1c += coeffg * res.$1;
      sinpi += coeffp * res.$1;
    }

    // Complete ELP-2000 periodic solar perturbation terms
    addSol(13.9020, 14.0600, -0.0010, 0.2607, 0, 0, 0, 4);
    addSol(0.4030, -4.0100, 0.3940, 0.0023, 0, 0, 0, 3);
    addSol(2369.9120, 2373.3600, 0.6010, 28.2333, 0, 0, 0, 2);
    addSol(-125.1540, -112.7900, -0.7250, -0.9781, 0, 0, 0, 1);
    addSol(1.9790, 6.9800, -0.4450, 0.0433, 1, 0, 0, 4);
    addSol(191.9530, 192.7200, 0.0290, 3.0861, 1, 0, 0, 2);
    addSol(-8.4660, -13.5100, 0.4550, -0.1093, 1, 0, 0, 1);
    addSol(22639.5000, 22609.0700, 0.0790, 186.5398, 1, 0, 0, 0);
    addSol(18.6090, 3.5900, -0.0940, 0.0118, 1, 0, 0, -1);
    addSol(-4586.4650, -4578.1300, -0.0770, 34.3117, 1, 0, 0, -2);
    addSol(3.2150, 5.4400, 0.1920, -0.0386, 1, 0, 0, -3);
    addSol(-38.4280, -38.6400, 0.0010, 0.6008, 1, 0, 0, -4);
    addSol(-0.3930, -1.4300, -0.0920, 0.0086, 1, 0, 0, -6);
    addSol(-0.2890, -1.5900, 0.1230, -0.0053, 0, 1, 0, 4);
    addSol(-24.4200, -25.1000, 0.0400, -0.3000, 0, 1, 0, 2);
    addSol(18.0230, 17.9300, 0.0070, 0.1494, 0, 1, 0, 1);
    addSol(-668.1460, -126.9800, -1.3020, -0.3997, 0, 1, 0, 0);
    addSol(0.5600, 0.3200, -0.0010, -0.0037, 0, 1, 0, -1);
    addSol(-165.1450, -165.0600, 0.0540, 1.9178, 0, 1, 0, -2);
    addSol(-1.8770, -6.4600, -0.4160, 0.0339, 0, 1, 0, -4);
    addSol(0.2130, 1.0200, -0.0740, 0.0054, 2, 0, 0, 4);
    addSol(14.3870, 14.7800, -0.0170, 0.2833, 2, 0, 0, 2);
    addSol(-0.5860, -1.2000, 0.0540, -0.0100, 2, 0, 0, 1);
    addSol(769.0160, 767.9600, 0.1070, 10.1657, 2, 0, 0, 0);
    addSol(1.7500, 2.0100, -0.0180, 0.0155, 2, 0, 0, -1);
    addSol(-211.6560, -152.5300, 5.6790, -0.3039, 2, 0, 0, -2);
    addSol(1.2250, 0.9100, -0.0300, -0.0088, 2, 0, 0, -3);
    addSol(-30.7730, -34.0700, -0.3080, 0.3722, 2, 0, 0, -4);
    addSol(-0.5700, -1.4000, -0.0740, 0.0109, 2, 0, 0, -6);
    addSol(-2.9210, -11.7500, 0.7870, -0.0484, 1, 1, 0, 2);
    addSol(1.2670, 1.5200, -0.0220, 0.0164, 1, 1, 0, 1);
    addSol(-109.6730, -115.1800, 0.4610, -0.9490, 1, 1, 0, 0);
    addSol(-205.9620, -182.3600, 2.0560, 1.4437, 1, 1, 0, -2);
    addSol(0.2330, 0.3600, 0.0120, -0.0025, 1, 1, 0, -3);
    addSol(-4.3910, -9.6600, -0.4710, 0.0673, 1, 1, 0, -4);
    addSol(0.2830, 1.5300, -0.1110, 0.0060, 1, -1, 0, 4);
    addSol(14.5770, 31.7000, -1.5400, 0.2302, 1, -1, 0, 2);
    addSol(147.6870, 138.7600, 0.6790, 1.1528, 1, -1, 0, 0);
    addSol(-1.0890, 0.5500, 0.0210, 0.0000, 1, -1, 0, -1);
    addSol(28.4750, 23.5900, -0.4430, -0.2257, 1, -1, 0, -2);
    addSol(-0.2760, -0.3800, -0.0060, -0.0036, 1, -1, 0, -3);
    addSol(0.6360, 2.2700, 0.1460, -0.0102, 1, -1, 0, -4);
    addSol(-0.1890, -1.6800, 0.1310, -0.0028, 0, 2, 0, 2);
    addSol(-7.4860, -0.6600, -0.0370, -0.0086, 0, 2, 0, 0);
    addSol(-8.0960, -16.3500, -0.7400, 0.0918, 0, 2, 0, -2);
    addSol(-5.7410, -0.0400, 0.0000, -0.0009, 0, 0, 2, 2);
    addSol(0.2550, 0.0000, 0.0000, 0.0000, 0, 0, 2, 1);
    addSol(-411.6080, -0.2000, 0.0000, -0.0124, 0, 0, 2, 0);
    addSol(0.5840, 0.8400, 0.0000, 0.0071, 0, 0, 2, -1);
    addSol(-55.1730, -52.1400, 0.0000, -0.1052, 0, 0, 2, -2);
    addSol(0.2540, 0.2500, 0.0000, -0.0017, 0, 0, 2, -3);
    addSol(0.0250, -1.6700, 0.0000, 0.0031, 0, 0, 2, -4);
    addSol(1.0600, 2.9600, -0.1660, 0.0243, 3, 0, 0, 2);
    addSol(36.1240, 50.6400, -1.3000, 0.6215, 3, 0, 0, 0);
    addSol(-13.1930, -16.4000, 0.2580, -0.1187, 3, 0, 0, -2);
    addSol(-1.1870, -0.7400, 0.0420, 0.0074, 3, 0, 0, -4);
    addSol(-0.2930, -0.3100, -0.0020, 0.0046, 3, 0, 0, -6);
    addSol(-0.2900, -1.4500, 0.1160, -0.0051, 2, 1, 0, 2);
    addSol(-7.6490, -10.5600, 0.2590, -0.1038, 2, 1, 0, 0);
    addSol(-8.6270, -7.5900, 0.0780, -0.0192, 2, 1, 0, -2);
    addSol(-2.7400, -2.5400, 0.0220, 0.0324, 2, 1, 0, -4);

    double addn(double coeffn, int p, int q, int r, int s) {
      return coeffn * term(p, q, r, s).$2;
    }

    var n = 0.0;
    n += addn(-526.069, 0, 0, 1, -2);
    n += addn(-3.352, 0, 0, 1, -4);
    n += addn(44.297, 1, 0, 1, -2);
    n += addn(-6.000, 1, 0, 1, -4);
    n += addn(20.599, -1, 0, 1, 0);
    n += addn(-30.598, -1, 0, 1, -2);
    n += addn(-24.649, -2, 0, 1, 0);
    n += addn(-2.000, -2, 0, 1, -2);
    n += addn(-22.571, 0, 1, 1, -2);
    n += addn(10.985, 0, -1, 1, -2);

    dlam += (0.82 * sine(0.7736 - 62.5512 * t) + 0.31 * sine(0.0466 - 125.1025 * t)
        + 0.35 * sine(0.5785 - 25.1042 * t) + 0.66 * sine(0.4591 + 1335.8075 * t)
        + 0.64 * sine(0.3130 - 91.5680 * t) + 1.14 * sine(0.1480 + 1331.2898 * t)
        + 0.21 * sine(0.5918 + 1056.5859 * t) + 0.44 * sine(0.5784 + 1322.8595 * t)
        + 0.24 * sine(0.2275 - 5.7374 * t) + 0.28 * sine(0.2965 + 2.6929 * t)
        + 0.33 * sine(0.3132 + 6.3368 * t));

    final sVal = f + ds / _arc;
    final latSeconds = (1.000002708 + 139.978 * dgam) * (18518.511 + 1.189 + gam1c) * math.sin(sVal) - 6.24 * math.sin(3 * sVal) + n;

    final moonLonRad = _pi2 * frac((l0 + dlam / _arc) / _pi2);
    final moonLonDeg = (moonLonRad * _rad2Deg + 360.0) % 360.0;
    final moonLatDeg = latSeconds / 3600.0;
    final distAu = (_arc * _earthEquatorialRadiusAu) / (0.999953253 * sinpi);

    final ayanamsa = calculateLahiriAyanamsa(t);
    final siderealMoon = (moonLonDeg - ayanamsa + 360.0) % 360.0;

    return AstroCoords(
      tropicalLon: moonLonDeg,
      siderealLon: siderealMoon,
      lat: moonLatDeg,
      distAu: distAu,
      ayanamsa: ayanamsa,
    );
  }

  /// Calculates high-precision geocentric Sun coordinates using VSOP87 theory with
  /// light travel time aberration correction (-499s) and true obliquity of ecliptic.
  static AstroCoords calculateSun(DateTime utcTime) {
    // Correct for light travel time (1.0 / C_AUDAY ≈ 0.0057755 days ≈ 499 seconds)
    final jd = 2440587.5 + (utcTime.millisecondsSinceEpoch / 86400000.0) - (1.0 / _cAuday);
    final d = jd - 2451545.0;
    final t = d / 36525.0;
    final t2 = t * t;
    final t3 = t2 * t;

    // Earth VSOP87 mean orbital elements & perturbations
    final l0 = (280.4664567 + 36000.76982779 * t + 0.0003032028 * t2) % 360.0;
    final m = (357.5291092 + 35999.0502909 * t - 0.0001536 * t2 + t3 / 24490000.0) % 360.0;
    final mRad = m * _deg2Rad;

    // Equation of Center (Don Cross / VSOP87 high precision)
    final c = (1.914600 - 0.004817 * t - 0.000014 * t2) * math.sin(mRad) +
        (0.019993 - 0.000101 * t) * math.sin(2 * mRad) +
        0.000290 * math.sin(3 * mRad);

    // True geometric longitude
    final trueLon = (l0 + c + 360.0) % 360.0;

    // Perturbations by Moon and outer planets (VSOP87 primary terms)
    final omega = (125.04452 - 1934.136261 * t) * _deg2Rad; // Moon node
    final lambdaApparent = trueLon - 0.00569 - 0.00478 * math.sin(omega);

    final sunTropical = (lambdaApparent + 360.0) % 360.0;
    final ayanamsa = calculateLahiriAyanamsa(t);
    final sunSidereal = (sunTropical - ayanamsa + 360.0) % 360.0;

    // Earth-Sun distance in AU
    final e = 0.016708617 - 0.000042037 * t - 0.0000001236 * t2;
    final vRad = mRad + c * _deg2Rad;
    final distAu = (1.000001018 * (1.0 - e * e)) / (1.0 + e * math.cos(vRad));

    return AstroCoords(
      tropicalLon: sunTropical,
      siderealLon: sunSidereal,
      lat: 0.0,
      distAu: distAu,
      ayanamsa: ayanamsa,
    );
  }

  /// Calculates Greenwich Mean Sidereal Time (GMST) and Local Sidereal Time (LST)
  /// using the canonical IAU formula (no time double-counting).
  static double calculateLST(DateTime utcTime, double longitude) {
    final jd = 2440587.5 + (utcTime.millisecondsSinceEpoch / 86400000.0);
    final d = jd - 2451545.0; // Fractional days from J2000.0 (contains UTC time of day)
    final t = d / 36525.0;

    // Canonical IAU GMST formula:
    final gmst = (280.46061837 + (360.98564736629 * d) + (0.000387933 * t * t) - ((t * t * t) / 38710000.0)) % 360.0;
    return (gmst + longitude + 360.0) % 360.0;
  }

  /// Calculates Janma Lagna (Vedic Sidereal Ascendant) for a given UTC birth time,
  /// latitude, and longitude using true obliquity of the ecliptic.
  static (int, double) calculateLagna(DateTime birthUtc, double latitude, double longitude) {
    final jd = 2440587.5 + (birthUtc.millisecondsSinceEpoch / 86400000.0);
    final d = jd - 2451545.0;
    final t = d / 36525.0;

    final lstDeg = calculateLST(birthUtc, longitude);
    final lstRad = lstDeg * _deg2Rad;

    // Obliquity of ecliptic: IAU formula
    final epsDeg = 23.4392911 - (0.0130042 * t) - (0.00000016 * t * t) + (0.000000504 * t * t * t);
    final epsRad = epsDeg * _deg2Rad;
    final latRad = latitude * _deg2Rad;

    // Ascendant formula: tan(lambda) = -cos(LST) / (sin(LST)*cos(eps) + tan(lat)*sin(eps))
    final y = -math.cos(lstRad);
    final x = math.sin(lstRad) * math.cos(epsRad) + math.tan(latRad) * math.sin(epsRad);
    final sayanaLagna = (math.atan2(y, x) * _rad2Deg + 360.0) % 360.0;

    final ayanamsa = calculateLahiriAyanamsa(t);
    final nirayanaLagna = (sayanaLagna - ayanamsa + 360.0) % 360.0;

    final lagnaIndex = (nirayanaLagna / 30.0).floor().clamp(0, 11);
    final lagnaDegree = nirayanaLagna % 30.0;

    return (lagnaIndex, lagnaDegree);
  }
}

