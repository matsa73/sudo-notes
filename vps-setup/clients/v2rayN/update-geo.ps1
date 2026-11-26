$destDir = $PSScriptRoot

$files = @(
    @{ Name = "geosite.dat"; Primary = "https://github.com/hydraponique/roscomvpn-geosite/releases/latest/download/geosite.dat"; Fallback = "https://cdn.jsdelivr.net/gh/hydraponique/roscomvpn-geosite/release/geosite.dat" },
    @{ Name = "geoip.dat";   Primary = "https://github.com/hydraponique/roscomvpn-geoip/releases/latest/download/geoip.dat";     Fallback = "https://cdn.jsdelivr.net/gh/hydraponique/roscomvpn-geoip/release/geoip.dat" }
)

foreach ($file in $files) {
    $destPath = Join-Path $destDir $file.Name
    $tempPath = "$destPath.tmp"
    $ok = $false

    try {
        Invoke-WebRequest -Uri $file.Primary -OutFile $tempPath -UseBasicParsing
        $ok = $true
    } catch {
        try {
            Invoke-WebRequest -Uri $file.Fallback -OutFile $tempPath -UseBasicParsing
            $ok = $true
        } catch {}
    }

    if ($ok) {
        Move-Item -Path $tempPath -Destination $destPath -Force
        Write-Host "$($file.Name): Downloaded OK"
    } else {
        if (Test-Path $tempPath) { Remove-Item $tempPath -Force }
        Write-Host "$($file.Name): Failed"
    }
}
