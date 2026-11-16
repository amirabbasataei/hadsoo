import 'dart:ui';

final _token = RegExp(r'[MmLlHhVvCcAaZz]|-?(?:\d+\.?\d*|\.\d+)');
final _cache = <String, Path>{};

/// Parses SVG path data (M L H V C A Z, absolute and relative). The design's
/// icons are SVG, so the same path strings are drawn as-is.
Path parseSvgPath(String data) => _cache.putIfAbsent(data, () => _parse(data));

Path _parse(String data) {
  final path = Path();
  final tokens = _token.allMatches(data).map((m) => m[0]!).toList();
  var i = 0;
  var cmd = '';
  double x = 0, y = 0, startX = 0, startY = 0;

  double num() => double.parse(tokens[i++]);
  bool isCmd(String t) => RegExp('[A-Za-z]').hasMatch(t);

  while (i < tokens.length) {
    if (isCmd(tokens[i])) cmd = tokens[i++];
    final rel = cmd == cmd.toLowerCase();
    switch (cmd.toUpperCase()) {
      case 'M':
        final nx = num() + (rel ? x : 0), ny = num() + (rel ? y : 0);
        path.moveTo(nx, ny);
        x = startX = nx;
        y = startY = ny;
        cmd = rel ? 'l' : 'L';
      case 'L':
        final nx = num() + (rel ? x : 0), ny = num() + (rel ? y : 0);
        path.lineTo(nx, ny);
        x = nx;
        y = ny;
      case 'H':
        x = num() + (rel ? x : 0);
        path.lineTo(x, y);
      case 'V':
        y = num() + (rel ? y : 0);
        path.lineTo(x, y);
      case 'C':
        final ox = rel ? x : 0.0, oy = rel ? y : 0.0;
        final x1 = num() + ox, y1 = num() + oy;
        final x2 = num() + ox, y2 = num() + oy;
        final nx = num() + ox, ny = num() + oy;
        path.cubicTo(x1, y1, x2, y2, nx, ny);
        x = nx;
        y = ny;
      case 'A':
        final rx = num(), ry = num(), rotation = num();
        final large = num() != 0, sweep = num() != 0;
        final nx = num() + (rel ? x : 0), ny = num() + (rel ? y : 0);
        path.arcToPoint(
          Offset(nx, ny),
          radius: Radius.elliptical(rx, ry),
          rotation: rotation,
          largeArc: large,
          clockwise: sweep,
        );
        x = nx;
        y = ny;
      case 'Z':
        path.close();
        x = startX;
        y = startY;
      default:
        throw FormatException('Unsupported SVG command "$cmd"', data);
    }
  }
  return path;
}
