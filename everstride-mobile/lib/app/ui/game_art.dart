import 'package:flutter/material.dart';

import '../theme/cozy_colors.dart';

/// Every picture in the redesign. Add `<fileName>.webp` to `lib/assets/art/`
/// and it replaces the fallback on the next build.
enum GameArt {
  logo('logo'),
  sceneSplash('scene_splash'),
  sceneOnboarding1('scene_onboarding_1'),
  sceneOnboarding2('scene_onboarding_2'),
  sceneOnboarding3('scene_onboarding_3'),
  sceneCamp('scene_camp'),
  sceneExploring('scene_exploring'),
  sceneResult('scene_result'),
  sceneCharacter('scene_character'),
  cardGreenwood('card_greenwood'),
  permissionLink('permission_link', Icons.monitor_heart_outlined),
  journalBook('journal_book', Icons.menu_book),
  avatar('avatar', Icons.person),
  navCamp('nav_camp', Icons.cabin),
  navAdventure('nav_adventure', Icons.terrain),
  navJournal('nav_journal', Icons.book),
  navCharacter('nav_character', Icons.face_3),
  icEnergy('ic_energy', Icons.bolt),
  icGold('ic_gold', Icons.monetization_on),
  icExp('ic_exp', Icons.auto_awesome),
  icSteps('ic_steps', Icons.directions_walk),
  icCompass('ic_compass', Icons.explore),
  icLeaf('ic_leaf', Icons.eco),
  icMountain('ic_mountain', Icons.terrain),
  supplyPotion('supply_potion', Icons.science),
  supplyPouch('supply_pouch', Icons.shopping_bag),
  supplyRiceball('supply_riceball', Icons.rice_bowl),
  frameCorner('frame_corner', Icons.filter_vintage),
  laurel('laurel', Icons.spa);

  const GameArt(this.fileName, [this.fallbackIcon]);

  final String fileName;

  /// Null for pictures that fall back to [fallbackPicture].
  final IconData? fallbackIcon;

  String get fallbackPicture => this == logo
      ? 'lib/assets/branding/splash-logo.png'
      : 'lib/assets/bg.png';

  String get assetPath => 'lib/assets/art/$fileName.webp';
}

/// Shows [art], or its fallback while the final file is missing. Decorative:
/// the widget around it provides any label a screen reader needs.
class ArtImage extends StatelessWidget {
  const ArtImage(
    this.art, {
    super.key,
    this.width,
    this.height,
    this.fit = BoxFit.contain,
    this.fallbackColor = CozyColors.primaryTop,
  });

  /// A square picture, for icons.
  const ArtImage.icon(
    this.art, {
    super.key,
    double size = 24,
    this.fallbackColor = CozyColors.primaryTop,
  }) : width = size,
       height = size,
       fit = BoxFit.contain;

  final GameArt art;
  final double? width;
  final double? height;
  final BoxFit fit;
  final Color fallbackColor;

  @override
  Widget build(BuildContext context) => Image.asset(
    art.assetPath,
    width: width,
    height: height,
    fit: fit,
    excludeFromSemantics: true,
    errorBuilder: (context, _, _) {
      final icon = art.fallbackIcon;
      if (icon == null) {
        return Image.asset(
          art.fallbackPicture,
          width: width,
          height: height,
          fit: fit,
          excludeFromSemantics: true,
        );
      }
      return SizedBox(
        width: width,
        height: height,
        child: FittedBox(child: Icon(icon, color: fallbackColor)),
      );
    },
  );
}
