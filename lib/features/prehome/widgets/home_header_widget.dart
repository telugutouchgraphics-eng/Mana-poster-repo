// ignore_for_file: unused_element_parameter
part of '../screens/home_screen.dart';

class _HomeHeader extends StatelessWidget {
  const _HomeHeader({
    required this.onHeaderTap,
    required this.onProfileTap,
    this.onCreatePosterTap,
    required this.viewerPosterProfile,
    required this.searchController,
    required this.searchFocusNode,
    required this.onSearchChanged,
    required this.onSearchSubmitted,
    required this.compact,
  });

  final VoidCallback onHeaderTap;
  final VoidCallback onProfileTap;
  final VoidCallback? onCreatePosterTap;
  final PosterProfileData viewerPosterProfile;
  final TextEditingController searchController;
  final FocusNode searchFocusNode;
  final ValueChanged<String> onSearchChanged;
  final Future<void> Function() onSearchSubmitted;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final topInset = MediaQuery.of(context).padding.top;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        10,
        topInset + (compact ? 4 : 8),
        10,
        compact ? 5 : 9,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[
            Color(0xFFD81B60),
            Color(0xFFFF6F3C),
            Color(0xFFFFB703),
          ],
          stops: <double>[0.0, 0.58, 1.0],
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(16)),
      ),
      child: Row(
        children: <Widget>[
          Expanded(
            child: GestureDetector(
              behavior: HitTestBehavior.translucent,
              onTap: onHeaderTap,
              child: SizedBox(
                height: 36,
                child: TextField(
                  controller: searchController,
                  focusNode: searchFocusNode,
                  autofocus: false,
                  textInputAction: TextInputAction.search,
                  style: const TextStyle(
                    fontSize: 13.5,
                    height: 1.05,
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                  cursorColor: Colors.white,
                  onChanged: onSearchChanged,
                  onTapOutside: (_) => searchFocusNode.unfocus(),
                  onEditingComplete: () => unawaited(onSearchSubmitted()),
                  onSubmitted: (_) => unawaited(onSearchSubmitted()),
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: strings.searchTemplates,
                    hintStyle: TextStyle(
                      color: Colors.white.withValues(alpha: 0.78),
                      fontWeight: FontWeight.w700,
                    ),
                    prefixIcon: IconButton(
                      onPressed: () => unawaited(onSearchSubmitted()),
                      icon: Icon(
                        Icons.search_rounded,
                        size: 18,
                        color: Colors.white.withValues(alpha: 0.88),
                      ),
                      padding: EdgeInsets.zero,
                    ),
                    prefixIconConstraints: const BoxConstraints(
                      minWidth: 30,
                      minHeight: 30,
                    ),
                    fillColor: Colors.white.withValues(alpha: 0.16),
                    filled: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 2,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(18),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(width: 6),
          if (onCreatePosterTap != null) ...[
            Semantics(
              button: true,
              label: strings.localized(
                telugu: 'పోస్టర్ సృష్టించండి',
                english: 'Create Poster',
                hindi: 'पोस्टर बनाएं',
                tamil: 'சுவரொட்டி உருவாக்கவும்',
                kannada: 'ಪೋಸ್ಟರ್ ರಚಿಸಿ',
                malayalam: 'പോസ്റ്റർ സൃഷ്ടിക്കുക',
                marathi: 'पोस्टर बनवा',
                gujarati: 'પોસ્ટર બનાવો',
                bengali: 'পোস্টার তৈরি করুন',
                punjabi: 'ਪੋਸਟਰ ਬਣਾਓ',
                odia: 'ପୋଷ୍ଟର ତିଆରି କରନ୍ତୁ',
                assamese: 'পোষ্টাৰ সৃষ্টি কৰক',
                konkani: 'पोस्टर तयार करा',
                nepali: 'पोस्टर बनाउनुहोस्',
                meitei: 'পোস্তর শেম্মু',
                mizo: 'Poster Siam Rawh',
                kashmiri: 'پوسٹر بنایو',
                ladakhi: 'པོ་སི་ཊར་བཟོས།',
              ),
              child: Material(
                type: MaterialType.transparency,
                child: InkWell(
                  onTap: onCreatePosterTap,
                  borderRadius: BorderRadius.circular(18),
                  child: Container(
                    height: 36,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.22),
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.45),
                        width: 1,
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.08),
                          blurRadius: 4,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.add_rounded,
                          size: 19,
                          color: Colors.white,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          strings.localized(
                            telugu: 'క్రియేట్',
                            english: 'Create',
                            hindi: 'बनाएं',
                            tamil: 'உருவாக்கு',
                            kannada: 'ರಚಿಸಿ',
                            malayalam: 'സൃഷ്ടിക്കുക',
                            marathi: 'तयार करा',
                            gujarati: 'બનાવો',
                            bengali: 'তৈরি করুন',
                            punjabi: 'ਬਣਾਓ',
                            odia: 'ତିଆରି କରନ୍ତୁ',
                            assamese: 'সৃষ্টি কৰক',
                            konkani: 'तयार करा',
                            nepali: 'बनाउनुहोस्',
                            meitei: 'শেম্মু',
                            mizo: 'Siam',
                            kashmiri: 'بنائو',
                            ladakhi: 'བཟོས།',
                          ),
                          style: const TextStyle(
                            fontSize: 12.5,
                            height: 1.1,
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
          ],
          Semantics(
            button: true,
            label: strings.localized(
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
              meitei: 'Profile',
              mizo: 'Profile',
              kashmiri: 'پروفائل',
              ladakhi: 'Profile',
            ),
            child: Material(
              type: MaterialType.transparency,
              child: InkResponse(
                onTap: onProfileTap,
                radius: 22,
                containedInkWell: false,
                highlightShape: BoxShape.circle,
                child: SizedBox(
                  width: 44,
                  height: 44,
                  child: Center(
                    child: SizedBox(
                      width: 36,
                      height: 36,
                      child: _HeaderProfileAvatar(
                        viewerPosterProfile: viewerPosterProfile,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

