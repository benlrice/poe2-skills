# Draw labelled rings on a passive-tree screenshot at real tree coordinates.
# Marks file, one per line:  nodeX nodeY colour label      (coordinates from `pob.py find`)
# Calibrate with two nodes recognisable in the screenshot, far apart: "nodeX nodeY pixelX pixelY"
param([Parameter(Mandatory)][string]$Image, [Parameter(Mandatory)][string]$Marks, [Parameter(Mandatory)][string]$Out,
      [Parameter(Mandatory)][string]$AnchorA, [Parameter(Mandatory)][string]$AnchorB, [int]$Radius = 16)
$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing, PresentationCore, WindowsBase
$a = [double[]]($AnchorA -split '\s+'); $b = [double[]]($AnchorB -split '\s+')
$dx = $b[0] - $a[0]; $dy = $b[1] - $a[1]
# one scale for both axes, from the distance between the anchors
$k = [math]::Sqrt([math]::Pow($b[2] - $a[2], 2) + [math]::Pow($b[3] - $a[3], 2)) / [math]::Sqrt($dx * $dx + $dy * $dy)
$err = [math]::Max([math]::Abs($a[2] + $k * $dx - $b[2]), [math]::Abs($a[3] + $k * $dy - $b[3]))
if ($err -gt 12) { throw "Anchors disagree by $([int]$err) px: one of them is a different node, or the image was stretched." }
# decode through Windows so .webp works too
$s = [IO.File]::OpenRead($Image)
$f = [Windows.Media.Imaging.BitmapFrame]::Create($s, 'None', 'OnLoad'); $s.Close()
$enc = New-Object Windows.Media.Imaging.PngBitmapEncoder; $enc.Frames.Add($f)
$ms = New-Object IO.MemoryStream; $enc.Save($ms)
$src = New-Object Drawing.Bitmap $ms; $bmp = New-Object Drawing.Bitmap $src.Width, $src.Height
$g = [Drawing.Graphics]::FromImage($bmp); $g.SmoothingMode = 'AntiAlias'; $g.DrawImage($src, 0, 0, $src.Width, $src.Height)
$font = [Drawing.Font]::new('Arial', [single]16, [Drawing.FontStyle]::Bold)
$rings = @()  # drawn last, so a label never hides a ring
foreach ($line in (Get-Content $Marks -Encoding UTF8 | Where-Object { $_ -match '\S' })) {
    $p = $line -split '\s+', 4; $c = [Drawing.Color]::FromName($p[2])
    if (-not $c.IsKnownColor) { throw "Unknown colour '$($p[2])' in: $line" }
    $x = $a[2] + $k * ([double]$p[0] - $a[0]); $y = $a[3] + $k * ([double]$p[1] - $a[1])
    if ($x -lt 0 -or $y -lt 0 -or $x -gt $src.Width -or $y -gt $src.Height) { "OFF SCREEN: $($p[3]) at $([int]$x),$([int]$y)"; continue }
    $rings += , @($c, [single]($x - $Radius), [single]($y - $Radius))
    $size = $g.MeasureString($p[3], $font)
    $lx = [math]::Min($x + $Radius + 6, $src.Width - $size.Width - 2); $ly = [math]::Max(2, $y - $size.Height / 2)
    $g.FillRectangle([Drawing.Brushes]::Black, [single]$lx, [single]$ly, $size.Width, $size.Height)
    $g.DrawString($p[3], $font, [Drawing.SolidBrush]::new($c), [single]$lx, [single]$ly)
    "marked: $($p[3]) at $([int]$x),$([int]$y)"
}
foreach ($r in $rings) { $g.DrawEllipse([Drawing.Pen]::new($r[0], 4), $r[1], $r[2], [single](2 * $Radius), [single](2 * $Radius)) }
$bmp.Save($Out, [Drawing.Imaging.ImageFormat]::Png); "wrote $Out"