# Draws the adaptive layers of the launcher icon from assets/new-logo.png:
#  - foreground.png: the logo shrunk so the tile group fits the round 66dp safe
#    zone, its outer edge fading into the icon's background color;
#  - monochrome.png (themed icon): the five tiles and the sparkle as a flat
#    silhouette with the letters cut out, at the same scale.
# Tile bounds are measured on the 1254 px logo. Run it from the project root,
# then regenerate the icons with: dart run flutter_launcher_icons
param(
  [string] $Source = 'assets/new-logo.png',
  [string] $Folder = 'assets/launcher'
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

Add-Type -ReferencedAssemblies System.Drawing -TypeDefinition @'
using System;
using System.Drawing;
using System.Drawing.Drawing2D;
using System.Drawing.Imaging;

public static class LauncherLayers {
  const int Size = 1254;
  const int Out = 1024;
  // Share of the 108dp layer that the logo's square takes. The outer tiles'
  // corners then stay inside the 66dp circle that every launcher shape shows.
  const float Fit = 0.76f;
  // Width of the fade at the logo's edge, in output pixels. It starts outside
  // the 72dp window that launchers show and ends before it.
  const int Feather = 40;

  static GraphicsPath Round(RectangleF r, float radius) {
    float d = radius * 2;
    var p = new GraphicsPath();
    p.AddArc(r.X, r.Y, d, d, 180, 90);
    p.AddArc(r.Right - d, r.Y, d, d, 270, 90);
    p.AddArc(r.Right - d, r.Bottom - d, d, d, 0, 90);
    p.AddArc(r.X, r.Bottom - d, d, d, 90, 90);
    p.CloseFigure();
    return p;
  }

  static GraphicsPath Sparkle(float cx, float cy, float reach, float waist) {
    var p = new GraphicsPath();
    p.AddPolygon(new[] {
      new PointF(cx, cy - reach), new PointF(cx + waist, cy - waist),
      new PointF(cx + reach, cy), new PointF(cx + waist, cy + waist),
      new PointF(cx, cy + reach), new PointF(cx - waist, cy + waist),
      new PointF(cx - reach, cy), new PointF(cx - waist, cy - waist)});
    return p;
  }

  static RectangleF Placed() {
    float side = Out * Fit;
    float inset = (Out - side) / 2;
    return new RectangleF(inset, inset, side, side);
  }

  static Bitmap Canvas() {
    return new Bitmap(Out, Out, PixelFormat.Format32bppArgb);
  }

  static void Place(Bitmap from, string target) {
    using (var result = Canvas())
    using (var g = Graphics.FromImage(result)) {
      g.InterpolationMode = InterpolationMode.HighQualityBicubic;
      g.DrawImage(from, Placed());
      result.Save(target, ImageFormat.Png);
    }
  }

  public static void Foreground(string source, string target) {
    using (var logo = new Bitmap(source))
    using (var result = Canvas())
    using (var g = Graphics.FromImage(result)) {
      g.InterpolationMode = InterpolationMode.HighQualityBicubic;
      var area = Placed();
      g.DrawImage(logo, area);
      for (int y = (int)area.Top; y < (int)area.Bottom; y++)
        for (int x = (int)area.Left; x < (int)area.Right; x++) {
          double edge = Math.Min(Math.Min(x - area.Left, area.Right - 1 - x),
                                 Math.Min(y - area.Top, area.Bottom - 1 - y));
          double t = Math.Min(1.0, edge / Feather);
          var c = result.GetPixel(x, y);
          result.SetPixel(x, y, Color.FromArgb((int)(c.A * t * t * (3 - 2 * t)), c));
        }
      result.Save(target, ImageFormat.Png);
    }
  }

  public static void Monochrome(string source, string target) {
    var corners = new[] {
      new RectangleF(255, 215, 327, 310), new RectangleF(675, 215, 325, 305),
      new RectangleF(260, 715, 322, 305), new RectangleF(677, 715, 318, 305)};
    var center = new RectangleF(480, 500, 295, 270);

    using (var logo = new Bitmap(source))
    using (var flat = new Bitmap(Size, Size, PixelFormat.Format32bppArgb)) {
      using (var g = Graphics.FromImage(flat)) {
        g.SmoothingMode = SmoothingMode.AntiAlias;
        g.Clear(Color.Transparent);
        using (var sparkle = Sparkle(627, 635, 290, 58)) g.FillPath(Brushes.Black, sparkle);
        foreach (var r in corners) using (var p = Round(r, 85)) g.FillPath(Brushes.Black, p);
        g.CompositingMode = CompositingMode.SourceCopy;
        using (var p = Round(RectangleF.Inflate(center, 14, 14), 80)) g.FillPath(Brushes.Transparent, p);
        g.CompositingMode = CompositingMode.SourceOver;
        using (var p = Round(center, 70)) g.FillPath(Brushes.Black, p);
      }

      // The letters are the dark navy pixels well inside each tile.
      foreach (var r in new[] { corners[0], corners[1], corners[2], corners[3], center }) {
        var inner = RectangleF.Inflate(r, -34, -34);
        for (int y = (int)inner.Top; y < (int)inner.Bottom; y++)
          for (int x = (int)inner.Left; x < (int)inner.Right; x++) {
            var c = logo.GetPixel(x, y);
            if (Math.Max(c.R, Math.Max(c.G, c.B)) < 95) flat.SetPixel(x, y, Color.Transparent);
          }
      }
      Place(flat, target);
    }
  }
}
'@

$source = (Resolve-Path $Source).Path
$folder = (Resolve-Path $Folder).Path
[LauncherLayers]::Foreground($source, (Join-Path $folder 'foreground.png'))
[LauncherLayers]::Monochrome($source, (Join-Path $folder 'monochrome.png'))
