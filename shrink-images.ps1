# Extracts base64 images from the pages into real files under assets/,
# and replaces them with normal file links. Run from the repo root.

if (-not (Test-Path -Path './index.html')) {
    Write-Host "index.html not found here. Run this from the repo root."
    exit
}

Add-Type -AssemblyName System.Drawing
$root = (Get-Location).Path
$enc = New-Object System.Text.UTF8Encoding($false)
$files = Get-ChildItem -Path . -Recurse -Filter *.html

$b64 = $null
foreach ($f in $files) {
    $t = [System.IO.File]::ReadAllText($f.FullName)
    $m = [regex]::Match($t, 'base64,([A-Za-z0-9+/=]+)')
    if ($m.Success) { $b64 = $m.Groups[1].Value; break }
}
if (-not $b64) { Write-Host "No base64 images found. Nothing to do."; exit }

$dir = Join-Path $root 'assets'
if (-not (Test-Path $dir)) { New-Item -ItemType Directory -Path $dir | Out-Null }

$bytes = [System.Convert]::FromBase64String($b64)
$ms = New-Object System.IO.MemoryStream(,$bytes)
$img = [System.Drawing.Image]::FromStream($ms)
Write-Host ("source image: " + $img.Width + "x" + $img.Height)

function Save-Jpeg($image, $path, $w, $h, $quality) {
    $bmp = New-Object System.Drawing.Bitmap($w, $h)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.InterpolationMode = [System.Drawing.Drawing2D.InterpolationMode]::HighQualityBicubic
    $g.DrawImage($image, 0, 0, $w, $h)
    $g.Dispose()
    $codec = [System.Drawing.Imaging.ImageCodecInfo]::GetImageEncoders() | Where-Object { $_.MimeType -eq 'image/jpeg' }
    $ep = New-Object System.Drawing.Imaging.EncoderParameters(1)
    $ep.Param[0] = New-Object System.Drawing.Imaging.EncoderParameter([System.Drawing.Imaging.Encoder]::Quality, [int64]$quality)
    $bmp.Save($path, $codec, $ep)
    $bmp.Dispose()
}

Save-Jpeg $img (Join-Path $dir 'logo.jpg') 96 96 88
Save-Jpeg $img (Join-Path $dir 'hero.jpg') 600 600 82
$img.Dispose()
$ms.Dispose()

$logoSize = [math]::Round((Get-Item (Join-Path $dir 'logo.jpg')).Length / 1024)
$heroSize = [math]::Round((Get-Item (Join-Path $dir 'hero.jpg')).Length / 1024)
Write-Host "created: assets/logo.jpg (${logoSize} KB), assets/hero.jpg (${heroSize} KB)"

$oldCss = 'url("data:image/jpeg;base64,' + $b64 + '")'
$oldImg = 'src="data:image/jpeg;base64,' + $b64 + '"'
$changed = 0

foreach ($f in $files) {
    $t = [System.IO.File]::ReadAllText($f.FullName)
    if (-not $t.Contains($oldCss) -and -not $t.Contains($oldImg)) { continue }

    $rel = $f.FullName.Substring($root.Length).TrimStart('\','/').Replace('\','/')
    $prefix = ''
    if ($rel.StartsWith('en/')) { $prefix = '../' }

    $t = $t.Replace($oldCss, 'url("' + $prefix + 'assets/logo.jpg")')
    $t = $t.Replace($oldImg, 'src="' + $prefix + 'assets/hero.jpg"')
    [System.IO.File]::WriteAllText($f.FullName, $t, $enc)
    $changed++
    Write-Host ("updated: " + $rel + "  now " + [math]::Round($t.Length / 1024) + " KB")
}

Write-Host ""
Write-Host ("Done. Files changed: " + $changed)
