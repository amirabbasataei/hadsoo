import 'svg_icon.dart';

/// Icons from the design (24-unit viewBox unless noted).
abstract final class AppIcons {
  static const back = SvgIconData(['M4 12h15M13 6l6 6-6 6']);
  static const hint = SvgIconData([
    'M9 18h6M10 21h4M12 3a6 6 0 0 0-3.6 10.8c.7.6 1.1 1.3 1.1 2.2h5c0-.9.4-1.6 1.1-2.2A6 6 0 0 0 12 3z',
  ]);
  static const stats = SvgIconData(['M5 20v-8M12 20V5M19 20v-5']);
  static const settings = SvgIconData([
    'M10.1 5.3L10.4 2.7L13.6 2.7L13.9 5.3L15.4 5.9L17.4 4.3L19.7 6.6L18.1 8.6L18.7 10.1L21.3 10.4L21.3 13.6L18.7 13.9L18.1 15.4L19.7 17.4L17.4 19.7L15.4 18.1L13.9 18.7L13.6 21.3L10.4 21.3L10.1 18.7L8.6 18.1L6.6 19.7L4.3 17.4L5.9 15.4L5.3 13.9L2.7 13.6L2.7 10.4L5.3 10.1L5.9 8.6L4.3 6.6L6.6 4.3L8.6 5.9Z',
    'M8.8 12a3.2 3.2 0 1 0 6.4 0a3.2 3.2 0 1 0 -6.4 0Z',
  ]);
  static const backspace = SvgIconData([
    'M3 5h12l7 7-7 7H3a1 1 0 0 1-1-1V6a1 1 0 0 1 1-1z',
    'M8 9.5l5 5M13 9.5l-5 5',
  ]);
  static const next = SvgIconData(['M20 12H5M11 6l-6 6 6 6']);
  static const share = SvgIconData([
    'M12 15V3M7 8l5-5 5 5M5 14v5a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2v-5',
  ]);

  static const moon = SvgIconData([
    'M20 14.5A8.5 8.5 0 0 1 9.5 4a8.5 8.5 0 1 0 10.5 10.5z',
  ]);

  // 12-unit marks drawn on tiles and keys (a second cue besides color).
  static const check = SvgIconData(['M2.5 6.5l2.3 2.3L9.5 3.6'], viewBox: 12);
  static const ring = SvgIconData([
    'M2.8 6a3.2 3.2 0 1 0 6.4 0a3.2 3.2 0 1 0 -6.4 0Z',
  ], viewBox: 12);
  static const cross = SvgIconData(['M3 3l6 6M9 3l-6 6'], viewBox: 12);
}
