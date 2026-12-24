import 'package:flutter/widgets.dart';

import '../foundations/sports.dart';
import '../tokens/dabbler_dark_provisional.dart';
import '../tokens/dabbler_palette.dart';
import 'creation_cards.dart';

/// Where the class flow's two illustrations sit on each card
/// (`Creation.dc.html` class flow 2-7, KAN-1093).
///
/// The frames place the single-class and course illustrations by hand, per
/// card and per direction; [DabblerArtworkPlacement.offset] takes those
/// physical numbers. Each preset here is named after the frame that sets it:
///
/// | frame | single class | course |
/// |---|---|---|
/// | 2 Type | `left:-31; top:-6; width:396` | `left:-46` (AR `20`); `top:8; width:360` |
/// | 4 Schedule | `left:49; top:-8; width:314` | `left:40` (AR `56`); `top:-8; width:285` |
/// | 5 Spots and price | `left:33; top:-8; width:330` | `left:40` (AR `56`); `top:-8; width:240` |
/// | 6 Name, 7 Review | `left:33; top:-8; width:330` | `left:40` (AR `56`); `top:-8; width:300` |
abstract final class DabblerCreationArtwork {
  // Class flow 2 · Type.
  static const double _typeSingleLeft = -31;
  static const double _typeSingleTop = -6;
  static const double _typeSingleWidth = 396;
  static const double _typeCourseLeftLtr = -46;
  static const double _typeCourseLeftRtl = 20;
  static const double _typeCourseTop = 8;
  static const double _typeCourseWidth = 360;

  // Every later card sits its artwork `top:-8px`.
  static const double _cardTop = -8;

  // Class flow 4 · Schedule.
  static const double _scheduleSingleLeft = 49;
  static const double _scheduleSingleWidth = 314;
  static const double _scheduleCourseWidth = 285;

  // The course illustration's `left` on every card after the Type step.
  static const double _courseLeftLtr = 40;
  static const double _courseLeftRtl = 56;

  // Class flow 5-7, single class.
  static const double _singleLeft = 33;
  static const double _singleWidth = 330;

  // Class flow 5 and 6-7, course.
  static const double _priceCourseWidth = 240;
  static const double _summaryCourseWidth = 300;

  /// Class flow 2 · Type, the single-class card.
  static const DabblerArtworkPlacement typeSingle =
      DabblerArtworkPlacement.offset(
        left: _typeSingleLeft,
        top: _typeSingleTop,
        width: _typeSingleWidth,
      );

  /// Class flow 2 · Type, the course card, for [direction].
  static DabblerArtworkPlacement typeCourse(TextDirection direction) =>
      DabblerArtworkPlacement.offset(
        left: direction == TextDirection.rtl
            ? _typeCourseLeftRtl
            : _typeCourseLeftLtr,
        top: _typeCourseTop,
        width: _typeCourseWidth,
      );

  /// Class flow 4 · Schedule, for a single class or a [course].
  static DabblerArtworkPlacement schedule({
    required bool course,
    required TextDirection direction,
  }) => course
      ? _course(direction, _scheduleCourseWidth)
      : const DabblerArtworkPlacement.offset(
          left: _scheduleSingleLeft,
          top: _cardTop,
          width: _scheduleSingleWidth,
        );

  /// Class flow 5 · Spots and price, for a single class or a [course].
  static DabblerArtworkPlacement price({
    required bool course,
    required TextDirection direction,
  }) => course ? _course(direction, _priceCourseWidth) : _single;

  /// Class flow 6 · Name and 7 · Review, for a single class or a [course].
  static DabblerArtworkPlacement summary({
    required bool course,
    required TextDirection direction,
  }) => course ? _course(direction, _summaryCourseWidth) : _single;

  static const DabblerArtworkPlacement _single = DabblerArtworkPlacement.offset(
    left: _singleLeft,
    top: _cardTop,
    width: _singleWidth,
  );

  static DabblerArtworkPlacement _course(
    TextDirection direction,
    double width,
  ) => DabblerArtworkPlacement.offset(
    left: direction == TextDirection.rtl ? _courseLeftRtl : _courseLeftLtr,
    top: _cardTop,
    width: width,
  );
}

/// The ground under each sport photograph on step 0's sport cards
/// (`Creation.dc.html` step 0, KAN-1093): the colour the card shows while its
/// photograph loads. The design writes them as literals on each card
/// (`background:#2D5F9A` under `padel-main-background`, and so on); the
/// values live in the palette, named here by sport so the app never repeats a
/// hex value.
abstract final class DabblerSportGround {
  /// Football, `#2F7D3F`.
  static const Color football = DabblerPalette.sportGroundFootball;

  /// Padel, `#2D5F9A`.
  static const Color padel = DabblerPalette.sportGroundPadel;

  /// Tennis, `#5E8F2E`.
  static const Color tennis = DabblerPalette.sportGroundTennis;

  /// Cricket, `#C9862E`.
  static const Color cricket = DabblerPalette.sportGroundCricket;

  /// Running, `#C9473F`.
  static const Color running = DabblerPalette.sportGroundRunning;

  /// Cycling, `#2E8C88`.
  static const Color cycling = DabblerPalette.sportGroundCycling;

  /// Swimming, `#2E7FB8`.
  static const Color swimming = DabblerPalette.sportGroundSwimming;

  /// Gym, `#3A3A3A`.
  static const Color gym = DabblerProvisionalDark.tileInkSurface;

  /// Any sport the design draws no card for. The design has none; this is
  /// the gym card's neutral `#3A3A3A`.
  static const Color neutral = gym;

  /// The ground for [sport]; [neutral] for a sport the design does not draw,
  /// or for none.
  static Color of(DabblerSport? sport) => switch (sport) {
    DabblerSport.football => football,
    DabblerSport.padel => padel,
    DabblerSport.tennis => tennis,
    DabblerSport.cricket => cricket,
    DabblerSport.running => running,
    DabblerSport.cycling => cycling,
    DabblerSport.swimming => swimming,
    DabblerSport.gym => gym,
    _ => neutral,
  };
}
