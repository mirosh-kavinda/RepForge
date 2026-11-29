import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../theme/rf_scales.dart';
import '../theme/rf_tokens.dart';

enum RfArtwork {
  squat,
  bench,
  deadlift,
  rdl,
  curl,
  press,
  pullup,
  row,
  lunge,
  legPress('leg_press'),
  fly,
  plank,
  stretch,
  run,
  dip,
  trophy,
  logo,
  heroWelcome('hero_welcome'),
  heroRest('hero_rest'),
  heroSignIn('hero_sign_in'),
  bodyOutline('body_outline');

  const RfArtwork([this._file]);

  final String? _file;

  String get asset => 'assets/illustrations/${_file ?? name}.svg';
}

// UI-01 AC1: the files use the dark token values as keys. Dark bg and onSolid
// are the same colour, so onSolid is keyed #0E0F13.
Color? artToken(RfColors c, int rgb) => switch (rgb) {
  0x0E0F12 => c.bg,
  0x0E0F13 => c.onSolid,
  0x1A1C22 => c.surface,
  0x2A2D35 => c.border,
  0xF4F5F7 => c.textPrimary,
  0xC9CED8 => c.textSecondary,
  0x8A93A6 => c.textMuted,
  0xFF6B2C => c.actionFill,
  0xFF8A55 => c.actionInk,
  0xC8F560 => c.successInk,
  0x20241A => c.successTint,
  0x13233A => c.restTint,
  0x5AA9FF => c.restFill,
  0x8CC4FF => c.restInk,
  _ => null,
};

@immutable
class _ArtColors extends ColorMapper {
  const _ArtColors(this.colors);

  final RfColors colors;

  @override
  Color substitute(String? id, String element, String attribute, Color color) =>
      artToken(
        colors,
        color.toARGB32() & 0xFFFFFF,
      )?.withValues(alpha: color.a) ??
      color;

  @override
  bool operator ==(Object other) =>
      other is _ArtColors && other.colors == colors;

  @override
  int get hashCode => colors.hashCode;
}

// Decorative: the text beside it says what it shows.
class RfArt extends StatelessWidget {
  const RfArt(this.art, {this.width, this.height, super.key});

  final RfArtwork art;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    art.asset,
    width: width,
    height: height,
    excludeFromSemantics: true,
    colorMapper: _ArtColors(RfColors.of(context)),
  );
}

// A pose on its rounded tile.
class RfPose extends StatelessWidget {
  const RfPose(this.art, {this.size = RfSize.poseMd, super.key});

  final RfArtwork art;
  final double size;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(RfRadius.md),
    child: ColoredBox(
      color: RfColors.of(context).bg,
      child: SizedBox.square(
        dimension: size,
        child: RfArt(art, width: size, height: size),
      ),
    ),
  );
}
