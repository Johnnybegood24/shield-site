# Adds canonical + Open Graph tags (for Telegram/social previews) to every .html file.
# Run from the repository root (the folder with index.html).

if (-not (Test-Path -Path './index.html')) {
    Write-Host "index.html not found here. Run this from the repo root."
    exit
}

$root = 'https://shield.datapath.cc/'
$img  = 'https://shield.datapath.cc/og.jpg'
$enc  = New-Object System.Text.UTF8Encoding($false)
$added = 0

Get-ChildItem -Path . -Recurse -Filter *.html | ForEach-Object {
    $file = $_
    $text = [System.IO.File]::ReadAllText($file.FullName)

    if ($text -like '*property="og:title"*') { Write-Host "skip, already has og: $($file.Name)"; return }

    $m1 = [regex]::Match($text, '<title>(.*?)</title>', 'Singleline')
    $m2 = [regex]::Match($text, '<meta name="description" content="(.*?)"', 'Singleline')
    if (-not $m1.Success -or -not $m2.Success) { Write-Host "skip, no title or description: $($file.Name)"; return }

    $title = $m1.Groups[1].Value.Trim()
    $desc  = $m2.Groups[1].Value.Trim()
    $title = $title.Replace('&','&amp;').Replace('"','&quot;').Replace('<','&lt;').Replace('>','&gt;')
    $desc  = $desc.Replace('&','&amp;').Replace('"','&quot;').Replace('<','&lt;').Replace('>','&gt;')

    $rel = $file.FullName.Substring((Get-Location).Path.Length).TrimStart('\','/').Replace('\','/')
    if ($rel.EndsWith('index.html')) { $url = $root + $rel.Substring(0, $rel.Length - 10) }
    else { $url = $root + $rel }

    $loc = 'ru_RU'
    if ($rel.StartsWith('en/')) { $loc = 'en_US' }

    $block = @"
<link rel="canonical" href="$url">
<meta property="og:type" content="website">
<meta property="og:site_name" content="VPN-Shop">
<meta property="og:title" content="$title">
<meta property="og:description" content="$desc">
<meta property="og:url" content="$url">
<meta property="og:image" content="$img">
<meta property="og:image:width" content="1200">
<meta property="og:image:height" content="630">
<meta property="og:locale" content="$loc">
<meta name="twitter:card" content="summary_large_image">
"@

    $new = $text.Replace('</head>', $block + '</head>')
    [System.IO.File]::WriteAllText($file.FullName, $new, $enc)
    $script:added++
    Write-Host "og added: $rel"
}

Write-Host ""
Write-Host "Done. Files changed: $added"
