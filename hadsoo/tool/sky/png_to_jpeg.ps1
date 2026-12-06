# Converts a rendered sky to JPEG with the encoder built into Windows. The grain
# in the skies keeps PNG about ten times larger.
param(
  [Parameter(Mandatory)] [string] $Source,
  [Parameter(Mandatory)] [string] $Target,
  [long] $Quality = 92
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing

$codec = [Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() |
  Where-Object { $_.MimeType -eq 'image/jpeg' }
$settings = New-Object Drawing.Imaging.EncoderParameters 1
$settings.Param[0] = New-Object Drawing.Imaging.EncoderParameter (
  [Drawing.Imaging.Encoder]::Quality, $Quality)

$image = [Drawing.Image]::FromFile($Source)
try {
  $image.Save($Target, $codec, $settings)
} finally {
  $image.Dispose()
}
