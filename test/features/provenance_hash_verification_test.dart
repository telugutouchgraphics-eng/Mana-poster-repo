import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Cryptographic Provenance & Third-Party Integrity Tests', () {
    test('Evidence json file contains verified cryptographic hashes', () async {
      final evidenceFile = File('evidence/provenance_evidence.json');
      expect(evidenceFile.existsSync(), true, reason: 'Evidence json file must exist');

      final content = await evidenceFile.readAsString(encoding: utf8);
      final data = jsonDecode(content) as Map<String, dynamic>;

      // Check Astronomy Engine v2.1.8 pinned hashes
      final astronomy = data['astronomy_engine_v2_1_8'] as Map<String, dynamic>;
      expect(astronomy['astronomy_license']['verified'], true);
      expect(astronomy['astronomy_h']['verified'], true);
      expect(astronomy['astronomy_c']['verified'], true);

      // Check 1955 Calendar Reform Committee report evidence
      final calReform = data['calendar_reform_committee_1955'] as Map<String, dynamic>;
      expect(calReform['identifier'], 'dli.csl.963');
      expect(calReform['verified'], true);
    });

    test('THIRD_PARTY_LICENSES.md contains MIT & BSD notices and statutory disclaimer', () {
      final licenseDoc = File('THIRD_PARTY_LICENSES.md');
      expect(licenseDoc.existsSync(), true);

      final text = licenseDoc.readAsStringSync(encoding: utf8);
      expect(text.contains('MIT License'), true);
      expect(text.contains('Don Cross'), true);
      expect(text.contains('7e9e51c8e1e793910cbeec737aa43171f11e975a'), true);
      expect(text.contains('flutter_secure_storage'), true);
      expect(text.contains('BSD-3-Clause'), true);
      expect(text.contains('జ్యోతిష్య ఫలితాలు సంప్రదాయ వైదిక జ్యోతిష్య విశ్వాసాల ఆధారంగా'), true);
    });
  });
}

