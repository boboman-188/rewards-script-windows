param(
    [Parameter(Mandatory)][string]$InstallFolder,
    [Parameter(Mandatory)][string]$Tag
)

$ErrorActionPreference = 'Stop'
try {
    if ($Tag -notmatch '^v\d{1,5}\.\d{1,5}\.\d{1,5}$') { throw 'Invalid release tag.' }
    $current = Get-Item -LiteralPath $InstallFolder
    if (-not $current.PSIsContainer -or ($current.Attributes -band [IO.FileAttributes]::ReparsePoint)) {
        throw 'The installation path could not be verified.'
    }
    $parent = $current.Parent.FullName
    Set-Location -LiteralPath $parent
    [Environment]::CurrentDirectory = $parent
    $oldPackage = Get-Content -LiteralPath (Join-Path $current.FullName 'package.json') -Raw | ConvertFrom-Json
    $channel = Get-Content -LiteralPath (Join-Path $current.FullName 'release-channel.json') -Raw | ConvertFrom-Json
    $version = [version]$Tag.Substring(1)
    if ($channel.repository -notmatch '^[A-Za-z0-9-]+/[A-Za-z0-9_.-]+$' -or
        $channel.version -notmatch '^\d{1,5}\.\d{1,5}\.\d{1,5}$') { throw 'Invalid release channel.' }
    if ($oldPackage.name -ne 'microsoft-rewards-script' -or
        $version -le [version]$channel.version -or $version.Major -ne ([version]$channel.version).Major) {
        throw 'The release must be a newer compatible custom release.'
    }

    $id = [Guid]::NewGuid().ToString('N')
    $staging = Join-Path $parent "RewardsUpdate-$id"
    $backup = Join-Path $parent ($current.Name + '.rewards-backup-v' + $channel.version + '-' + $id.Substring(0, 8))
    [void][IO.Directory]::CreateDirectory($staging)
    try {
        Write-Host "[1/3] Download / Télécharger $Tag"
        $archive = Join-Path $staging 'release.zip'
        $uri = "https://codeload.github.com/$($channel.repository)/zip/refs/tags/$Tag"
        Invoke-WebRequest -UseBasicParsing -Uri $uri -OutFile $archive -TimeoutSec 120
        Add-Type -AssemblyName System.IO.Compression.FileSystem
        [IO.Compression.ZipFile]::ExtractToDirectory($archive, $staging)
        $roots = @(Get-ChildItem -LiteralPath $staging -Directory)
        if ($roots.Count -ne 1) { throw 'The release archive has an unexpected layout.' }
        $next = $roots[0].FullName
        $nextPackage = Get-Content -LiteralPath (Join-Path $next 'package.json') -Raw | ConvertFrom-Json
        $nextChannel = Get-Content -LiteralPath (Join-Path $next 'release-channel.json') -Raw | ConvertFrom-Json
        if ($nextPackage.name -ne $oldPackage.name -or $nextChannel.repository -cne $channel.repository -or
            $nextChannel.version -ne $version.ToString() -or
            -not (Test-Path -LiteralPath (Join-Path $next 'scripts\main\manualLogin.js') -PathType Leaf) -or
            $nextPackage.scripts.start -ne 'node ./dist/index.js' -or
            -not $nextPackage.scripts.build -or -not $nextPackage.scripts.'install:browser' -or
            -not (Test-Path -LiteralPath (Join-Path $next 'Rewards.ps1') -PathType Leaf) -or
            -not (Test-Path -LiteralPath (Join-Path $next 'Install.cmd') -PathType Leaf)) {
            throw 'The release does not match the layout this updater supports.'
        }

        Write-Host '[2/3] Prepare update / Préparer la mise à jour'
        Set-Location -LiteralPath $next
        $env:PLAYWRIGHT_BROWSERS_PATH = Join-Path $next '.chromium'
        & npm.cmd ci --include=dev --no-audit --no-fund
        if ($LASTEXITCODE -ne 0) { throw 'Dependency installation failed.' }
        & npm.cmd run install:browser
        if ($LASTEXITCODE -ne 0) { throw 'Chromium installation failed.' }
        & npm.cmd run build
        if ($LASTEXITCODE -ne 0 -or -not (Test-Path -LiteralPath 'dist\index.js' -PathType Leaf)) {
            throw 'The release did not build successfully.'
        }
        Set-Location -LiteralPath $parent

        $running = @(Get-CimInstance Win32_Process -Filter "Name = 'node.exe'" | Where-Object {
            $_.CommandLine -match '(?i)(?:dist[\\/]+index\.js|scripts[\\/]main[\\/](?:manualLogin|browserSession)\.js)(?:["\s]|$)'
        })
        if ($running.Count) { throw 'Close any running Rewards or sign-in windows and try the update again.' }

        foreach ($name in '.env', 'config.json', 'sessions', '.setup-language', 'Start-Rewards.cmd', 'Start-Rewards.ps1') {
            $file = Join-Path $current.FullName $name
            if (Test-Path -LiteralPath $file) {
                if ((Get-Item -LiteralPath $file -Force).Attributes -band [IO.FileAttributes]::ReparsePoint) {
                    throw "Unexpected linked file or folder: $name"
                }
                Copy-Item -LiteralPath $file -Destination (Join-Path $next $name) -Recurse -Force
            }
        }

        Write-Host '[3/3] Switch versions / Changer de version'
        [IO.Directory]::Move($current.FullName, $backup)
        try {
            [IO.Directory]::Move($next, $current.FullName)
        } catch {
            try { [IO.Directory]::Move($backup, $current.FullName) }
            catch { throw "Restore the original installation from $backup" }
            throw 'The switch failed. The original installation was restored.'
        }
        Write-Host "Updated / Mis à jour : $Tag" -ForegroundColor Green
        Write-Host "Backup / Sauvegarde : $backup"
        $shortcut = & powershell.exe -NoProfile -ExecutionPolicy Bypass -File (Join-Path $current.FullName 'Rewards.ps1') -Mode Shortcut
        if ($LASTEXITCODE -eq 0 -and $shortcut) {
            Write-Host "Start menu / Menu Démarrer : $shortcut"
        } else {
            Write-Host 'Open Start Rewards.cmd in your install folder. / Ouvrez Start Rewards.cmd dans le dossier d’installation.'
        }
    } finally {
        Set-Location -LiteralPath $parent
        if ((Test-Path -LiteralPath $staging) -and (Resolve-Path -LiteralPath $staging).Path -eq $staging -and
            (Split-Path -Parent $staging) -eq $parent -and
            -not ((Get-Item -LiteralPath $staging).Attributes -band [IO.FileAttributes]::ReparsePoint)) {
            Remove-Item -LiteralPath $staging -Recurse -Force
        }
    }
} catch {
    Write-Host $_.Exception.Message -ForegroundColor Red
} finally {
    [void](Read-Host 'Press Enter to close / Appuyez sur Entrée pour fermer')
}
