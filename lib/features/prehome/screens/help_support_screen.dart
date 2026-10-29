import 'package:flutter/material.dart';
import 'package:mana_poster/app/widgets/app_snack_bar.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/services.dart';

import 'package:mana_poster/app/config/app_public_info.dart';
import 'package:mana_poster/app/config/subscription_plan_config.dart';
import 'package:mana_poster/app/localization/app_language.dart';
import 'package:mana_poster/features/prehome/screens/legal_document_screen.dart';

class HelpSupportScreen extends StatefulWidget {
  const HelpSupportScreen({super.key, this.initialSubject, this.initialBody});

  final String? initialSubject;
  final String? initialBody;

  @override
  State<HelpSupportScreen> createState() => _HelpSupportScreenState();
}

class _HelpSupportScreenState extends State<HelpSupportScreen>
    with AppLanguageStateMixin {
  static const String _supportEmail = AppPublicInfo.supportEmail;
  int? _expandedIndex;

  Future<void> _contactSupport(_HelpSupportCopy copy) async {
    final selected = _expandedIndex != null ? copy.faqs[_expandedIndex!] : null;
    final defaultSubject = selected == null
        ? copy.defaultSubject
        : '${copy.defaultSubject} - ${selected.question}';
    final defaultBody = selected == null
        ? copy.defaultBody
        : '${copy.defaultBody}\n\n${copy.contextLabel}: ${selected.question}\n';
    final subject = widget.initialSubject?.trim().isNotEmpty == true
        ? widget.initialSubject!.trim()
        : defaultSubject;
    final body = widget.initialBody?.trim().isNotEmpty == true
        ? widget.initialBody!.trim()
        : defaultBody;

    final uri = Uri(
      scheme: 'mailto',
      path: _supportEmail,
      queryParameters: <String, String>{'subject': subject, 'body': body},
    );

    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!mounted) {
      return;
    }
    if (!launched) {
      ScaffoldMessenger.of(
        context,
      ).showTopSnackBar(AppSnackBar.build(content: Text(copy.emailOpenFailed)));
    }
  }

  Future<void> _openLegalDocument(LegalDocumentType type) async {
    final url = type == LegalDocumentType.privacyPolicy
        ? AppPublicInfo.privacyPolicyUrl
        : AppPublicInfo.termsUrl;
    final uri = Uri.tryParse(url);
    if (uri != null) {
      final opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (opened) {
        return;
      }
    }
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showTopSnackBar(
      AppSnackBar.build(
        content: Text(
          context.strings.localized(
            telugu: 'లింక్ తెరవలేకపోయాం. మళ్లీ ప్రయత్నించండి.',
            english: 'Could not open the link. Please try again.',
            hindi: 'लिंक नहीं खुल सका। कृपया पुनः प्रयास करें।',
            tamil: 'இணைப்பைத் திறக்க முடியவில்லை. மீண்டும் முயல்க.',
            kannada: 'ಲಿಂಕ್ ತೆರೆಯಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. ದಯವಿಟ್ಟು ಮತ್ತೆ ಪ್ರಯತ್ನಿಸಿ.',
            malayalam: 'ലിങ്ക് തുറക്കാൻ കഴിഞ്ഞില്ല. വീണ്ടും ശ്രമിക്കുക.',
            marathi: 'लिंक उघडता आली नाही. कृपया पुन्हा प्रयत्न करा.',
            gujarati: 'લિંક ખોલી શકાઈ નથી. ફરી પ્રયાસ કરો.',
            bengali: 'লিঙ্ক খোলা যায়নি। অনুগ্রহ করে আবার চেষ্টা করুন।',
            punjabi: 'ਲਿੰਕ ਨਹੀਂ ਖੁੱਲ੍ਹ ਸਕਿਆ। ਕਿਰਪਾ ਕਰਕੇ ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।',
            odia: 'ଲିଙ୍କ୍ ଖୋଲିପାରିଲା ନାହିଁ। ଦୟାକରି ପୁଣି ଚେଷ୍ଟା କରନ୍ତୁ।',
            assamese: 'লিংক খোল খাব নোৱাৰিলে। অনুগ্ৰহ কৰি পুনৰ চেষ্টা কৰক।',
            konkani: 'लिंक उकती जाली ना. उपकार करून परत प्रयत्न करात.',
            nepali: 'लिङ्क खोल्न सकिएन। कृपया पुन: प्रयास गर्नुहोस्।',
            meitei: 'Link hangdokpa ngamde. Amuk hanna hotnabiyu.',
            mizo: 'Link hawng thei lo. Khawngaihin ti nawn leh rawh.',
            kashmiri: 'لِنک نہ کھٔلِتھ۔ مہربٲنی کٔرتھ دۆبارٕ کٔریو کوشِش۔',
            ladakhi: 'Link ཁ་འབྱེད་མ་ཐུབ། ཡང་བསྐྱར་འབད་བརྩོན་གནང།',
          ),
        ),
      ),
    );
  }

  Future<void> _copySupportEmail(_HelpSupportCopy copy) async {
    await Clipboard.setData(const ClipboardData(text: _supportEmail));
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showTopSnackBar(AppSnackBar.build(content: Text(copy.emailCopied)));
  }

  @override
  Widget build(BuildContext context) {
    final copy = _HelpSupportCopy(context.currentLanguage);
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FC),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF3F6FB),
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        iconTheme: const IconThemeData(color: Color(0xFF0F172A)),
        title: Text(
          copy.title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            color: Color(0xFF0F172A),
          ),
        ),
      ),
      body: Stack(
        children: <Widget>[
          const Positioned(
            top: -72,
            right: -28,
            child: _SupportOrb(size: 160, color: Color(0x1822C55E)),
          ),
          const Positioned(
            top: 140,
            left: -52,
            child: _SupportOrb(size: 130, color: Color(0x182563EB)),
          ),
          SafeArea(
            top: false,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
              children: <Widget>[
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(28),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: <Color>[Color(0xFFEAF2FF), Color(0xFFFFFFFF)],
                    ),
                    border: Border.all(color: const Color(0xD9E3EDF6)),
                    boxShadow: const <BoxShadow>[
                      BoxShadow(
                        color: Color(0x100F172A),
                        blurRadius: 12,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Container(
                        width: 48,
                        height: 48,
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.88),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Icon(
                          Icons.support_agent_rounded,
                          color: Color(0xFF2563EB),
                          size: 24,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        copy.headerTitle,
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: const Color(0xFF0F172A),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        copy.headerSubtitle,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: const Color(0xFF475569),
                          height: 1.6,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _SupportSectionLabel(title: copy.faqLabel),
                const SizedBox(height: 8),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.96),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFFE3EAF3)),
                    boxShadow: const <BoxShadow>[
                      BoxShadow(
                        color: Color(0x0C0F172A),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Theme(
                      data: theme.copyWith(dividerColor: Colors.transparent),
                      child: ExpansionPanelList.radio(
                        elevation: 0,
                        expandedHeaderPadding: EdgeInsets.zero,
                        initialOpenPanelValue: _expandedIndex == null
                            ? null
                            : 'faq_${_expandedIndex!}',
                        expansionCallback: (panelIndex, isExpanded) {
                          setState(
                            () =>
                                _expandedIndex = isExpanded ? null : panelIndex,
                          );
                        },
                        children: <ExpansionPanelRadio>[
                          for (int i = 0; i < copy.faqs.length; i++)
                            ExpansionPanelRadio(
                              value: 'faq_$i',
                              canTapOnHeader: true,
                              backgroundColor: Colors.transparent,
                              headerBuilder: (context, isExpanded) {
                                return ListTile(
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                  title: Text(
                                    copy.faqs[i].question,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w500,
                                      color: Color(0xFF0F172A),
                                      fontSize: 14,
                                      height: 1.45,
                                    ),
                                  ),
                                );
                              },
                              body: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  0,
                                  16,
                                  16,
                                ),
                                child: Text(
                                  copy.faqs[i].answer,
                                  style: const TextStyle(
                                    color: Color(0xFF334155),
                                    fontSize: 13.5,
                                    fontWeight: FontWeight.w500,
                                    height: 1.55,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _SupportSectionLabel(title: copy.legalTitle),
                const SizedBox(height: 8),
                _InfoCard(
                  title: copy.legalTitle,
                  subtitle: copy.legalSubtitle,
                  child: LayoutBuilder(
                    builder: (context, constraints) {
                      final stacked = constraints.maxWidth < 360;
                      final buttonWidth = stacked
                          ? constraints.maxWidth
                          : (constraints.maxWidth - 10) / 2;
                      return Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: <Widget>[
                          SizedBox(
                            width: buttonWidth,
                            child: _ActionTileButton(
                              icon: Icons.privacy_tip_outlined,
                              label: copy.privacyLabel,
                              onTap: () => _openLegalDocument(
                                LegalDocumentType.privacyPolicy,
                              ),
                            ),
                          ),
                          SizedBox(
                            width: buttonWidth,
                            child: _ActionTileButton(
                              icon: Icons.gavel_rounded,
                              label: copy.termsLabel,
                              onTap: () => _openLegalDocument(
                                LegalDocumentType.termsAndConditions,
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
                const SizedBox(height: 16),
                _SupportSectionLabel(title: copy.stillNeedHelpTitle),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: <Color>[Color(0xFFEEF4FB), Color(0xFFFFFFFF)],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: const Color(0xFFDDE6F2)),
                    boxShadow: const <BoxShadow>[
                      BoxShadow(
                        color: Color(0x0C0F172A),
                        blurRadius: 10,
                        offset: Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        copy.stillNeedHelpTitle,
                        style: const TextStyle(
                          color: Color(0xFF0F172A),
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        copy.stillNeedHelpSubtitle,
                        style: const TextStyle(
                          color: Color(0xFF334155),
                          fontSize: 13,
                          fontWeight: FontWeight.w500,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.9),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const SelectableText(
                          _supportEmail,
                          style: TextStyle(
                            color: Color(0xFF1E3A8A),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                          onPressed: () => _contactSupport(copy),
                          icon: const Icon(Icons.email_outlined),
                          label: Text(copy.contactButton),
                        ),
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: () => _copySupportEmail(copy),
                          icon: const Icon(Icons.copy_rounded),
                          label: Text(copy.copyEmailButton),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SupportOrb extends StatelessWidget {
  const _SupportOrb({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: <Color>[color, color.withValues(alpha: 0)],
          ),
        ),
      ),
    );
  }
}

class _SupportSectionLabel extends StatelessWidget {
  const _SupportSectionLabel({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleMedium?.copyWith(
          color: const Color(0xFF0F172A),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  const _InfoCard({required this.title, required this.subtitle, this.child});

  final String title;
  final String subtitle;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE3EAF3)),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x0C0F172A),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF0F172A),
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            subtitle,
            style: const TextStyle(
              color: Color(0xFF64748B),
              fontSize: 12.8,
              fontWeight: FontWeight.w500,
              height: 1.45,
            ),
          ),
          if (child != null) ...<Widget>[const SizedBox(height: 14), child!],
        ],
      ),
    );
  }
}

class _ActionTileButton extends StatelessWidget {
  const _ActionTileButton({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,
      child: Ink(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: const Color(0xFFEFF6FF),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: const Color(0xFF2563EB), size: 18),
            ),
            const SizedBox(height: 10),
            Text(
              label,
              style: const TextStyle(
                color: Color(0xFF0F172A),
                fontWeight: FontWeight.w500,
                height: 1.35,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HelpFaqItem {
  const _HelpFaqItem({required this.question, required this.answer});

  final String question;
  final String answer;
}

class _HelpSupportCopy {
  const _HelpSupportCopy(this.language);

  final AppLanguage language;

  static const Map<String, Map<AppLanguage, String>> _helpDictionary = {
    'Help & Support': {
      AppLanguage.hindi: 'सहायता और समर्थन',
      AppLanguage.tamil: 'உதவி & ஆதரவு',
      AppLanguage.kannada: 'ಸಹಾಯ & ಬೆಂಬಲ',
      AppLanguage.malayalam: 'സഹായവും പിന്തുണയും',
      AppLanguage.marathi: 'मदत आणि समर्थन',
      AppLanguage.gujarati: 'મદદ અને સપોર્ટ',
      AppLanguage.bengali: 'সাহায্য ও সমর্থন',
      AppLanguage.punjabi: 'ਮਦਦ ਅਤੇ ਸਹਾਇਤਾ',
      AppLanguage.odia: 'ସହାୟତା ଏବଂ ସମର୍ଥନ',
      AppLanguage.assamese: 'সহায় আৰু সমৰ্থন',
      AppLanguage.konkani: 'मदत आनी तेंको',
      AppLanguage.nepali: 'मद्दत र समर्थन',
      AppLanguage.meitei: 'Help & Support',
      AppLanguage.mizo: 'Taimakna leh ṭanpuina',
      AppLanguage.kashmiri: 'مدد تہٕ حِمایت',
      AppLanguage.ladakhi: 'རོགས་རམ་དང་རྒྱབ་སྐྱོར།',
    },
    'Frequently asked questions': {
      AppLanguage.hindi: 'अक्सर पूछे जाने वाले प्रश्न',
      AppLanguage.tamil: 'அடிக்கடி கேட்கப்படும் கேள்விகள்',
      AppLanguage.kannada: 'ಪದೇ ಪದೇ ಕೇಳಲಾಗುವ ಪ್ರಶ್ನೆಗಳು',
      AppLanguage.malayalam: 'പതിവായി ചോദിക്കുന്ന ചോദ്യങ്ങൾ',
      AppLanguage.marathi: 'सतत विचारले जाणारे प्रश्न',
      AppLanguage.gujarati: 'વારંવાર પૂછાતા પ્રશ્નો',
      AppLanguage.bengali: 'প্রায়শই জিজ্ঞাসিত প্রশ্নাবলী',
      AppLanguage.punjabi: 'ਅਕਸਰ ਪੁੱਛੇ ਜਾਂਦੇ ਸਵਾਲ',
      AppLanguage.odia: 'ବାରମ୍ବାର ପଚରାଯାଉଥିବା ପ୍ରଶ୍ନ',
      AppLanguage.assamese: 'সঘনাই সোধা প্ৰশ্নসমূহ',
      AppLanguage.konkani: 'परत परत विचारिल्ले प्रस्न',
      AppLanguage.nepali: 'प्रायः सोधिने प्रश्नहरू',
      AppLanguage.meitei: 'Frequently asked questions',
      AppLanguage.mizo: 'Zawhna zawh fo thinte',
      AppLanguage.kashmiri: 'اکثر پرژھنہٕ ینہٕ والیٚن سوالن',
      AppLanguage.ladakhi: 'རྒྱུན་དྲིས་དྲི་བ།',
    },
    'Quick guidance for common issues': {
      AppLanguage.hindi: 'सामान्य समस्याओं के लिए त्वरित मार्गदर्शन',
      AppLanguage.tamil: 'பொதுவான சிக்கல்களுக்கான விரைவான வழிகாட்டுதல்',
      AppLanguage.kannada: 'ಸಾಮಾನ್ಯ ಸಮಸ್ಯೆಗಳಿಗೆ ತ್ವರಿತ ಮಾರ್ಗದರ್ಶನ',
      AppLanguage.malayalam: 'സാധാരണ പ്രശ്നങ്ങൾക്കുള്ള ദ്രുത മാർഗ്ഗനിർദ്ദേശം',
      AppLanguage.marathi: 'सामान्य समस्यांसाठी जलद मार्गदर्शन',
      AppLanguage.gujarati: 'સામાન્ય સમસ્યાઓ માટે ઝડપી માર્ગદર્શન',
      AppLanguage.bengali: 'সাধারণ সমস্যার দ্রুত সমাধান নির্দেশিকা',
      AppLanguage.punjabi: 'ਆਮ ਸਮੱਸਿਆਵਾਂ ਲਈ ਤੁਰੰਤ ਮਾਰਗਦਰਸ਼ਨ',
      AppLanguage.odia: 'ସାଧାରଣ ସମସ୍ୟା ପାଇଁ ଶୀଘ୍ର ମାର୍ଗଦର୍ଶନ',
      AppLanguage.assamese: 'সাধাৰণ সমস্যাৰ তাৎক্ষণিক নিৰ্দেশনা',
      AppLanguage.konkani: 'ಸಾಮಾನ್ ಪ್ರೊಬ್ಲೆಮಾಂಕ್ ಬೇಗ್ ಮಾರ್ಗದರ್ಶನ್',
      AppLanguage.nepali: 'सामान्य समस्याहरूको द्रुत मार्गदर्शन',
      AppLanguage.meitei: 'Chongkhatlakpa awabasinggi thuna upai',
      AppLanguage.mizo: 'Harsatna tlangpui chinfel dan awlsam',
      AppLanguage.kashmiri: 'عام مسلن خٲطرٕ فوری رَہنمٲیی',
      AppLanguage.ladakhi: 'དཀའ་ངལ་རྣམས་ཀྱི་མྱུར་ལམ།',
    },
    'Find quick answers for login, photo import, save/export, subscription, and other common app issues. Posters shown in the app are reviewed before publishing.': {
      AppLanguage.hindi:
          'लॉगिन, फ़ोटो चयन, सहेजें/निर्यात, सदस्यता और अन्य ऐप समस्याओं के त्वरित उत्तर यहाँ पाएँ। ऐप में दिखाए गए पोस्टर प्रकाशन से पहले समीक्षित होते हैं।',
      AppLanguage.tamil:
          'உள்நுழைவு, புகைப்படத் தேர்வு, சேமி/ஏற்றுமதி, சந்தா மற்றும் பிற சிக்கல்களுக்கு விரைவான பதில்கள். பயன்பாட்டில் காட்டப்படும் போஸ்டர்கள் வெளியீட்டிற்கு முன் மதிப்பாய்வு செய்யப்படுகின்றன.',
      AppLanguage.kannada:
          'ಲಾಗಿನ್, ಫೋಟೋ ಆಯ್ಕೆ, ಸೇವ್/ರಫ್ತು, ಚಂದಾದಾರಿಕೆ ಮತ್ತು ಇತರ ಸಾಮಾನ್ಯ ಸಮಸ್ಯೆಗಳಿಗೆ ತ್ವರಿತ ಉತ್ತರಗಳನ್ನು ಇಲ್ಲಿ ಹುಡುಕಿ. ಆಪ್‌ನಲ್ಲಿ ತೋರಿಸುವ ಪೋಸ್ಟರ್‌ಗಳನ್ನು ಪ್ರಕಟಣೆಗೆ ಮೊದಲು ಪರಿಶೀಲಿಸಲಾಗುತ್ತದೆ.',
      AppLanguage.malayalam:
          'ലോഗിൻ, ഫോട്ടോ ഇറക്കുമതി, സേവ്/എക്‌സ്‌പോർട്ട്, സബ്‌സ്‌ക്രിപ്ഷൻ, മറ്റ് ആപ്പ് പ്രശ്നങ്ങൾ എന്നിവയ്ക്കുള്ള ദ്രുത ഉത്തരങ്ങൾ കണ്ടെത്തുക. ആപ്പിലെ പോസ്റ്ററുകൾ പ്രസിദ്ധീകരിക്കുന്നതിന് മുമ്പ് അവലോകനം ചെയ്യപ്പെടുന്നു.',
      AppLanguage.marathi:
          'लॉगिन, फोटो आयात, जतन/निर्यात, सदस्यता आणि इतर अ‍ॅप समस्यांसाठी जलद उत्तरे मिळवा. अ‍ॅपमधील पोस्टर्स प्रकाशनापूर्वी तपासले जातात.',
      AppLanguage.gujarati:
          'લૉગિન, ફોટો આયાત, સાચવો/નિકાસ, સબ્સ્ક્રિપ્શન અને અન્ય એપ્લિકેશન સમસ્યાઓ માટે ઝડપી જવાબો શોધો. એપ્લિકેશનમાં દર્શાવેલ પોસ્ટર્સ પ્રકાશન પહેલાં સમીક્ષા કરવામાં આવે છે.',
      AppLanguage.bengali:
          'লগইন, ফটো আমদানি, সেভ/এক্সপোর্ট, সাবস্ক্রিপশন এবং অন্যান্য সাধারণ সমস্যার দ্রুত উত্তর খুঁজুন। অ্যাপে প্রদর্শিত পোস্টার প্রকাশের আগে পর্যালোচনা করা হয়।',
      AppLanguage.punjabi:
          'ਲੌਗਇਨ, ਫੋਟੋ ਆਯਾਤ, ਸੇਵ/ਨਿਰਯਾਤ, ਸਬਸਕ੍ਰਿਪਸ਼ਨ ਅਤੇ ਹੋਰ ਐਪ ਮੁੱਦਿਆਂ ਲਈ ਤੁਰੰਤ ਜਵਾਬ ਲੱਭੋ। ਐਪ ਵਿੱਚ ਦਿਖਾਏ ਗਏ ਪੋਸਟਰ ਪ੍ਰਕਾਸ਼ਨ ਤੋਂ ਪਹਿਲਾਂ ਸਮੀਖਿਆ ਕੀਤੇ ਜਾਂਦੇ ਹਨ।',
      AppLanguage.odia:
          'ଲଗଇନ୍, ଫଟୋ ଚୟନ, ସେଭ୍/ରପ୍ତାନି, ସବସ୍କ୍ରିପସନ୍ ଏବଂ ଅନ୍ୟାନ୍ୟ ସମସ୍ୟା ପାଇଁ ଶୀଘ୍ର ଉତ୍ତର ଖୋଜନ୍ତୁ। ପ୍ରକାଶନ ପୂର୍ବରୁ ପୋଷ୍ଟରଗୁଡ଼ିକ ସମୀକ୍ଷା କରାଯାଏ।',
      AppLanguage.assamese:
          'লগইন, ফটো আমদানি, সংৰক্ষণ/ৰপ্তানি, গ্ৰাহকভুক্তি আৰু অন্যান্য সমস্যাৰ তাৎক্ষণিক উত্তৰ লাভ কৰক। প্ৰকাশৰ পূৰ্বে পোষ্টাৰসমূহ পৰ্যালোচনা কৰা হয়।',
      AppLanguage.konkani:
          'लॉगिन, फोटो आयात, सांबाळप/निर्यात, वर्गणी आनी हेर अडचणींक बेगीन जाप मेळोवच्यो. अ‍ॅपांत दाखयिल्लीं पोस्टरां छापने पयलीं तपासतात.',
      AppLanguage.nepali:
          'लगइन, फोटो आयात, सुरक्षित/निर्यात, सदस्यता र अन्य एप समस्याहरूको द्रुत जवाफ खोज्नुहोस्। एपमा देखाइएका पोस्टरहरू प्रकाशन अघि समीक्षा गरिन्छ।',
      AppLanguage.meitei:
          'Login, photo import, save/export, subscription amasung atei awabasinggi thuna paokhum thengnasi. App da phongba postering publish toudringeida review tou-i.',
      AppLanguage.mizo:
          'Login, thlalak lakluh, save/export, subscription leh harsatna dang chhanna heta tang hian hmu rawh. Poster zawng zawng chhuah hma in endik vek a ni.',
      AppLanguage.kashmiri:
          'لاگ اِن، فوٹو اِمپورٹ، سیو/ایکسپورٹ، سبسکرپشن تہٕ باقٕے عام مسلن ہٕندِ فوری جواب لبِو ییٚتھ۔ شایع گژھنہٕ برونٛٹھ گژھن پوسٹر چیک۔',
      AppLanguage.ladakhi:
          'Login དང་ པར་ལེན་པ། ཉར་ཚགས། ཕྱིར་འདྲེན། མཁོ་སྤྲོད་སོགས་ཀྱི་དཀའ་ངལ་གྱི་ལན་མགྱོགས་མྱུར་དུ་འཚོལ།',
    },
    'Privacy and terms': {
      AppLanguage.hindi: 'गोपनीयता और शर्तें',
      AppLanguage.tamil: 'தனியுரிமை மற்றும் விதிமுறைகள்',
      AppLanguage.kannada: 'ಗೌಪ್ಯತೆ ಮತ್ತು ನಿಯಮಗಳು',
      AppLanguage.malayalam: 'സ്വകാര്യതയും നിബന്ധനകളും',
      AppLanguage.marathi: 'गोपनीयता आणि अटी',
      AppLanguage.gujarati: 'ગોપનીયતા અને શરતો',
      AppLanguage.bengali: 'গোপনীয়তা এবং শর্তাবলী',
      AppLanguage.punjabi: 'ਗੋਪਨੀਯਤਾ ਅਤੇ ਸ਼ਰਤਾਂ',
      AppLanguage.odia: 'ଗୋପନୀୟତା ଏବଂ ସର୍ତ୍ତାବଳୀ',
      AppLanguage.assamese: 'গোপনীয়তা আৰু চৰ্তাৱলী',
      AppLanguage.konkani: 'गोपनीयता आनी अटी',
      AppLanguage.nepali: 'गोपनीयता र सर्तहरू',
      AppLanguage.meitei: 'Privacy & Terms',
      AppLanguage.mizo: 'Privacy leh dan zawng zawng',
      AppLanguage.kashmiri: 'پرائیویسی تہٕ شرائط',
      AppLanguage.ladakhi: 'གསང་རྒྱ་དང་ཆ་རྐྱེན།',
    },
    'Read the app privacy policy and terms of use here.': {
      AppLanguage.hindi: 'ऐप गोपनीयता नीति और उपयोग की शर्तें यहाँ पढ़ें।',
      AppLanguage.tamil:
          'செயலி தனியுரிமைக் கொள்கை மற்றும் பயன்பாட்டு விதிமுறைகளை இங்கே படிக்கவும்.',
      AppLanguage.kannada: 'ಆಪ್ ಗೌಪ್ಯತಾ ನೀತಿ ಮತ್ತು ಬಳಕೆಯ ನಿಯಮಗಳನ್ನು ಇಲ್ಲಿ ಓದಿ.',
      AppLanguage.malayalam:
          'ആപ്പ് സ്വകാര്യതാ നയവും ഉപയോഗ നിബന്ധനകളും ഇവിടെ വായിക്കുക.',
      AppLanguage.marathi: 'अ‍ॅप गोपनीयता धोरण आणि वापराच्या अटी येथे वाचा.',
      AppLanguage.gujarati:
          'એપ્લિકેશન ગોપનીયતા નીતિ અને ઉપયોગની શરતો અહીં વાંચો.',
      AppLanguage.bengali:
          'অ্যাপ গোপনীয়তা নীতি এবং ব্যবহারের শর্তাবলী এখানে পড়ুন।',
      AppLanguage.punjabi: 'ਐਪ ਗੋਪਨੀਯਤਾ ਨੀਤੀ ਅਤੇ ਵਰਤੋਂ ਦੀਆਂ ਸ਼ਰਤਾਂ ਇੱਥੇ ਪੜ੍ਹੋ।',
      AppLanguage.odia: 'ଆପ୍ ଗୋପନୀୟତା ନୀତି ଏବଂ ବ୍ୟବହାର ନିୟମାବଳୀ ଏଠାରେ ପଢ଼ନ୍ତୁ।',
      AppLanguage.assamese:
          'এপ গোপনীয়তা নীতি আৰু ব্যৱহাৰৰ চৰ্তাৱলী ইয়াত পঢ়ক।',
      AppLanguage.konkani: 'अ‍ॅप गोपनीयता नेम आनी वापर अटी हांगा वाच्यात.',
      AppLanguage.nepali: 'एप गोपनीयता नीति र प्रयोगका सर्तहरू यहाँ पढ्नुहोस्।',
      AppLanguage.meitei: 'App privacy policy amasung terms of use asi khallu.',
      AppLanguage.mizo:
          'App privacy policy leh hman dan tur dan te heta tang hian chhiar rawh.',
      AppLanguage.kashmiri: 'ایپ پرائیویسی پالیسی تہٕ شرائط پٔریو ییٚتھ۔',
      AppLanguage.ladakhi: 'ཉེར་སྤྱོད་གསང་རྒྱ་དང་ཆ་རྐྱེན་འདི་ནས་ཀློགས།',
    },
    'Privacy Policy': {
      AppLanguage.hindi: 'गोपनीयता नीति',
      AppLanguage.tamil: 'தனியுரிமைக் கொள்கை',
      AppLanguage.kannada: 'ಗೌಪ್ಯತಾ ನೀತಿ',
      AppLanguage.malayalam: 'സ്വകാര്യതാ നയം',
      AppLanguage.marathi: 'गोपनीयता धोरण',
      AppLanguage.gujarati: 'ગોપનીયતા નીતિ',
      AppLanguage.bengali: 'গোপনীয়তা নীতি',
      AppLanguage.punjabi: 'ਗੋਪਨੀਯਤਾ ਨੀਤੀ',
      AppLanguage.odia: 'ଗୋପନୀୟତା ନୀତି',
      AppLanguage.assamese: 'গোপনীয়তা নীতি',
      AppLanguage.konkani: 'गोपनीयता धोरण',
      AppLanguage.nepali: 'गोपनीयता नीति',
      AppLanguage.meitei: 'Privacy Policy',
      AppLanguage.mizo: 'Privacy Policy',
      AppLanguage.kashmiri: 'پرائیویسی پالیسی',
      AppLanguage.ladakhi: 'གསང་རྒྱའི་སྲིད་ཇུས།',
    },
    'Terms & Conditions': {
      AppLanguage.hindi: 'नियम और शर्तें',
      AppLanguage.tamil: 'விதிமுறைகள் & நிபந்தனைகள்',
      AppLanguage.kannada: 'ನಿಯಮಗಳು ಮತ್ತು ಷರತ್ತುಗಳು',
      AppLanguage.malayalam: 'നിബന്ധനകളും വ്യവസ്ഥകളും',
      AppLanguage.marathi: 'नियम आणि अटी',
      AppLanguage.gujarati: 'નિયમો અને શરતો',
      AppLanguage.bengali: 'নিয়ম ও শর্তাবলী',
      AppLanguage.punjabi: 'ਨਿਯਮ ਅਤੇ ਸ਼ਰਤਾਂ',
      AppLanguage.odia: 'ନିୟମ ଏବଂ ସର୍ତ୍ତାବଳୀ',
      AppLanguage.assamese: 'নিয়ম আৰু চৰ্তাৱলী',
      AppLanguage.konkani: 'नेम आनी अटी',
      AppLanguage.nepali: 'नियम तथा सर्तहरू',
      AppLanguage.meitei: 'Terms & Conditions',
      AppLanguage.mizo: 'Dan leh Hrai',
      AppLanguage.kashmiri: 'شرائط و ضوابط',
      AppLanguage.ladakhi: 'ཆ་རྐྱེན་དང་ཁྲིམས་ལུགས།',
    },
    'Still need help?': {
      AppLanguage.hindi: 'क्या अभी भी सहायता चाहिए?',
      AppLanguage.tamil: 'இன்னும் உதவி தேவையா?',
      AppLanguage.kannada: 'ಇನ್ನೂ ಸಹಾಯ ಬೇಕೇ?',
      AppLanguage.malayalam: 'ഇപ്പോഴും സഹായം ആവശ്യമുണ്ടോ?',
      AppLanguage.marathi: 'अजूनही मदत हवी आहे का?',
      AppLanguage.gujarati: 'હજુ પણ મદદની જરૂર છે?',
      AppLanguage.bengali: 'এখনও সাহায্য প্রয়োজন?',
      AppLanguage.punjabi: 'ਕੀ ਅਜੇ ਵੀ ਮਦਦ ਚਾਹੀਦੀ ਹੈ?',
      AppLanguage.odia: 'ଏବେ ବି ସାହାଯ୍ୟ ଆବଶ୍ୟକ କି?',
      AppLanguage.assamese: 'এতিয়াও সহায়ৰ প্ৰয়োজন নেকি?',
      AppLanguage.konkani: 'अजूनय मदत जाय?',
      AppLanguage.nepali: 'अझै मद्दत चाहिन्छ?',
      AppLanguage.meitei: 'Atei mateng mathou tari-ba?',
      AppLanguage.mizo: 'Tanpuina i la mamawh cheu em?',
      AppLanguage.kashmiri: 'کٔریو ژھانٛڈَن مددٕچ ضروٗرتھ چھا؟',
      AppLanguage.ladakhi: 'ད་དུང་རོགས་རམ་དགོས་སམ།',
    },
    'Email us with the issue details. If you opened a question above, that context will also be added to the draft email.': {
      AppLanguage.hindi:
          'समस्या विवरण के साथ हमें ईमेल करें। यदि आपने ऊपर कोई प्रश्न खोला है, तो वह संदर्भ भी ड्राफ्ट ईमेल में जुड़ जाएगा।',
      AppLanguage.tamil:
          'சிக்கல் விவரங்களுடன் எங்களுக்கு மின்னஞ்சல் அனுப்பவும். மேலே ஒரு கேள்வியைத் திறந்திருந்தால், அந்த விவரமும் சேர்க்கப்படும்.',
      AppLanguage.kannada:
          'ಸಮಸ್ಯೆಯ ವಿವರಗಳೊಂದಿಗೆ ನಮಗೆ ಇಮೇಲ್ ಮಾಡಿ. ನೀವು ಮೇಲೆ ಪ್ರಶ್ನೆಯನ್ನು ತೆರೆದಿದ್ದರೆ, ಆ ವಿವರವೂ ಡ್ರಾಫ್ಟ್ ಇಮೇಲ್‌ನಲ್ಲಿ ಸೇರಿಸಲ್ಪಡುತ್ತದೆ.',
      AppLanguage.malayalam:
          'പ്രശ്ന വിവരങ്ങളുമായി ഞങ്ങൾക്ക് ഇമെയിൽ ചെയ്യുക. മുകളിലുള്ള ചോദ്യം തുറന്നിട്ടുണ്ടെങ്കിൽ, ആ സന്ദർഭവും ചേർക്കും.',
      AppLanguage.marathi:
          'समस्येच्या तपशीलासह आम्हाला ईमेल करा. तुम्ही वरील प्रश्न उघडल्यास, तो संदर्भ मसुदा ईमेलमध्ये जोडला जाईल.',
      AppLanguage.gujarati:
          'સમસ્યાની વિગતો સાથે અમને ઇમેઇલ કરો. જો તમે ઉપર પ્રશ્ન ખોલ્યો હોય, તો તે સંદર્ભ પણ ડ્રાફ્ટ ઇમેઇલમાં ઉમેરવામાં આવશે.',
      AppLanguage.bengali:
          'সমস্যার বিবরণ সহ আমাদের ইমেল করুন। আপনি উপরে কোনো প্রশ্ন খুললে তা ড্রাফ্ট ইমেলে যুক্ত হবে।',
      AppLanguage.punjabi:
          'ਮੁੱਦੇ ਦੇ ਵੇਰਵਿਆਂ ਨਾਲ ਸਾਨੂੰ ਈਮੇਲ ਕਰੋ। ਜੇਕਰ ਤੁਸੀਂ ਉੱਪਰ ਕੋਈ ਸਵਾਲ ਖੋਲ੍ਹਿਆ ਹੈ, ਤਾਂ ਉਹ ਡਰਾਫਟ ਈਮੇਲ ਵਿੱਚ ਸ਼ਾਮਲ ਹੋਵੇਗਾ।',
      AppLanguage.odia:
          'ସମସ୍ୟା ବିବରଣୀ ସହିତ ଆମକୁ ଇମେଲ୍ କରନ୍ତୁ। ଯଦି ଆପଣ ଉପରେ ଏକ ପ୍ରଶ୍ନ ଖୋଲିଛନ୍ତି, ତେବେ ତାହା ଡ୍ରାଫ୍ଟ ଇମେଲରେ ଯୋଡ଼ାଯିବ।',
      AppLanguage.assamese:
          'সমস্যাৰ বিৱৰণ সহ আমালৈ ইমেইল কৰক। আপুনি ওপৰত প্ৰশ্ন বাছিলে সেয়া ড্ৰাফ্ট ইমেইলত যোগ হ’ব।',
      AppLanguage.konkani:
          'समस्येच्या तपशीलांसयत आमकां ईमेल करात. तुमी वयलो प्रस्न उकत केल्यार, तो संदर्भ ड्राफ्ट ईमेलांत जोडटलो.',
      AppLanguage.nepali:
          'समस्याको विवरण सहित हामीलाई इमेल गर्नुहोस्। यदि तपाईंले माथिको प्रश्न खोल्नुभयो भने, त्यो मस्यौदा इमेलमा थपिनेछ।',
      AppLanguage.meitei:
          'Awabagi details ga loina email toubiyu. Mathaktagi wahang khallabadi draft email da yapkhatkani.',
      AppLanguage.mizo:
          'I harsatna min rawn email rawh. Chanchin i thlan kha email draft-ah a lo tel bawk ang.',
      AppLanguage.kashmiri:
          'مسلہٕ کس تفصیلات سٟتۍ کٔریو سانہِ ای میل۔ برونٛٹھ سوالُک سیاق و سباق تہِ گژھہِ شامل۔',
      AppLanguage.ladakhi:
          'དཀའ་ངལ་གྱི་གནས་ཚུལ་དང་བཅས་ཏེ་ང་ཚོར་ email གཏོང་གནང།',
    },
    'Email support': {
      AppLanguage.hindi: 'सपोर्ट को ईमेल करें',
      AppLanguage.tamil: 'ஆதரவுக்கு மின்னஞ்சல் அனுப்பவும்',
      AppLanguage.kannada: 'ಬೆಂಬಲಕ್ಕೆ ಇಮೇಲ್ ಮಾಡಿ',
      AppLanguage.malayalam: 'പിന്തുണയ്ക്ക് ഇമെയിൽ ചെയ്യുക',
      AppLanguage.marathi: 'सपोर्टला ईमेल करा',
      AppLanguage.gujarati: 'સપોર્ટને ઇમેઇલ કરો',
      AppLanguage.bengali: 'সাপোর্টে ইমেল করুন',
      AppLanguage.punjabi: 'ਸਹਾਇਤਾ ਲਈ ਈਮੇਲ ਕਰੋ',
      AppLanguage.odia: 'ସମର୍ଥନକୁ ଇମେଲ୍ କରନ୍ତୁ',
      AppLanguage.assamese: 'সমৰ্থনলৈ ইমেইল কৰক',
      AppLanguage.konkani: 'सपोर्टाक ईमेल धाडात',
      AppLanguage.nepali: 'सपोर्टलाई इमेल गर्नुहोस्',
      AppLanguage.meitei: 'Email support',
      AppLanguage.mizo: 'Support email rawh',
      AppLanguage.kashmiri: 'سپورٹَس کٔریو ای میل',
      AppLanguage.ladakhi: 'རྒྱབ་སྐྱོར་ལ་ email ཐོངས།',
    },
    'Copy support email': {
      AppLanguage.hindi: 'सपोर्ट ईमेल कॉपी करें',
      AppLanguage.tamil: 'ஆதரவு மின்னஞ்சலை நகலெடுக்கவும்',
      AppLanguage.kannada: 'ಬೆಂಬಲ ಇಮೇಲ್ ನಕಲಿಸಿ',
      AppLanguage.malayalam: 'പിന്തുണ ഇമെയിൽ പകർത്തുക',
      AppLanguage.marathi: 'सपोर्ट ईमेल कॉपी करा',
      AppLanguage.gujarati: 'સપોર્ટ ઇમેઇલ કૉપિ કરો',
      AppLanguage.bengali: 'সাপোর্ট ইমেল কপি করুন',
      AppLanguage.punjabi: 'ਸਹਾਇਤਾ ਈਮੇਲ ਕਾਪੀ ਕਰੋ',
      AppLanguage.odia: 'ସମର୍ଥନ ଇମେଲ୍ କପି କରନ୍ତୁ',
      AppLanguage.assamese: 'সমৰ্থন ইমেইল কপি কৰক',
      AppLanguage.konkani: 'सपोर्ट ईमेल कॉपी करात',
      AppLanguage.nepali: 'सपोर्ट इमेल प्रतिलिपि गर्नुहोस्',
      AppLanguage.meitei: 'Support email copy toubiyu',
      AppLanguage.mizo: 'Support email copy rawh',
      AppLanguage.kashmiri: 'سپورٹ ای میل کٔریو کاپی',
      AppLanguage.ladakhi: 'རྒྱབ་སྐྱོར་ email འདྲ་བཤུས་བྱོས།',
    },
    'Hello Mana Poster Ai team,\n\nIssue details:\n-': {
      AppLanguage.hindi:
          'नमस्ते Mana Poster Ai टीम,\n\nमेरी समस्या का विवरण:\n-',
      AppLanguage.tamil:
          'வணக்கம் Mana Poster Ai குழு,\n\nசிக்கல் விவரங்கள்:\n-',
      AppLanguage.kannada:
          'ನಮಸ್ಕಾರ Mana Poster Ai ತಂಡ,\n\nನನ್ನ ಸಮಸ್ಯೆಯ ವಿವರಗಳು:\n-',
      AppLanguage.malayalam:
          'നമസ്കാരം Mana Poster Ai ടീം,\n\nഎന്റെ പ്രശ്ന വിവരങ്ങൾ:\n-',
      AppLanguage.marathi:
          'नमस्कार Mana Poster Ai टीम,\n\nमाझ्या समस्येचे तपशील:\n-',
      AppLanguage.gujarati:
          'નમસ્તે Mana Poster Ai ટીમ,\n\nમારી સમસ્યાની વિગતો:\n-',
      AppLanguage.bengali:
          'নমস্কার Mana Poster Ai টিম,\n\nআমার সমস্যার বিবরণ:\n-',
      AppLanguage.punjabi:
          'ਸਤਿ ਸ੍ਰੀ ਅਕਾਲ Mana Poster Ai ਟੀਮ,\n\nਮੇਰੀ ਸਮੱਸਿਆ ਦੇ ਵੇਰਵੇ:\n-',
      AppLanguage.odia: 'ନମସ୍କାର Mana Poster Ai ଟିମ୍,\n\nମୋ ସମସ୍ୟାର ବିବରଣୀ:\n-',
      AppLanguage.assamese:
          'নমস্কাৰ Mana Poster Ai দল,\n\nমোৰ সমস্যাৰ বিৱৰণ:\n-',
      AppLanguage.konkani:
          'नमस्कार Mana Poster Ai टिम,\n\nम्हज्या समस्येचो तपशील:\n-',
      AppLanguage.nepali:
          'नमस्ते Mana Poster Ai टोली,\n\nमेरो समस्याको विवरण:\n-',
      AppLanguage.meitei:
          'Khurumjari Mana Poster Ai team,\n\nEigi awabagi details:\n-',
      AppLanguage.mizo:
          'Chibai Mana Poster Ai team,\n\nKa harsatna details:\n-',
      AppLanguage.kashmiri:
          'سلام Mana Poster Ai ٹیم،\n\nمیٚأنۍ مسلہٕ کِس تفصیلات:\n-',
      AppLanguage.ladakhi:
          'འཚམས་འདྲི་ཞུའོ Mana Poster Ai རུ་ཁག\n\nངའི་དཀའ་ངལ་གྱི་གནས་ཚུལ།\n-',
    },
    'Selected topic': {
      AppLanguage.hindi: 'चयनित विषय',
      AppLanguage.tamil: 'தேர்ந்தெடுக்கப்பட்ட தலைப்பு',
      AppLanguage.kannada: 'ಆಯ್ಕೆಮಾಡಿದ ವಿಷಯ',
      AppLanguage.malayalam: 'തിരഞ്ഞെടുത്ത വിഷയം',
      AppLanguage.marathi: 'निवडलेला विषय',
      AppLanguage.gujarati: 'પસંદ કરેલ વિષય',
      AppLanguage.bengali: 'নির্বাচিত বিষয়',
      AppLanguage.punjabi: 'ਚੁਣਿਆ ਵਿਸ਼ਾ',
      AppLanguage.odia: 'ଚୟନିତ ବିଷୟ',
      AppLanguage.assamese: 'নিৰ্বাচিত বিষয়',
      AppLanguage.konkani: 'वेंचून काडिल्लो विशय',
      AppLanguage.nepali: 'चयनित विषय',
      AppLanguage.meitei: 'Selected topic',
      AppLanguage.mizo: 'Thupui thlan',
      AppLanguage.kashmiri: 'مُنتخب موضوٗع',
      AppLanguage.ladakhi: 'འདེམས་པའི་བརྗོད་གཞི།',
    },
    'Could not open the email app. Please use the support email manually.': {
      AppLanguage.hindi:
          'ईमेल ऐप नहीं खुला। कृपया मैन्युअल रूप से सपोर्ट ईमेल का उपयोग करें।',
      AppLanguage.tamil:
          'மின்னஞ்சல் செயலி திறக்கப்படவில்லை. ஆதரவு மின்னஞ்சலை கைமுறையாகப் பயன்படுத்தவும்.',
      AppLanguage.kannada:
          'ಇಮೇಲ್ ಅಪ್ಲಿಕೇಶನ್ ತೆರೆಯಲು ಸಾಧ್ಯವಾಗಲಿಲ್ಲ. ದಯವಿಟ್ಟು ಬೆಂಬಲ ಇಮೇಲ್ ಅನ್ನು ಹಸ್ತಚಾಲಿತವಾಗಿ ಬಳಸಿ.',
      AppLanguage.malayalam:
          'ഇമെയിൽ ആപ്പ് തുറക്കാൻ കഴിഞ്ഞില്ല. പിന്തുണാ ഇമെയിൽ നേരിട്ട് ഉപയോഗിക്കുക.',
      AppLanguage.marathi:
          'ईमेल अ‍ॅप उघडता आले नाही. कृपया सपोर्ट ईमेल व्यक्तिचलितपणे वापरा.',
      AppLanguage.gujarati:
          'ઇમેઇલ એપ્લિકેશન ખોલી શકાઈ નથી. કૃપા કરીને સપોર્ટ ઇમેઇલનો ઉપયોગ કરો.',
      AppLanguage.bengali:
          'ইমেল অ্যাপ খোলা যায়নি। অনুগ্রহ করে সাপোর্ট ইমেল ব্যবহার করুন।',
      AppLanguage.punjabi:
          'ਈਮੇਲ ਐਪ ਨਹੀਂ ਖੁੱਲ੍ਹ ਸਕੀ। ਕਿਰਪਾ ਕਰਕੇ ਸਹਾਇਤਾ ਈਮੇਲ ਦੀ ਵਰਤੋਂ ਕਰੋ।',
      AppLanguage.odia:
          'ଇମେଲ୍ ଆପ୍ ଖୋଲିପାରିଲା ନାହିଁ। ଦୟାକରି ସମର୍ଥନ ଇମେଲ୍ ବ୍ୟବହାର କରନ୍ତୁ।',
      AppLanguage.assamese:
          'ইমেইল এপ খোল খাব নোৱাৰিলে। অনুগ্ৰহ কৰি সমৰ্থন ইমেইল ব্যৱহাৰ কৰক।',
      AppLanguage.konkani:
          'ईमेल अ‍ॅप उकतें जालें ना. उपकार करून सपोर्ट ईमेल वापरात.',
      AppLanguage.nepali:
          'इमेल एप खोल्न सकिएन। कृपया म्यानुअल रूपमा सपोर्ट इमेल प्रयोग गर्नुहोस्।',
      AppLanguage.meitei:
          'Email app hangdokpa ngamde. Support email manually sijinnabiyu.',
      AppLanguage.mizo:
          'Email app hawng thei lo. Khawngaihin support email hi mahni in hmang mai rawh.',
      AppLanguage.kashmiri:
          'ای میل ایپ نہ کھٔلِتھ۔ مہربٲنی کٔرتھ کٔریو سَپورٹ ای میل پانے اِستعمال۔',
      AppLanguage.ladakhi:
          'Email app ཁ་འབྱེད་མ་ཐུབ། ལག་པས་ support email བེད་སྤྱོད་གནང།',
    },
    'Support email copied.': {
      AppLanguage.hindi: 'सपोर्ट ईमेल कॉपी किया गया।',
      AppLanguage.tamil: 'ஆதரவு மின்னஞ்சல் நகலெடுக்கப்பட்டது.',
      AppLanguage.kannada: 'ಬೆಂಬಲ ಇಮೇಲ್ ನಕಲಿಸಲಾಗಿದೆ.',
      AppLanguage.malayalam: 'പിന്തുണ ഇമെയിൽ പകർത്തി.',
      AppLanguage.marathi: 'सपोर्ट ईमेल कॉपी केले.',
      AppLanguage.gujarati: 'સપોર્ટ ઇમેઇલ કૉપિ થયો.',
      AppLanguage.bengali: 'সাপোর্ট ইমেল কপি করা হয়েছে।',
      AppLanguage.punjabi: 'ਸਹਾਇਤਾ ਈਮੇਲ ਕਾਪੀ ਕੀਤੀ ਗਈ।',
      AppLanguage.odia: 'ସମର୍ଥନ ଇମେଲ୍ କପି ହୋଇଛି।',
      AppLanguage.assamese: 'সমৰ্থন ইমেইল কপি কৰা হ’ল।',
      AppLanguage.konkani: 'सपोर्ट ईमेल कॉपी जाली.',
      AppLanguage.nepali: 'सपोर्ट इमेल प्रतिलिपि गरियो।',
      AppLanguage.meitei: 'Support email copy toukhraba.',
      AppLanguage.mizo: 'Support email copy fel a ni.',
      AppLanguage.kashmiri: 'سپورٹ ای میل آو کاپی کرنہٕ۔',
      AppLanguage.ladakhi: 'རྒྱབ་སྐྱོར་ email འདྲ་བཤུས་བྱས་ཚར།',
    },
  };

  String _localized({required String telugu, required String english}) {
    final dict = _helpDictionary[english];
    return AppStrings(language).localized(
      telugu: telugu,
      english: english,
      hindi: dict?[AppLanguage.hindi],
      tamil: dict?[AppLanguage.tamil],
      kannada: dict?[AppLanguage.kannada],
      malayalam: dict?[AppLanguage.malayalam],
      marathi: dict?[AppLanguage.marathi],
      gujarati: dict?[AppLanguage.gujarati],
      bengali: dict?[AppLanguage.bengali],
      punjabi: dict?[AppLanguage.punjabi],
      odia: dict?[AppLanguage.odia],
      assamese: dict?[AppLanguage.assamese],
      konkani: dict?[AppLanguage.konkani],
      nepali: dict?[AppLanguage.nepali],
      meitei: dict?[AppLanguage.meitei],
      mizo: dict?[AppLanguage.mizo],
      kashmiri: dict?[AppLanguage.kashmiri],
      ladakhi: dict?[AppLanguage.ladakhi],
    );
  }

  String get title => _localized(
    telugu:
        '\u0C38\u0C39\u0C3E\u0C2F\u0C02 & \u0C38\u0C2A\u0C4B\u0C30\u0C4D\u0C1F\u0C4D',
    english: 'Help & Support',
  );

  String get faqLabel => _localized(
    telugu:
        '\u0C24\u0C30\u0C1A\u0C41\u0C17\u0C3E \u0C35\u0C1A\u0C4D\u0C1A\u0C47 \u0C2A\u0C4D\u0C30\u0C36\u0C4D\u0C28\u0C32\u0C41',
    english: 'Frequently asked questions',
  );

  String get headerTitle => _localized(
    telugu:
        '\u0C38\u0C2E\u0C38\u0C4D\u0C2F\u0C15\u0C3F \u0C35\u0C46\u0C02\u0C1F\u0C28\u0C47 \u0C2E\u0C3E\u0C30\u0C4D\u0C17\u0C26\u0C30\u0C4D\u0C36\u0C15\u0C02',
    english: 'Quick guidance for common issues',
  );

  String get headerSubtitle => _localized(
    telugu:
        '\u0C32\u0C3E\u0C17\u0C3F\u0C28\u0C4D, \u0C2B\u0C4B\u0C1F\u0C4B \u0C0E\u0C02\u0C2A\u0C3F\u0C15, \u0C38\u0C47\u0C35\u0C4D, \u0C0E\u0C17\u0C41\u0C2E\u0C24\u0C3F, \u0C38\u0C2C\u0C4D\u0C38\u0C4D\u0C15\u0C4D\u0C30\u0C3F\u0C2A\u0C4D\u0C37\u0C28\u0C4D \u0C32\u0C47\u0C26\u0C3E \u0C38\u0C3E\u0C27\u0C3E\u0C30\u0C23 \u0C2F\u0C3E\u0C2A\u0C4D \u0C35\u0C3F\u0C28\u0C3F\u0C2F\u0C4B\u0C17\u0C3E\u0C28\u0C3F\u0C15\u0C3F \u0C38\u0C02\u0C2C\u0C02\u0C27\u0C3F\u0C02\u0C1A\u0C3F\u0C28 \u0C38\u0C3E\u0C27\u0C3E\u0C30\u0C23 \u0C2A\u0C4D\u0C30\u0C36\u0C4D\u0C28\u0C32\u0C15\u0C41 \u0C07\u0C15\u0C4D\u0C15\u0C21\u0C47 \u0C38\u0C2E\u0C3E\u0C27\u0C3E\u0C28\u0C3E\u0C32\u0C41 \u0C09\u0C28\u0C4D\u0C28\u0C3E\u0C2F\u0C3F. \u0C2F\u0C3E\u0C2A\u0C4D\u0C32\u0C4B \u0C15\u0C28\u0C3F\u0C2A\u0C3F\u0C02\u0C1A\u0C47 \u0C2A\u0C4B\u0C38\u0C4D\u0C1F\u0C30\u0C4D\u0C32\u0C41 \u0C2A\u0C4D\u0C30\u0C1A\u0C41\u0C30\u0C23\u0C15\u0C41 \u0C2E\u0C41\u0C02\u0C26\u0C41 review \u0C1A\u0C47\u0C2F\u0C2C\u0C21\u0C24\u0C3E\u0C2F\u0C3F.',
    english:
        'Find quick answers for login, photo import, save/export, subscription, and other common app issues. Posters shown in the app are reviewed before publishing.',
  );

  String get legalTitle => _localized(
    telugu:
        '\u0C2A\u0C4D\u0C30\u0C48\u0C35\u0C38\u0C40 \u0C2E\u0C30\u0C3F\u0C2F\u0C41 \u0C28\u0C3F\u0C2C\u0C02\u0C27\u0C28\u0C32\u0C41',
    english: 'Privacy and terms',
  );

  String get legalSubtitle => _localized(
    telugu:
        '\u0C2F\u0C3E\u0C2A\u0C4D \u0C35\u0C3F\u0C28\u0C3F\u0C2F\u0C4B\u0C17\u0C02, \u0C21\u0C47\u0C1F\u0C3E \u0C28\u0C3F\u0C30\u0C4D\u0C35\u0C39\u0C23 \u0C2E\u0C30\u0C3F\u0C2F\u0C41 \u0C28\u0C3F\u0C2C\u0C02\u0C27\u0C28\u0C32 \u0C35\u0C3F\u0C35\u0C30\u0C3E\u0C32\u0C41 \u0C07\u0C15\u0C4D\u0C15\u0C21 \u0C1A\u0C42\u0C21\u0C35\u0C1A\u0C4D\u0C1A\u0C41.',
    english: 'Read the app privacy policy and terms of use here.',
  );

  String get privacyLabel => _localized(
    telugu:
        '\u0C2A\u0C4D\u0C30\u0C48\u0C35\u0C38\u0C40 \u0C2A\u0C3E\u0C32\u0C38\u0C40',
    english: 'Privacy Policy',
  );

  String get termsLabel => _localized(
    telugu: '\u0C28\u0C3F\u0C2C\u0C02\u0C27\u0C28\u0C32\u0C41',
    english: 'Terms & Conditions',
  );

  String get stillNeedHelpTitle => _localized(
    telugu:
        '\u0C07\u0C02\u0C15\u0C3E \u0C38\u0C39\u0C3E\u0C2F\u0C02 \u0C15\u0C3E\u0C35\u0C3E\u0C32\u0C3E?',
    english: 'Still need help?',
  );

  String get stillNeedHelpSubtitle => _localized(
    telugu:
        '\u0C2E\u0C40 \u0C38\u0C2E\u0C38\u0C4D\u0C2F \u0C35\u0C3F\u0C35\u0C30\u0C3E\u0C32\u0C28\u0C41 \u0C2E\u0C3E\u0C15\u0C41 \u0C2E\u0C46\u0C2F\u0C3F\u0C32\u0C4D \u0C1A\u0C47\u0C2F\u0C02\u0C21\u0C3F. \u0C2E\u0C40\u0C30\u0C41 \u0C0E\u0C02\u0C1A\u0C41\u0C15\u0C41\u0C28\u0C4D\u0C28 \u0C2A\u0C4D\u0C30\u0C36\u0C4D\u0C28\u0C15\u0C41 \u0C38\u0C02\u0C2C\u0C02\u0C27\u0C3F\u0C02\u0C1A\u0C3F\u0C28 \u0C35\u0C3F\u0C35\u0C30\u0C3E\u0C32\u0C41 \u0C15\u0C42\u0C21\u0C3E \u0C06\u0C1F\u0C4B\u0C2E\u0C47\u0C1F\u0C3F\u0C15\u0C4D\u0C17\u0C3E \u0C1C\u0C4B\u0C21\u0C3F\u0C02\u0C1A\u0C2C\u0C21\u0C24\u0C3E\u0C2F\u0C3F.',
    english:
        'Email us with the issue details. If you opened a question above, that context will also be added to the draft email.',
  );

  String get contactButton => _localized(
    telugu:
        '\u0C38\u0C2A\u0C4B\u0C30\u0C4D\u0C1F\u0C4D\u0C15\u0C41 \u0C07\u0C2E\u0C46\u0C2F\u0C3F\u0C32\u0C4D \u0C2A\u0C02\u0C2A\u0C02\u0C21\u0C3F',
    english: 'Email support',
  );

  String get copyEmailButton => _localized(
    telugu:
        '\u0C38\u0C2A\u0C4B\u0C30\u0C4D\u0C1F\u0C4D \u0C07\u0C2E\u0C46\u0C2F\u0C3F\u0C32\u0C4D \u0C15\u0C3E\u0C2A\u0C40 \u0C1A\u0C47\u0C2F\u0C02\u0C21\u0C3F',
    english: 'Copy support email',
  );

  String get defaultSubject => 'Mana Poster Ai Support Request';

  String get defaultBody => _localized(
    telugu:
        '\u0C28\u0C2E\u0C38\u0C4D\u0C15\u0C3E\u0C30\u0C02 Mana Poster Ai \u0C1F\u0C40\u0C2E\u0C4D,\n\n\u0C28\u0C3E \u0C38\u0C2E\u0C38\u0C4D\u0C2F \u0C35\u0C3F\u0C35\u0C30\u0C3E\u0C32\u0C41:\n-',
    english: 'Hello Mana Poster Ai team,\n\nIssue details:\n-',
  );

  String get contextLabel => _localized(
    telugu:
        '\u0C0E\u0C02\u0C1A\u0C41\u0C15\u0C41\u0C28\u0C4D\u0C28 \u0C35\u0C3F\u0C37\u0C2F\u0C02',
    english: 'Selected topic',
  );

  String get emailOpenFailed => _localized(
    telugu:
        '\u0C07\u0C2E\u0C46\u0C2F\u0C3F\u0C32\u0C4D \u0C2F\u0C3E\u0C2A\u0C4D \u0C13\u0C2A\u0C46\u0C28\u0C4D \u0C15\u0C3E\u0C32\u0C47\u0C26\u0C41. \u0C26\u0C2F\u0C1A\u0C47\u0C38\u0C3F \u0C38\u0C2A\u0C4B\u0C30\u0C4D\u0C1F\u0C4D \u0C07\u0C2E\u0C46\u0C2F\u0C3F\u0C32\u0C4D\u0C28\u0C41 \u0C2E\u0C3E\u0C28\u0C4D\u0C2F\u0C41\u0C35\u0C32\u0C4D\u0C17\u0C3E \u0C09\u0C2A\u0C2F\u0C4B\u0C17\u0C3F\u0C02\u0C1A\u0C02\u0C21\u0C3F.',
    english:
        'Could not open the email app. Please use the support email manually.',
  );

  String get emailCopied => _localized(
    telugu:
        '\u0C38\u0C2A\u0C4B\u0C30\u0C4D\u0C1F\u0C4D \u0C07\u0C2E\u0C46\u0C2F\u0C3F\u0C32\u0C4D \u0C15\u0C3E\u0C2A\u0C40 \u0C05\u0C2F\u0C3F\u0C02\u0C26\u0C3F.',
    english: 'Support email copied.',
  );
  List<_HelpFaqItem> get faqs {
    final s = AppStrings(language);
    return <_HelpFaqItem>[
      _HelpFaqItem(
        question: s.localized(
          telugu: 'లాగిన్ పనిచేయకపోతే ఏమి చేయాలి?',
          english: 'What should I do if login fails?',
          hindi: 'यदि लॉगिन काम न करे तो क्या करें?',
          tamil: 'உள்நுழைவு தோல்வியடைந்தால் என்ன செய்வது?',
          kannada: 'ಲಾಗಿನ್ ವಿಫಲವಾದರೆ ಏನು ಮಾಡಬೇಕು?',
          malayalam: 'ലോഗിൻ പരാജയപ്പെട്ടാൽ എന്തുചെയ്യണം?',
          marathi: 'लॉगिन अयशस्वी झाल्यास काय करावे?',
          gujarati: 'જો લૉગિન નિષ્ફળ જાય તો શું કરવું?',
          bengali: 'লগইন ব্যর্থ হলে কী করবেন?',
          punjabi: 'ਜੇ ਲੌਗਇਨ ਅਸਫ਼ਲ ਰਹੇ ਤਾਂ ਕੀ ਕਰਨਾ ਚਾਹੀਦਾ ਹੈ?',
          odia: 'ଲଗଇନ୍ ବିଫଳ ହେଲେ କ’ଣ କରିବେ?',
          assamese: 'লগইন ব্যৰ্থ হ’লে কি কৰিব?',
          konkani: 'लॉगिन जालें ना जाल्यार कितें करचें?',
          nepali: 'लगइन असफल भएमा के गर्ने?',
          meitei: 'লগইন য়াদবা তারবদি করি তৌগদগে?',
          mizo: 'Login theih loh chuan engtin nge tih tur?',
          kashmiri: 'اگر لاگ اِن گۆم نہٕ تَلِہ کیاہ کَرُن؟',
          ladakhi: 'ནང་འཛུལ་མ་ཐུབ་ན་ཅི་ཞིག་བྱེད་དགོས།',
        ),
        answer: s.localized(
          telugu: '1) ఇంటర్నెట్ కనెక్షన్ సరిగ్గా ఉందో చూడండి.\n2) ఇమెయిల్, పాస్‌వర్డ్ సరిగా ఇచ్చారో పరిశీలించండి.\n3) అవసరమైతే Forgot Password ఉపయోగించండి.\n4) Google Sign-In అయితే account permission ఇవ్వబడిందో చూడండి.',
          english: '1) Check your internet connection.\n2) Confirm the email and password.\n3) Use Forgot Password if needed.\n4) For Google Sign-In, make sure account permissions are granted.',
          hindi: '1) इंटरनेट कनेक्शन जांचें।\n2) ईमेल और पासवर्ड की पुष्टि करें।\n3) जरूरत पड़ने पर Forgot Password का उपयोग करें।\n4) Google Sign-In के लिए अकाउंट अनुमति जांचें।',
          tamil: '1) இணைய இணைப்பைச் சரிபார்க்கவும்.\n2) மின்னஞ்சல் மற்றும் கடவுச்சொல்லை உறுதிப்படுத்தவும்.\n3) தேவைப்பட்டால் Forgot Password பயன்படுத்தவும்.\n4) Google Sign-In அனுமதி வழங்கப்பட்டுள்ளதா எனப் பார்க்கவும்.',
          kannada: '1) ಇಂಟರ್ನೆಟ್ ಸಂಪರ್ಕವನ್ನು ಪರಿಶೀಲಿಸಿ.\n2) ಇಮೇಲ್ ಮತ್ತು ಪಾಸ್‌ವರ್ಡ್ ಸರಿಯಾಗಿದೆಯೇ ಖಚಿತಪಡಿಸಿ.\n3) ಅಗತ್ಯವಿದ್ದರೆ Forgot Password ಬಳಸಿ.\n4) Google Sign-In ಅನುಮತಿ ನೀಡಲಾಗಿದೆಯೇ ನೋಡಿ.',
          malayalam: '1) ഇന്റർനെറ്റ് കണക്ഷൻ പരിശോധിക്കുക.\n2) ഇമെയിലും പാസ്‌വേഡും സ്ഥിരീകരിക്കുക.\n3) ആവശ്യമെങ്കിൽ Forgot Password ഉപയോഗിക്കുക.\n4) Google Sign-In അനുമതി നൽകിയിട്ടുണ്ടോ എന്ന് പരിശോധിക്കുക.',
          marathi: '1) इंटरनेट कनेक्शन तपासा.\n2) ईमेल आणि पासवर्ड तपासा.\n3) आवश्यक असल्यास Forgot Password वापरा.\n4) Google Sign-In साठी परवानगी दिली आहे का ते तपासा.',
          gujarati: '1) ઇન્ટરનેટ કનેક્શન તપાસો.\n2) ઇમેઇલ અને પાસવર્ડ ચકાસો.\n3) જરૂર હોય તો Forgot Password નો ઉપયોગ કરો.\n4) Google Sign-In માટે એકાઉન્ટ પરવાનગી આપી છે કે નહીં તે જુઓ.',
          bengali: '1) ইন্টারনেট সংযোগ পরীক্ষা করুন।\n2) ইমেল এবং পাসওয়ার্ড নিশ্চিত করুন।\n3) প্রয়োজনে Forgot Password ব্যবহার করুন।\n4) Google Sign-In এর জন্য অনুমতি দেওয়া আছে কিনা দেখুন।',
          punjabi: '1) ਇੰਟਰਨੈੱਟ ਕਨੈਕਸ਼ਨ ਦੀ ਜਾਂਚ ਕਰੋ।\n2) ਈਮੇਲ ਅਤੇ ਪਾਸਵਰਡ ਦੀ ਪੁਸ਼ਟੀ ਕਰੋ।\n3) ਲੋੜ ਪੈਣ ਤੇ Forgot Password ਵਰਤੋ।\n4) Google Sign-In ਇਜਾਜ਼ਤ ਦੀ ਜਾਂਚ ਕਰੋ।',
          odia: '1) ଇଣ୍ଟରନେଟ୍ ସଂଯୋଗ ଯାଞ୍ଚ କରନ୍ତୁ।\n2) ଇମେଲ୍ ଏବଂ ପାସୱାର୍ଡ ନିଶ୍ଚିତ କରନ୍ତୁ।\n3) ଆବଶ୍ୟକ ହେଲେ Forgot Password ବ୍ୟବହାର କରନ୍ତୁ।\n4) Google Sign-In ଅନୁମତି ଯାଞ୍ଚ କରନ୍ତୁ।',
          assamese: '1) ইণ্টাৰনেট সংযোগ পৰীক্ষা কৰক।\n2) ইমেইল আৰু পাছৱৰ্ড নিশ্চিত কৰক।\n3) প্ৰয়োজন হ’লে Forgot Password ব্যৱহাৰ কৰক।\n4) Google Sign-In অনুমতি পৰীক্ষা কৰক।',
          konkani: '1) इंटरनेट कनेक्शन तपासा.\n2) ईमेल आनी पासवर्ड खात्री करात.\n3) गरज पडल्यार Forgot Password वापरा.\n4) Google Sign-In खातीर परवानगी दिल्या काय ना तें पळयात.',
          nepali: '1) इन्टरनेट जडान जाँच गर्नुहोस्।\n2) इमेल र पासवर्ड पुष्टि गर्नुहोस्।\n3) आवश्यक भएमा Forgot Password प्रयोग गर्नुहोस्।\n4) Google Sign-In अनुमतिको पुष्टि गर्नुहोस्।',
          meitei: '1) ইন্টারনেট কন্নেক্সন য়েংবীয়ু।\n2) ইমেল অমসুং পাসৱার্দ চুম্ব্রা য়েংবীয়ু।\n3) মথৌ তারবদি Forgot Password শীজিন্নবীয়ু।\n4) Google Sign-In পার্মিসন য়াওব্রা য়েংবীয়ু।',
          mizo: '1) Internet connection check rawh.\n2) Email leh password confirm rawh.\n3) A ngaih chuan Forgot Password hmang rawh.\n4) Google Sign-In permission pe em tih en rawh.',
          kashmiri: '1) اِنٹرنیٚٹ کَنیکشن کٔرِو چیک۔\n2) ای میل تہٕ پاسوَرڈ کٔرِو پَکَہ۔\n3) ضروٗرتھ پؠنہٕ پؠٹھ کٔریو Forgot Password اِستعمال۔\n4) Google Sign-In اِجازت کٔرِو چیک۔',
          ladakhi: '1) དྲ་རྒྱའི་མཐུད་ལམ་ཞིབ་བཤེར་གྱིས།\n2) གློག་འཕྲིན་དང་གསང་ཚིག་ངེས་གཏན་བཟོས།\n3) དགོས་གལ་བྱུང་ན་ Forgot Password སྤྱོད།\n4) Google Sign-In ཆོག་མཆན་ཡོད་མེད་ལྟོས།',
        ),
      ),
      _HelpFaqItem(
        question: s.localized(
          telugu: 'Community image/quote upload పనిచేయకపోతే?',
          english: 'What if community image/quote upload is not working?',
          hindi: 'यदि कम्युनिटी इमेज/कोट अपलोड काम न करे तो?',
          tamil: 'சமூக படம்/மேற்கோள் பதிவேற்றம் வேலை செய்யவில்லை என்றால்?',
          kannada: 'ಕಮ್ಯುನಿಟಿ ಇಮೇಜ್/ಕೋಟ್ ಅಪ್‌ಲೋಡ್ ಕೆಲಸ ಮಾಡದಿದ್ದರೆ?',
          malayalam: 'കമ്മ്യൂണിറ്റി ഇമേജ്/കോട്ട് അപ്‌ലോഡ് പ്രവർത്തിക്കുന്നില്ലെങ്കിൽ?',
          marathi: 'कम्युनिटी इमेज/कोट अपलोड काम करत नसल्यास?',
          gujarati: 'જો સમુદાય ઇમેજ/કોટ અપલોડ કામ ન કરતું હોય તો?',
          bengali: 'কমিউনিটি ছবি/উদ্ধৃতি আপলোড কাজ না করলে কী করবেন?',
          punjabi: 'ਜੇ ਕਮਿਊਨਿਟੀ ਚਿੱਤਰ/ਕੋਟ ਅੱਪਲੋਡ ਕੰਮ ਨਾ ਕਰੇ ਤਾਂ?',
          odia: 'କମ୍ୟୁନିଟି ଇମେଜ୍/କୋଟ୍ ଅପଲୋଡ୍ କାମ ନକଲେ?',
          assamese: 'কমিউনিটি ফটো/উদ্ধৃতি আপলোড কাম নকৰিলে?',
          konkani: 'कम्युनिटी इमेज/कोट अपलोड कामाक येना जाल्यार?',
          nepali: 'कम्युनिटी फोटो/उद्धरण अपलोड काम नगरेमा?',
          meitei: 'কম্যুনিটি ইমেজ/কোট অপলোদ তৌবা য়াদরবদি?',
          mizo: 'Community image/quote upload a theih loh chuan?',
          kashmiri: 'اگر کمِیوٗنِٹی تصویٖر یا کوٹ اَپلوڈ گۆم نہٕ؟',
          ladakhi: 'སྤྱི་ཚོགས་འདྲ་པར་རམ་ལུང་འདྲེན་ཡར་འཇུག་མ་ཐུབ་ན།',
        ),
        answer: s.localized(
          telugu: '1) Image upload అయితే Photos లేదా media permission ఇచ్చారో చూడండి.\n2) Quote-only అయితే text ఖాళీగా లేకుండా ఉందో చూడండి.\n3) చాలా పెద్ద image అయితే చిన్న ఫైల్‌తో ప్రయత్నించండి.\n4) Submit అయిన తర్వాత manager review పూర్తయ్యాక మాత్రమే poster app category లో కనిపిస్తుంది.',
          english: '1) For image upload, check photos or media permission.\n2) For quote-only upload, make sure the text is not empty.\n3) Try a smaller image file if needed.\n4) After submit, the poster appears in the app category only after manager review.',
          hindi: '1) इमेज अपलोड के लिए फोटो या मीडिया अनुमति जांचें।\n2) केवल कोट अपलोड के लिए टेक्स्ट खाली न हो।\n3) जरूरत पड़ने पर छोटी इमेज फाइल से प्रयास करें।\n4) सबमिट के बाद मैनेजर रिव्यू पूरा होने पर ही पोस्टर ऐप में दिखेगा।',
          tamil: '1) பட பதிவேற்றத்திற்கு மீடியா அனுமதியைச் சரிபார்க்கவும்.\n2) மேற்கோளுக்கு உரை காலியாக இல்லாமல் இருப்பதை உறுதிசெய்யவும்.\n3) சிறிய கோப்புடன் முயற்சிக்கவும்.\n4) மதிப்பாய்வு முடிந்த பிறகே போஸ்டர் தோன்றும்.',
          kannada: '1) ಫೋಟೋ ಅಪ್‌ಲೋಡ್‌ಗಾಗಿ ಮೀಡಿಯಾ ಅನುಮತಿಯನ್ನು ಪರಿಶೀಲಿಸಿ.\n2) ಕೋಟ್‌ಗಾಗಿ ಪಠ್ಯ ಖಾಲಿಯಾಗಿಲ್ಲವೇ ಖಚಿತಪಡಿಸಿ.\n3) ಸಣ್ಣ ಇಮೇಜ್ ಫೈಲ್‌ನೊಂದಿಗೆ ಪ್ರಯತ್ನಿಸಿ.\n4) ಪರಿಶೀಲನೆ ಪೂರ್ಣಗೊಂಡ ನಂತರವೇ ಪೋಸ್ಟರ್ ಕಾಣಿಸುತ್ತದೆ.',
          malayalam: '1) ഇമേജ് അപ്‌ലോഡിനായി മീഡിയ അനുമതി നൽകിയിട്ടുണ്ടോ എന്ന് പരിശോധിക്കുക.\n2) ടെക്സ്റ്റ് ശൂന്യമല്ലെന്ന് ഉറപ്പാക്കുക.\n3) ചെറിയ ഫയൽ ഉപയോഗിച്ച് ശ്രമിക്കുക.\n4) അവലോകനം പൂർത്തിയായ ശേഷമേ പോസ്റ്റർ കാണിക്കൂ.',
          marathi: '1) इमेज अपलोडसाठी मीडिया परवानगी दिली आहे का ते तपासा.\n2) कोटसाठी मजकूर रिकामा नाही याची खात्री करा.\n3) लहान फाइलने प्रयत्न करा.\n4) पुनरावलोकन पूर्ण झाल्यावरच पोस्टर श्रेणीमध्ये दिसेल.',
          gujarati: '1) ઇમેજ અપલોડ માટે મીડિયા પરવાનગી ચકાસો.\n2) લખાણ ખાલી નથી તેની ખાતરી કરો.\n3) નાની ફાઇલ સાથે પ્રયાસ કરો.\n4) સમીક્ષા પછી જ પોસ્ટર એપ્લિકેશનમાં દેખાશે.',
          bengali: '1) ছবি আপলোডের জন্য মিডিয়ার অনুমতি পরীক্ষা করুন।\n2) উদ্ধৃতিটির টেক্সট খালি নেই তা নিশ্চিত করুন।\n3) ছোট ফাইল দিয়ে চেষ্টা করুন।\n4) পর্যালোচনার পরেই পোস্টারটি অ্যাপে দেখা যাবে।',
          punjabi: '1) ਚਿੱਤਰ ਅੱਪਲੋਡ ਲਈ ਮੀਡੀਆ ਇਜਾਜ਼ਤ ਦੀ ਜਾਂਚ ਕਰੋ।\n2) ਕੋਟ ਲਈ ਟੈਕਸਟ ਖਾਲੀ ਨਾ ਹੋਵੇ।\n3) ਛੋਟੀ ਫਾਈਲ ਨਾਲ ਕੋਸ਼ਿਸ਼ ਕਰੋ।\n4) ਸਮੀਖਿਆ ਤੋਂ ਬਾਅਦ ਹੀ ਪੋਸਟਰ ਐਪ ਵਿੱਚ ਦਿਖਾਈ ਦੇਵੇਗਾ।',
          odia: '1) ଫଟୋ ଅପଲୋଡ୍ ପାଇଁ ମିଡିଆ ଅନୁମତି ଯାଞ୍ଚ କରନ୍ତୁ।\n2) ଲେଖା ଖାଲି ନାହିଁ ତାହା ନିଶ୍ଚିତ କରନ୍ତୁ।\n3) ଛୋଟ ଫାଇଲ୍ ସହିତ ଚେଷ୍ଟା କରନ୍ତୁ।\n4) ସମୀକ୍ଷା ପରେ ହିଁ ପୋଷ୍ଟର ଦେଖାଯିବ।',
          assamese: '1) ফটো আপলোডৰ বাবে মিডিয়া অনুমতি পৰীক্ষা কৰক।\n2) পাঠ খালী নহয় বুলি নিশ্চিত কৰক।\n3) সৰু ফাইল ব্যৱহাৰ কৰক।\n4) পৰ্যালোচনাৰ পিছতহে পোষ্টাৰখন দেখুওৱা হ’ব।',
          konkani: '1) फोटो अपलोड खातीर मीडिया परवानगी दिल्या काय ना तें पळयात.\n2) कोट खातीर मजकूर रितो ना हाची खात्री करात.\n3) ल्हान फायली सयत यत्न करात.\n4) तपासून जाल्या उपरांतच पोस्टर दिसतलो.',
          nepali: '1) फोटो अपलोडका लागि मिडिया अनुमति जाँच गर्नुहोस्।\n2) कोटको लागि पाठ खाली छैन भनी सुनिश्चित गर्नुहोस्।\n3) सानो फाइल प्रयोग गर्नुहोस्।\n4) समीक्षा पूरा भएपछि मात्र पोस्टर देखिनेछ।',
          meitei: '1) ফোতো অপলোদকীদমক মেদিয়া পার্মিসন য়েংবীয়ু।\n2) কোত অদু হাংদনা লৈব্রা য়েংবীয়ু।\n3) অপীকপা ফাইলেগা হোৎনবীয়ু।\n4) রিভ্যু তৌরবা মতুংদা পোস্তর উদোক্কনি।',
          mizo: '1) Image upload tan media permission en rawh.\n2) Quote upload tan thu a awm ngei em tih en rawh.\n3) File te zawk hmang la.\n4) En chian a nih hnuah chauh poster a lang ang.',
          kashmiri: '1) فوٹوٗ اَپلوڈ خٲطِر مِیٖڈیا اِجازت کٔرِو چیک۔\n2) کوٹ خٲطِر ٹؠکسٹ خٲلی مَہ آسِو۔\n3) لۄکٕٹ فٲیل کٔرِو کوشِش۔\n4) ریویو پتہٕ ظٲہِر گژھِ پۄسٹر۔',
          ladakhi: '1) འདྲ་པར་ཡར་འཇུག་ལ་བརྒྱུད་ལམ་ཆོག་མཆན་ལྟོས།\n2) ལུང་འདྲེན་ཡི་གེ་སྟོང་པ་མེད་པ་གཏན་འཁེལ་བྱོས།\n3) ཡིག་ཆ་ཆུང་བའི་ཐོག་ནས་འབད་བརྩོན་གྱིས།\n4) བསྐྱར་ཞིབ་བྱས་རྗེས་པོསྚར་ཐོན་ཡོང་།',
        ),
      ),
      _HelpFaqItem(
        question: s.localized(
          telugu: 'పోస్టర్ సేవ్ లేదా ఎగుమతి విఫలమైతే?',
          english: 'What if save or export fails?',
          hindi: 'यदि पोस्टर सेव या एक्सपोर्ट विफल हो जाए तो?',
          tamil: 'போஸ்டரை சேமிக்க அல்லது ஏற்றுமதி செய்ய முடியாவிட்டால்?',
          kannada: 'ಪೋಸ್ಟರ್ ಸೇವ್ ಅಥವಾ ಎಕ್ಸ್‌ಪೋರ್ಟ್ ವಿಫಲವಾದರೆ?',
          malayalam: 'പോസ്റ്റർ സേവ് അല്ലെങ്കിൽ എക്സ്പോർട്ട് പരാജയപ്പെട്ടാൽ?',
          marathi: 'पोस्टर सेव्ह किंवा एक्सपोर्ट अयशस्वी झाल्यास?',
          gujarati: 'જો પોસ્ટર સેવ અથવા એક્સપોર્ટ નિષ્ફળ જાય તો?',
          bengali: 'পোস্টার সংরক্ষণ বা এক্সপোর্ট ব্যর্থ হলে কী করবেন?',
          punjabi: 'ਜੇ ਪੋਸਟਰ ਸੇਵ ਜਾਂ ਐਕਸਪੋਰਟ ਅਸਫ਼ਲ ਰਹੇ ਤਾਂ?',
          odia: 'ପୋଷ୍ଟର ସେଭ୍ କିମ୍ବା ଏକ୍ସପୋର୍ଟ ବିଫଳ ହେଲେ?',
          assamese: 'পোষ্টাৰ সংৰক্ষণ বা এক্সপ’ৰ্ট ব্যৰ্থ হ’লে?',
          konkani: 'पोस्टर जतन वा एक्सपोर्ट जालें ना जाल्यार?',
          nepali: 'पोस्टर बचत वा निर्यात असफल भएमा?',
          meitei: 'পোস্তর সেভ নত্রগা এক্সপোর্ত তৌবা য়াদরবদি?',
          mizo: 'Save emaw export theih loh chuan?',
          kashmiri: 'اگر پۄسٹر سیو یا اؠکسپورٹ گۆم نہٕ؟',
          ladakhi: 'པོསྚར་ཉར་ཚགས་སམ་ཕྱིར་འདྲེན་མ་ཐུབ་ན།',
        ),
        answer: s.localized(
          telugu: '1) ఫోన్‌లో ఖాళీ స్టోరేజ్ ఉందో చూడండి.\n2) సేవ్ లేదా ఎగుమతి జరుగుతున్న సమయంలో యాప్‌ను వెనుకకు పంపకండి.\n3) మరోసారి ప్రయత్నించండి.\n4) సమస్య అలాగే ఉంటే స్క్రీన్‌షాట్‌తో సపోర్ట్‌కు మెయిల్ పంపండి.',
          english: '1) Make sure the device has enough free storage.\n2) Keep the app in the foreground while exporting.\n3) Try again once.\n4) If the issue continues, email support with a screenshot.',
          hindi: '1) सुनिश्चित करें कि डिवाइस में पर्याप्त खाली स्टोरेज है।\n2) एक्सपोर्ट के दौरान ऐप को बैकग्राउंड में न भेजें।\n3) एक बार फिर प्रयास करें।\n4) समस्या बनी रहने पर स्क्रीनशॉट के साथ सपोर्ट को ईमेल करें।',
          tamil: '1) சாதனத்தில் போதிய சேமிப்பக இடம் உள்ளதா எனப் பார்க்கவும்.\n2) ஏற்றுமதியின் போது செயலியைப் பின்னணியில் அனுப்ப வேண்டாம்.\n3) மீண்டும் முயற்சிக்கவும்.\n4) சிக்கல் தொடர்ந்தால் ஆதரவுக்கு மின்னஞ்சல் அனுப்பவும்.',
          kannada: '1) ಸಾಧನದಲ್ಲಿ ಸಾಕಷ್ಟು ಉಚಿತ ಸಂಗ್ರಹಣೆ ಇದೆಯೇ ನೋಡಿ.\n2) ಎಕ್ಸ್‌ಪೋರ್ಟ್ ಸಮಯದಲ್ಲಿ ಆಪ್ ಹಿನ್ನೆಲೆಗೆ ಕಳುಹಿಸಬೇಡಿ.\n3) ಮತ್ತೊಮ್ಮೆ ಪ್ರಯತ್ನಿಸಿ.\n4) ಸಮಸ್ಯೆ ಮುಂದುವರಿದರೆ ಬೆಂಬಲಕ್ಕೆ ಇಮೇಲ್ ಮಾಡಿ.',
          malayalam: '1) ഉപകരണത്തിൽ ആവശ്യത്തിന് സംഭരണസ്ഥലം ഉണ്ടെന്ന് ഉറപ്പാക്കുക.\n2) എക്സ്പോർട്ടിനിടയിൽ ആപ്പ് പശ്ചാത്തലത്തിലേക്ക് വിടരുത്.\n3) വീണ്ടും ശ്രമിക്കുക.\n4) പ്രശ്നം തുടരുകയാണെങ്കിൽ പിന്തുണയ്ക്ക് ഇമെയിൽ ചെയ്യുക.',
          marathi: '1) डिव्हाइसवर पुरेशी जागा उपलब्ध असल्याची खात्री करा.\n2) एक्सपोर्ट करताना अ‍ॅप बॅकग्राउंडमध्ये पाठवू नका.\n3) पुन्हा एकदा प्रयत्न करा.\n4) समस्या कायम राहिल्यास स्क्रीनशॉटसह सपोर्टला ईमेल करा.',
          gujarati: '1) ખાતરી કરો કે ડિવાઇસમાં પૂરતો સ્ટોરેજ છે.\n2) એક્સપોર્ટ દરમિયાન એપ્લિકેશનને બેકગ્રાઉન્ડમાં ન મોકલો.\n3) ફરી પ્રયાસ કરો.\n4) સમસ્યા ચાલુ રહે તો સ્ક્રીનશોટ સાથે સપોર્ટને ઇમેઇલ કરો.',
          bengali: '1) ডিভাইসে পর্যাপ্ত ফাঁকা স্টোরেজ আছে কিনা নিশ্চিত করুন।\n2) এক্সপোর্টের সময় অ্যাপটিকে ব্যাকগ্রাউন্ডে পাঠাবেন না।\n3) আবার চেষ্টা করুন।\n4) সমস্যা অব্যাহত থাকলে স্ক্রিনশট সহ সাপোর্টে ইমেল করুন।',
          punjabi: '1) ਜਾਂਚ ਕਰੋ ਕਿ ਡਿਵਾਈਸ ਵਿੱਚ ਲੋੜੀਂਦੀ ਸਟੋਰੇਜ ਹੈ।\n2) ਐਕਸਪੋਰਟ ਦੇ ਸਮੇਂ ਐਪ ਨੂੰ ਬੈਕਗ੍ਰਾਊਂਡ ਵਿੱਚ ਨਾ ਭੇਜੋ।\n3) ਦੁਬਾਰਾ ਕੋਸ਼ਿਸ਼ ਕਰੋ।\n4) ਜੇਕਰ ਸਮੱਸਿਆ ਬਣੀ ਰਹਿੰਦੀ ਹੈ ਤਾਂ ਸਕ੍ਰੀਨਸ਼ੌਟ ਨਾਲ ਸਹਾਇਤਾ ਨੂੰ ਈਮੇਲ ਕਰੋ।',
          odia: '1) ଡିଭାଇସରେ ଯଥେଷ୍ଟ ଷ୍ଟୋରେଜ୍ ଅଛି କି ନାହିଁ ଯାଞ୍ଚ କରନ୍ତୁ।\n2) ଏକ୍ସପୋର୍ଟ ସମୟରେ ଆପ୍ ବନ୍ଦ କରନ୍ତୁ ନାହିଁ।\n3) ପୁନର୍ବାର ଚେଷ୍ଟା କରନ୍ତୁ।\n4) ସମସ୍ୟା ରହିଲେ ସ୍କ୍ରିନସଟ୍ ସହିତ ସହାୟତାକୁ ଇମେଲ୍ କରନ୍ତୁ।',
          assamese: '1) ডিভাইচত পৰ্যাপ্ত খালী ষ্ট’ৰেজ আছে নে নাই চাওক।\n2) এক্সপ’ৰ্ট হোৱাৰ সময়ত এপটো বন্ধ নকৰিব।\n3) পুনৰ চেষ্টা কৰক।\n4) সমস্যা থাকিলে স্ক্ৰীণশ্বটসহ সহায়তালৈ ইমেইল কৰক।',
          konkani: '1) डिव्हायसाचेर पुरो इतली सुवात आसा काय ना तें पळयात.\n2) एक्सपोर्ट चालू आसताना अ‍ॅप बंद करूं नाकात.\n3) परतून यत्न करात.\n4) अडचण तशीच उरल्यार स्क्रीनशॉट सयत सपोर्टाक ईमेल करात.',
          nepali: '1) उपकरणमा पर्याप्त खाली भण्डारण छ भनी सुनिश्चित गर्नुहोस्।\n2) निर्यात गर्दा एपलाई पृष्ठभूमिमा नपठाउनुहोस्।\n3) पुन: प्रयास गर्नुहोस्।\n4) समस्या जारी रहेमा स्क्रिनसट सहित समर्थनलाई इमेल गर्नुहोस्।',
          meitei: '1) দিভাইসতা তোরেজ অহেনবা লৈব্রা য়েংবীয়ু।\n2) এক্সপোর্ত তৌরিঙৈদা এপ থাদোক্পা তৌগনু।\n3) অমুক হোৎনবীয়ু।\n4) খুদোংচাদবা লৈরবদি স্ক্রিনসোত্কা লোয়ননা সপোর্ত্তা ইমেল তৌবীয়ু।',
          mizo: '1) Phone-ah hmun awl a tawk em tih en rawh.\n2) Export laiin app khar suh.\n3) Han ti tha leh rawh.\n4) A la theih loh cheu chuan support lamah screenshot nen email rawh.',
          kashmiri: '1) فونس مَنٛز جایہِ آسٕنۍ ضروٗری۔\n2) اؠکسپورٹ وَقٕت ایپ مَہ کٔریو بَند۔\n3) دُبارٕ کٔریو کوشِش۔\n4) سکرین شاٹ سٕتۍ کٔریو سَپورٹَس ای میل।',
          ladakhi: '1) ཡོ་བྱད་དུ་གནས་སྟོང་འདང་ངེས་ཡོད་མེད་ལྟོས།\n2) ཕྱིར་འདྲེན་སྐབས་ཉེར་སྤྱོད་རྒྱབ་ལྗོངས་སུ་མ་གཏོང་།\n3) ཡང་བསྐྱར་འབད་བརྩོན་གྱིས།\n4) དཀའ་ངལ་ཡོད་ན་འདྲ་པར་དང་མཉམ་དུ་རོགས་རམ་ལ་གློག་འཕྲིན་ཐོངས།',
        ),
      ),
      _HelpFaqItem(
        question: s.localized(
          telugu: 'సబ్‌స్క్రిప్షన్ గురించి సందేహం ఉంటే?',
          english: 'What if I have subscription-related doubts?',
          hindi: 'यदि सदस्यता संबंधी कोई संदेह हो तो?',
          tamil: 'சந்தா தொடர்பான சந்தேகங்கள் இருந்தால்?',
          kannada: 'ಚಂದಾದಾರಿಕೆ ಕುರಿತು ಸಂದೇಹವಿದ್ದರೆ?',
          malayalam: 'സബ്‌സ്‌ക്രിപ്ഷനെക്കുറിച്ച് സംശയമുണ്ടെങ്കിൽ?',
          marathi: 'सदस्यतेबद्दल काही शंका असल्यास?',
          gujarati: 'જો સબ્સ્ક્રિપ્શન સંબંધિત પ્રશ્નો હોય તો?',
          bengali: 'সাবস্ক্রিপশন সংক্রান্ত প্রশ্ন থাকলে কী করবেন?',
          punjabi: 'ਜੇ ਗਾਹਕੀ ਸੰਬੰਧੀ ਕੋਈ ਸ਼ੰਕਾ ਹੋਵੇ ਤਾਂ?',
          odia: 'ସବସ୍କ୍ରିପସନ୍ ସମ୍ବନ୍ଧୀୟ ପ୍ରଶ୍ନ ଥିଲେ?',
          assamese: 'চাবস্ক্ৰিপচন সম্পৰ্কে কোনো সন্দেহ থাকিলে?',
          konkani: 'सदस्यते विशीं दुबाव आसल्यार?',
          nepali: 'सदस्यता सम्बन्धी कुनै प्रश्न भएमा?',
          meitei: 'সবস্ক্রিপস্নগী মতাংদা ৱাহং লৈরবদি?',
          mizo: 'Subscription chungchangah zawhna i neih chuan?',
          kashmiri: 'اگر سَبسکِرِپشن مُتعلِق شَک آسِو؟',
          ladakhi: 'མངགས་ཉོའི་སྐོར་ལ་དོགས་པ་ཡོད་ན།',
        ),
        answer: s.localized(
          telugu: 'ట్రయల్ ప్లాన్ ${SubscriptionPlanConfig.trialDays} రోజులకు ${SubscriptionPlanConfig.trialPriceDisplay}. ${SubscriptionPlanConfig.trialDays} రోజుల లోపు క్యాన్సిల్ చేయకపోతే నెలకు ${SubscriptionPlanConfig.monthlyPriceDisplay} ఆటో రిన్యువల్ ఉంటుంది. ఈ ప్లాన్ పోస్టర్ క్రియేషన్ మరియు ఎగుమతులకు ఉపయోగపడుతుంది.',
          english: 'The trial plan is ${SubscriptionPlanConfig.trialPriceDisplay} for ${SubscriptionPlanConfig.trialDays} days. If not cancelled within ${SubscriptionPlanConfig.trialDays} days, the subscription auto-renews at ${SubscriptionPlanConfig.monthlyPriceDisplay} per month. The plan supports poster creation and exports.',
          hindi: 'ट्रायल प्लान ${SubscriptionPlanConfig.trialDays} दिनों के लिए ${SubscriptionPlanConfig.trialPriceDisplay} है। यदि ${SubscriptionPlanConfig.trialDays} दिनों के भीतर रद्द नहीं किया जाता है, तो सदस्यता प्रति माह ${SubscriptionPlanConfig.monthlyPriceDisplay} पर स्वतः नवीनीकृत हो जाती है।',
          tamil: 'சோதனைத் திட்டம் ${SubscriptionPlanConfig.trialDays} நாட்களுக்கு ${SubscriptionPlanConfig.trialPriceDisplay}. ${SubscriptionPlanConfig.trialDays} நாட்களுக்குள் ரத்து செய்யப்படாவிட்டால், சந்தா மாதத்திற்கு ${SubscriptionPlanConfig.monthlyPriceDisplay} என தானாகப் புதுப்பிக்கப்படும்.',
          kannada: 'ಪ್ರಾಯೋಗಿಕ ಯೋಜನೆಯು ${SubscriptionPlanConfig.trialDays} ದಿನಗಳಿಗೆ ${SubscriptionPlanConfig.trialPriceDisplay}. ${SubscriptionPlanConfig.trialDays} ದಿನಗಳೊಳಗೆ ರದ್ದುಗೊಳಿಸದಿದ್ದರೆ, ಚಂದಾದಾರಿಕೆಯು ತಿಂಗಳಿಗೆ ${SubscriptionPlanConfig.monthlyPriceDisplay} ನಲ್ಲಿ ಸ್ವಯಂ ನವೀಕರಣಗೊಳ್ಳುತ್ತದೆ.',
          malayalam: 'ട്രയൽ പ്ലാൻ ${SubscriptionPlanConfig.trialDays} ദിവസത്തേക്ക് ${SubscriptionPlanConfig.trialPriceDisplay} ആണ്. ${SubscriptionPlanConfig.trialDays} ദിവസത്തിനകം റദ്ദാക്കിയില്ലെങ്കിൽ, സബ്‌സ്‌ക്രിപ്ഷൻ പ്രതിമാസം ${SubscriptionPlanConfig.monthlyPriceDisplay} നിരക്കിൽ സ്വയമേവ പുതുക്കും.',
          marathi: 'ट्रायल प्लॅन ${SubscriptionPlanConfig.trialDays} दिवसांसाठी ${SubscriptionPlanConfig.trialPriceDisplay} आहे. ${SubscriptionPlanConfig.trialDays} दिवसांच्या आत रद्द न केल्यास, सदस्यता दरमहा ${SubscriptionPlanConfig.monthlyPriceDisplay} ने आपोआप नूतनीकरण होते.',
          gujarati: 'ટ્રાયલ પ્લાન ${SubscriptionPlanConfig.trialDays} દિવસ માટે ${SubscriptionPlanConfig.trialPriceDisplay} છે. જો ${SubscriptionPlanConfig.trialDays} દિવસમાં રદ કરવામાં ન આવે, તો સબ્સ્ક્રિપ્શન દર મહિને ${SubscriptionPlanConfig.monthlyPriceDisplay} પર આપમેળે રિન્યૂ થાય છે.',
          bengali: 'ট্রায়াল প্ল্যান ${SubscriptionPlanConfig.trialDays} দিনের জন্য ${SubscriptionPlanConfig.trialPriceDisplay}। ${SubscriptionPlanConfig.trialDays} দিনের মধ্যে বাতিল না হলে, সাবস্ক্রিপশনটি প্রতি মাসে ${SubscriptionPlanConfig.monthlyPriceDisplay} হারে স্বয়ংক্রিয়ভাবে পুনর্নবীকরণ হবে।',
          punjabi: 'ਟਰਾਇਲ ਪਲਾਨ ${SubscriptionPlanConfig.trialDays} ਦਿਨਾਂ ਲਈ ${SubscriptionPlanConfig.trialPriceDisplay} ਹੈ। ਜੇਕਰ ${SubscriptionPlanConfig.trialDays} ਦਿਨਾਂ ਦੇ ਅੰਦਰ ਰੱਦ ਨਹੀਂ ਕੀਤਾ ਜਾਂਦਾ, ਤਾਂ ਗਾਹਕੀ ਪ੍ਰਤੀ ਮਹੀਨਾ ${SubscriptionPlanConfig.monthlyPriceDisplay} ਤੇ ਸਵੈ-ਨਵੀਨੀਕਰਨ ਹੁੰਦੀ ਹੈ।',
          odia: 'ଟ୍ରାୟଲ୍ ପ୍ଲାନ୍ ${SubscriptionPlanConfig.trialDays} ଦିନ ପାଇଁ ${SubscriptionPlanConfig.trialPriceDisplay}। ${SubscriptionPlanConfig.trialDays} ଦିନ ମଧ୍ୟରେ ବାତିଲ୍ ନହେଲେ, ସବସ୍କ୍ରିପସନ୍ ପ୍ରତି ମାସରେ ${SubscriptionPlanConfig.monthlyPriceDisplay} ରେ ସ୍ୱୟଂଚାଳିତ ଭାବରେ ନବୀକରଣ ହୋଇଥାଏ।',
          assamese: 'ট্ৰায়েল প্লেন ${SubscriptionPlanConfig.trialDays} দিনৰ বাবে ${SubscriptionPlanConfig.trialPriceDisplay}। ${SubscriptionPlanConfig.trialDays} দিনৰ ভিতৰত বাতিল নকৰিলে, মাহেকীয়া ${SubscriptionPlanConfig.monthlyPriceDisplay} হিচাপত স্বয়ংক্ৰিয়ভাৱে নবীকৰণ হয়।',
          konkani: 'ट्रायल प्लॅन ${SubscriptionPlanConfig.trialDays} दिसां खातीर ${SubscriptionPlanConfig.trialPriceDisplay} आसा. ${SubscriptionPlanConfig.trialDays} दिसां भितर रद्द न केल्यार, सदस्यता दर म्हयन्याक ${SubscriptionPlanConfig.monthlyPriceDisplay} दराने आपोआप नूतनीकरण जाता.',
          nepali: 'परीक्षण योजना ${SubscriptionPlanConfig.trialDays} दिनका लागि ${SubscriptionPlanConfig.trialPriceDisplay} हो। यदि ${SubscriptionPlanConfig.trialDays} दिनभित्र रद्द नगरिएमा, सदस्यता प्रति महिना ${SubscriptionPlanConfig.monthlyPriceDisplay} मा स्वतः नवीकरण हुन्छ।',
          meitei: 'ত্রায়েল প্লান অসিনা নুমিৎ ${SubscriptionPlanConfig.trialDays} গীদমক ${SubscriptionPlanConfig.trialPriceDisplay} নি। নুমিৎ ${SubscriptionPlanConfig.trialDays} গী মনুংদা কেন্সেল তৌদ্রবদি থা খুদিংগী ${SubscriptionPlanConfig.monthlyPriceDisplay} দা ওতো রিন্যু ওইগনি।',
          mizo: 'Trial plan hi ni ${SubscriptionPlanConfig.trialDays} chhung atan ${SubscriptionPlanConfig.trialPriceDisplay} a ni. Ni ${SubscriptionPlanConfig.trialDays} chhung a cancel loh chuan, thlatin ${SubscriptionPlanConfig.monthlyPriceDisplay} in a in renew ang.',
          kashmiri: 'ٹرائل پلان چھُ ${SubscriptionPlanConfig.trialDays} دۄہَن خٲطِر ${SubscriptionPlanConfig.trialPriceDisplay}۔ اگر ${SubscriptionPlanConfig.trialDays} دۄہَن مَنٛز مَنسوٗخ نہٕ کَرنہٕ آو، سَبسکِرِپشن گژھِ پریتھ رؠتہٕ ${SubscriptionPlanConfig.monthlyPriceDisplay} سٕتۍ آٹو رِنیوٗ۔',
          ladakhi: 'ཉམས་ཞིབ་འཆར་གཞི་ནི་ཉིན་ ${SubscriptionPlanConfig.trialDays} ལ་ ${SubscriptionPlanConfig.trialPriceDisplay} ཡིན། ཉིན་ ${SubscriptionPlanConfig.trialDays} ནང་མ་བསུབས་ན་ཟླ་རེར་ ${SubscriptionPlanConfig.monthlyPriceDisplay} རང་བཞིན་གྱིས་གསར་བཟོ་བྱེད།',
        ),
      ),
      _HelpFaqItem(
        question: s.localized(
          telugu: 'యాప్ స్లోగా ఉంటే లేదా వింతగా ప్రవర్తిస్తే?',
          english: 'What if the app is slow or behaving unexpectedly?',
          hindi: 'यदि ऐप धीमा हो या ठीक से काम न करे तो?',
          tamil: 'செயலி மெதுவாக இருந்தால் அல்லது சரியாக இயங்காவிட்டால்?',
          kannada: 'ಆಪ್ ನಿಧಾನವಾಗಿದ್ದರೆ ಅಥವಾ ಅಸಹಜವಾಗಿ ವರ್ತಿಸಿದರೆ?',
          malayalam: 'ആപ്പ് മന്ദഗതിയിലാവുകയോ ശരിയായി പ്രവർത്തിക്കാതിരിക്കുകയോ ചെയ്താൽ?',
          marathi: 'अ‍ॅप हळू चालत असल्यास किंवा अनपेक्षितपणे वागत असल्यास?',
          gujarati: 'જો એપ્લિકેશન ધીમી હોય અથવા અસામાન્ય રીતે કામ કરતી હોય તો?',
          bengali: 'অ্যাপটি ধীরগতির হলে বা অপ্রত্যাশিত আচরণ করলে কী করবেন?',
          punjabi: 'ਜੇ ਐਪ ਹੌਲੀ ਹੋਵੇ ਜਾਂ ਅਸਧਾਰਨ ਵਿਵਹਾਰ ਕਰੇ ਤਾਂ?',
          odia: 'ଆପ୍ ଧୀର ହେଲେ କିମ୍ବା ଠିକ୍ ଭାବେ କାମ ନକଲେ?',
          assamese: 'এপটো লেহেমীয়া হ’লে বা অস্বাভাৱিক আচৰণ কৰিলে?',
          konkani: 'अ‍ॅप सवकास चल्लां वा विचित्र वागता जाल्यार?',
          nepali: 'एप ढिलो भएमा वा अनपेक्षित रूपमा व्यवहार गरेमा?',
          meitei: 'এপ তপ্না চৎপা নত্রগা অচুম্বা মতৌদা চৎত্রবদি?',
          mizo: 'App a muan a buai deuh chuan?',
          kashmiri: 'اگر ایپ سُلو چَلِہ یا خَراب کٲم کٔرِ؟',
          ladakhi: 'ཉེར་སྤྱོད་དལ་པོའམ་འཁྲུལ་ནས་སོང་ན།',
        ),
        answer: s.localized(
          telugu: '1) యాప్‌ను పూర్తిగా మూసి మళ్లీ తెరవండి.\n2) ఫోన్‌ను రీస్టార్ట్ చేయండి.\n3) వెనుక భాగంలో నడుస్తున్న పెద్ద apps ను మూసివేయండి.\n4) సమస్య ఏ దశలో వస్తుందో సపోర్ట్‌కు పంపండి.',
          english: '1) Fully close and reopen the app.\n2) Restart the device.\n3) Close heavy background apps.\n4) Send the exact steps of the issue to support.',
          hindi: '1) ऐप को पूरी तरह बंद करके फिर से खोलें।\n2) डिवाइस को रीस्टार्ट करें।\n3) बैकग्राउंड में चल रहे भारी ऐप्स बंद करें।\n4) समस्या के सटीक चरण सपोर्ट को भेजें।',
          tamil: '1) செயலியை முழுமையாக மூடி மீண்டும் திறக்கவும்.\n2) சாதனத்தை மறுதொடக்கம் செய்யவும்.\n3) பின்னணி செயலிகளை மூடவும்.\n4) சிக்கலை ஆதரவுக்கு அனுப்பவும்.',
          kannada: '1) ಆಪ್ ಅನ್ನು ಸಂಪೂರ್ಣವಾಗಿ ಮುಚ್ಚಿ ಮತ್ತೆ ತೆರೆಯಿರಿ.\n2) ಸಾಧನವನ್ನು ಮರುಪ್ರಾರಂಭಿಸಿ.\n3) ಹಿನ್ನೆಲೆ ಆಪ್‌ಗಳನ್ನು ಮುಚ್ಚಿ.\n4) ಸಮಸ್ಯೆಯನ್ನು ಬೆಂಬಲಕ್ಕೆ ಕಳುಹಿಸಿ.',
          malayalam: '1) ആപ്പ് പൂർണ്ണമായി അടച്ച് വീണ്ടും തുറക്കുക.\n2) ഉപകരണം പുനരാരംഭിക്കുക.\n3) പശ്ചാത്തല ആപ്പുകൾ അടയ്ക്കുക.\n4) പ്രശ്നത്തിന്റെ വിവരങ്ങൾ പിന്തുണയിലേക്ക് അയയ്ക്കുക.',
          marathi: '1) अ‍ॅप पूर्णपणे बंद करा आणि पुन्हा उघडा.\n2) डिव्हाइस रीस्टार्ट करा.\n3) बॅकग्राउंड अ‍ॅप्स बंद करा.\n4) समस्येचे तपशील सपोर्टला पाठवा.',
          gujarati: '1) એપ્લિકેશનને સંપૂર્ણપણે બંધ કરો અને ફરી ખોલો.\n2) ડિવાઇસ પુનઃપ્રારંભ કરો.\n3) બેકગ્રાઉન્ડ એપ્સ બંધ કરો.\n4) સમસ્યાના ચોક્કસ પગલાં સપોર્ટને મોકલો.',
          bengali: '1) অ্যাপটি সম্পূর্ণরূপে বন্ধ করে আবার খুলুন।\n2) ডিভাইস রিস্টার্ট করুন।\n3) ব্যাকগ্রাউন্ড অ্যাপস বন্ধ করুন।\n4) সমস্যার বিবরণ সাপোর্টে পাঠান।',
          punjabi: '1) ਐਪ ਨੂੰ ਪੂਰੀ ਤਰ੍ਹਾਂ ਬੰਦ ਕਰਕੇ ਦੁਬਾਰਾ ਖੋਲ੍ਹੋ।\n2) ਡਿਵਾਈਸ ਨੂੰ ਰੀਸਟਾਰਟ ਕਰੋ।\n3) ਬੈਕਗ੍ਰਾਊਂਡ ਐਪਸ ਬੰਦ ਕਰੋ।\n4) ਸਮੱਸਿਆ ਦੇ ਵੇਰਵੇ ਸਹਾਇਤਾ ਨੂੰ ਭੇਜੋ।',
          odia: '1) ଆପ୍ ସମ୍ପୂର୍ଣ୍ଣ ବନ୍ଦ କରି ପୁଣି ଖୋଲନ୍ତୁ।\n2) ଡିଭାଇସ୍ ରିଷ୍ଟାର୍ଟ କରନ୍ତୁ।\n3) ବ୍ୟାକଗ୍ରାଉଣ୍ଡ୍ ଆପ୍ସ ବନ୍ଦ କରନ୍ତୁ।\n4) ସମସ୍ୟାର ବିବରଣୀ ସହାୟତାକୁ ପଠାନ୍ତୁ।',
          assamese: '1) এপটো সম্পূৰ্ণৰূপে বন্ধ কৰি পুনৰ খোলক।\n2) ডিভাইচ ৰিষ্ট্ৰাট কৰক।\n3) পৃষ্ঠভূমিৰ এপসমূহ বন্ধ কৰক।\n4) সমস্যাটো সহায়তালৈ প্ৰেৰণ কৰক।',
          konkani: '1) अ‍ॅप पुरायपणान बंद करून परतून उक्तें करात.\n2) डिव्हायस रिस्टार्ट करात.\n3) फाटभूंयेर चालू आशिल्लीं अ‍ॅप्स बंद करात.\n4) समस्येची म्हायती सपोर्टाक धाडात.',
          nepali: '1) एप पूर्ण रूपमा बन्द गरेर पुन: खोल्नुहोस्।\n2) उपकरण पुन: सुरु गर्नुहोस्।\n3) पृष्ठभूमि एपहरू बन्द गर्नुहोस्।\n4) समस्याको चरणहरू समर्थनलाई पठाउनुहोस्।',
          meitei: '1) এপ অসি লোইশিল্লগা অমুক হিংগৎহল্লু।\n2) দিভাইস অদু রীস্তার্ত তৌবীয়ু।\n3) বেকগ্রাউন্দ এপশিং থিংজিনবীয়ু।\n4) খুদোংচাদবা অদু সপোর্ত্তা থাবীয়ু।',
          mizo: '1) App khar la hawng tha leh rawh.\n2) Phone restart rawh.\n3) Background app dangte khar rawh.\n4) Buaina chu support lamah thawn rawh.',
          kashmiri: '1) ایپ کٔرِو پوٗرٕ بَند تہٕ پھِرِ کٔریو اۆپَن।\n2) فوٗن کٔریو ری سٹارٹ।\n3) بیکیَہ ایپس کٔریو بَند।\n4) مَسلہٕ کٔریو سَپورٹَس روانہٕ।',
          ladakhi: '1) ཉེར་སྤྱོད་ཡོངས་སུ་བརྒྱབ་ནས་ཡང་བསྐྱར་ཕྱེས།\n2) ཡོ་བྱད་བསྐྱར་སློང་གྱིས།\n3) རྒྱབ་ལྗོངས་ཉེར་སྤྱོད་རྣམས་སྒོས།\n4) དཀའ་ངལ་གྱི་གོ་རིམ་རོགས་རམ་ལ་ཐོངས།',
        ),
      ),
    ];
  }
}
