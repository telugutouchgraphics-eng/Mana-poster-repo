# Mana Poster Web CMS Publishing Guide for Legal Pages

This guide outlines the exact updates to be deployed to the **`https://manaposter.in`** website to establish complete legal, regulatory, and intellectual property protection for the Vedic Panchangam and Kundali features.

---

## 1. Terms & Conditions
- **Target URL**: `https://manaposter.in/terms-and-conditions`
- **Source File**: `docs/legal_cms/terms_and_conditions_panchangam_section.html`
- **Key Legal Shield**: Explicit Non-Reliance clause protecting Mana Poster against any claims regarding financial, medical, or life decisions based on astrological data.

---

## 2. Privacy Policy
- **Target URL**: `https://manaposter.in/privacy-policy`
- **Source File**: `docs/legal_cms/privacy_policy_panchangam_section.html`
- **Key Legal Shield**: Compliance with DPDP Act 2023, GDPR, and CCPA by explicitly declaring on-device local processing of birth date/time/place, zero remote harvesting, and one-click deletion.

---

## 3. Legal Notices & IP Provenance
- **Target URL**: `https://manaposter.in/legal-notices`
- **Source File**: `docs/legal_cms/legal_notices_provenance_section.html`
- **Key Legal Shield**: Independent mathematical derivation declaration (CSIR/NCAC 1955 standard Lahiri Ayanamsa) affirming zero copyright infringement of third-party printed calendars or proprietary software.

---

## 4. Mobile In-App Synchronization
The mobile Flutter app has already been updated with identical legal sections in:
- `LegalDocumentScreen` (`lib/features/prehome/screens/legal_document_screen.dart`) across **all 18 Indian languages**.
- Contextual legal safety disclaimer on `DailyPanchangamScreen` (`lib/features/prehome/screens/daily_panchangam_screen.dart`).
- Data wipe / control action buttons on `PersonalHoroscopeViewWidget` (`lib/features/prehome/widgets/personal_horoscope_view_widget.dart`).

