# Adds Yandex.Metrika counter 111872984 to every .html file in the site.
# Run from the repository root (the folder with index.html).

$snip = @'
<!-- Yandex.Metrika counter -->
<script type="text/javascript">
   (function(m,e,t,r,i,k,a){m[i]=m[i]||function(){(m[i].a=m[i].a||[]).push(arguments)};
   m[i].l=1*new Date();
   for (var j = 0; j < document.scripts.length; j++) {if (document.scripts[j].src === r) { return; }}
   k=e.createElement(t),a=e.getElementsByTagName(t)[0],k.async=1,k.src=r,a.parentNode.insertBefore(k,a)})
   (window, document, "script", "https://mc.yandex.ru/metrika/tag.js", "ym");

   ym(111872984, "init", {
        clickmap:true,
        trackLinks:true,
        accurateTrackBounce:true,
        webvisor:true
   });
</script>
<noscript><div><img src="https://mc.yandex.ru/watch/111872984" style="position:absolute; left:-9999px;" alt="" /></div></noscript>
<!-- /Yandex.Metrika counter -->
'@

$enc = New-Object System.Text.UTF8Encoding($false)
$added = 0

Get-ChildItem -Path . -Recurse -Filter *.html | ForEach-Object {
    $text = [System.IO.File]::ReadAllText($_.FullName)
    if ($text -like '*mc.yandex.ru/metrika*') { return }
    if ($text -notlike '*</head>*') { Write-Host "skipped, no head: $($_.Name)"; return }
    $new = $text.Replace('</head>', $snip + '</head>')
    [System.IO.File]::WriteAllText($_.FullName, $new, $enc)
    $script:added++
    Write-Host "added: $($_.FullName)"
}

Write-Host ""
Write-Host "Done. Files changed: $added"
