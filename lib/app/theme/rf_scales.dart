abstract final class RfSpace {
  static const s4 = 4.0;
  static const s8 = 8.0;
  static const s12 = 12.0;
  static const s16 = 16.0;
  static const s20 = 20.0;
  static const s24 = 24.0;
  static const s32 = 32.0;
}

abstract final class RfRadius {
  static const xs = 4.0;
  static const sm = 8.0;
  static const md = 12.0;
  static const lg = 16.0;
  static const pill = 999.0;
}

abstract final class RfStroke {
  static const thin = 1.0;
  static const medium = 1.5;
  static const thick = 2.0;
}

abstract final class RfSize {
  static const minTarget = 48.0;
  // Tablet layout (UI-05). Two columns are measured inside the page padding.
  static const wideMinWidth = 840.0;
  static const tabletMinHeight = 480.0;
  static const pageMaxWidth = 720.0;
  static const twoColumnMaxWidth = 1080.0;
  static const twoColumnMinWidth = wideMinWidth - 2 * RfSpace.s16;
  static const buttonLg = 52.0;
  static const buttonMd = 44.0;
  static const stepperButton = 44.0;
  // Status icons inside a calendar cell (SCH-05).
  static const iconSm = 16.0;
  // Progress charts (PRG-01).
  static const lineChartHeight = 180.0;
  static const barChartHeight = 160.0;
  static const chartLineWidth = 3.0;
  static const chartBarWidth = 8.0;
  // Pose tiles (UI-01).
  static const poseSm = 40.0;
  static const poseMd = 56.0;
  static const poseLg = 72.0;
  static const poseXl = 160.0;
  static const bodyOutline = 200.0;
  static const progressBar = 4.0;
  static const logo = 44.0;
  // Muscle heat map figures (PRG-03).
  static const bodyFigureMaxHeight = 170.0;
}
