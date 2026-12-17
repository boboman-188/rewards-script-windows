param(
    [ValidateSet('Install', 'Update', 'Launch', 'Prepare', 'Link', 'Check', 'Library', 'Shortcut')]
    [string]$Mode = 'Install',
    [string]$PreviousFolder,
    [ValidateSet('en', 'fr')]
    [string]$Language
)

$ErrorActionPreference = 'Stop'
Set-Location -LiteralPath $PSScriptRoot
$env:PLAYWRIGHT_BROWSERS_PATH = Join-Path $PSScriptRoot '.chromium'
$version = (Get-Content -LiteralPath 'package.json' -Raw | ConvertFrom-Json).version
$releaseFile = Join-Path $PSScriptRoot 'release-channel.json'
$customVersion = if (Test-Path -LiteralPath $releaseFile -PathType Leaf) {
    (Get-Content -LiteralPath $releaseFile -Raw | ConvertFrom-Json).version
}
$displayVersion = if ($customVersion -match '^\d{1,5}\.\d{1,5}\.\d{1,5}$') { $customVersion } else { $version }
$shortcutName = "Rewards Script v$displayVersion"
$emailPattern = '^[A-Za-z0-9._+-]+@[A-Za-z0-9-]+(?:\.[A-Za-z0-9-]+)+$'
$platforms = 'mobile', 'desktop'
$languageFile = Join-Path $PSScriptRoot '.setup-language'

$translations = @{
    en = @{
        NeedNode = 'This setup needs Node.js 24 or newer.'
        OfferWinget = 'Press Enter to install Node.js with Windows Package Manager, or type S to skip'
        NodePrompts = 'Follow any Node.js installer or Windows prompts.'
        NodePage = 'Open https://nodejs.org/en/download and choose the LTS Windows Installer (.msi).'
        OfferNodePage = 'Press Enter to open the Node.js download page, or type S to skip'
        RerunNode = 'After installing Node.js, close this window and reopen the same setup file.'
        InvalidAccount = 'Account {0} has an invalid email in the selected folder.'
        DuplicateAccounts = 'Duplicate account emails were found.'
        SelectFolder = 'Select your old Rewards folder, the one containing Start-Rewards.cmd'
        CheckFailed = 'Could not check the saved sign-ins. Close any running Rewards window and try again.'
        ShortcutDescription = 'Open the Rewards launcher and confirm before starting'
        MissingBuild = 'The build file is missing. Open Install.cmd in this folder to rebuild it.'
        SetupFirst = 'Open Install.cmd to set up your accounts first.'
        MissingNode = 'Node.js is missing. Open Install.cmd to repair setup.'
        MissingLogin = '{0} is missing the {1} sign-in. Reopen Install.cmd to continue.'
        SessionsReady = 'Mobile and desktop sign-ins are saved for all {0} configured account(s).'
        StartPrompt = 'Type YES to start Rewards, R to refresh sign-ins, or press Enter to close'
        StartPromptOne = 'Type YES to start, A to add a second account, R to refresh sign-ins, or Enter to close'
        StartWord = 'YES'
        UpdateQuestion = 'GitHub has v{0}. Update now? [y/N]'
        UpdateYes = 'y'
        UpdateUnavailable = 'Could not check GitHub for updates. You can still use this version.'
        UpdateMajor = 'GitHub has v{0}. Use a new installer for this major version.'
        ExitStatus = 'Rewards exited with code {0}.'
        Close = 'Press Enter to close'
        SetupTitle = 'Rewards Script v{0} setup'
        AccountStep = '[1/5] Choose your accounts'
        ChooseOld = 'Choose the old configured Rewards folder, the one containing Start-Rewards.cmd and .env.'
        Imported = 'Found {0} account email(s) in your old folder.'
        AccountCount = 'How many accounts would you like to set up? Enter 1 or 2'
        AskEmail = 'Enter the Microsoft email for account {0}'
        BadEmail = 'Enter a valid email address that you have not used above.'
        NeedAccounts = 'This installer expects one or two configured accounts.'
        Accounts = 'Accounts selected'
        NodeStep = '[2/5] Check Node.js and install dependencies'
        DependenciesFailed = 'Dependency installation failed. Check your internet connection and reopen setup.'
        BuildStep = '[3/5] Install Chromium and build. Keep this window open while it downloads.'
        ChromiumFailed = 'Chromium installation failed. Check your internet connection and reopen setup.'
        BuildFailed = 'The build failed. Copy the error above so it can be diagnosed.'
        BuildReady = 'Build ready. Open Install.cmd when you can do the Microsoft sign-ins.'
        LinkStep = '[4/5] Link each account on mobile and desktop'
        Resume = 'All sign-ins are saved. Press Enter to finish setup, or type R to redo the sign-ins'
        LoginStep = 'Sign-in {0} of {1} | {2} | {3}'
        Mobile = 'mobile'
        Desktop = 'desktop'
        AlreadySaved = 'Already saved. Moving on.'
        MicrosoftSignIn = 'In the browser, choose the email shown above and complete any Microsoft security prompt.'
        KeepOpen = 'Keep the Rewards page open until the browser closes on its own.'
        OpenBrowser = 'Press ENTER now to open the {0} browser, or type Q to finish later'
        LoginFailed = 'This sign-in did not finish. Open Install.cmd again to pick up where you left off.'
        LoginSaved = 'Sign-in saved.'
        ShortcutStep = '[5/5] Create a launch shortcut'
        Complete = 'Setup complete.'
        FindShortcut = 'Search for {0} in Start or in PowerToys Command Palette.'
        ShortcutTaken = 'The shortcut names are already in use. Open Start Rewards.cmd from this folder.'
        InstallFolder = 'Install folder: {0}'
        LaunchHint = 'The launcher waits for you to type YES.'
        CloseSetup = 'Press Enter to close setup'
    }
    fr = @{
        NeedNode = 'Cette installation nécessite Node.js 24 ou une version plus récente.'
        OfferWinget = 'Appuyez sur Entrée pour installer Node.js avec le Gestionnaire de paquets Windows, ou tapez S pour passer'
        NodePrompts = 'Suivez les instructions de Node.js et de Windows.'
        NodePage = 'Allez sur https://nodejs.org/en/download et choisissez le programme d''installation Windows LTS (.msi).'
        OfferNodePage = 'Appuyez sur Entrée pour ouvrir la page de téléchargement de Node.js, ou tapez S pour passer'
        RerunNode = 'Après avoir installé Node.js, fermez cette fenêtre et relancez le même fichier.'
        InvalidAccount = 'L''adresse du compte {0} est invalide dans le dossier sélectionné.'
        DuplicateAccounts = 'La même adresse de compte figure plusieurs fois.'
        SelectFolder = 'Sélectionnez l''ancien dossier Rewards qui contient Start-Rewards.cmd'
        CheckFailed = 'Impossible de vérifier les connexions enregistrées. Fermez les fenêtres Rewards ouvertes et réessayez.'
        ShortcutDescription = 'Ouvrir Rewards et confirmer avant de démarrer'
        MissingBuild = 'Le fichier de démarrage est absent. Ouvrez Install.cmd dans ce dossier pour le recréer.'
        SetupFirst = 'Ouvrez Install.cmd pour configurer vos comptes.'
        MissingNode = 'Node.js est introuvable. Ouvrez Install.cmd pour réparer l''installation.'
        MissingLogin = '{0} : connexion {1} manquante. Relancez Install.cmd pour continuer.'
        SessionsReady = 'Les connexions mobile et ordinateur sont enregistrées pour les {0} compte(s) configuré(s).'
        StartPrompt = 'Tapez OUI pour démarrer Rewards, R pour vous reconnecter, ou Entrée pour fermer'
        StartPromptOne = 'Tapez OUI pour démarrer, A pour ajouter un compte, R pour vous reconnecter, ou Entrée pour fermer'
        StartWord = 'OUI'
        UpdateQuestion = 'GitHub propose la v{0}. Mettre à jour maintenant ? [o/N]'
        UpdateYes = 'o'
        UpdateUnavailable = 'La vérification sur GitHub a échoué. Vous pouvez continuer avec cette version.'
        UpdateMajor = 'GitHub propose la v{0}. Utilisez un nouvel installateur pour cette version majeure.'
        ExitStatus = 'Rewards s''est arrêté avec le code {0}.'
        Close = 'Appuyez sur Entrée pour fermer'
        SetupTitle = 'Installation de Rewards Script v{0}'
        AccountStep = '[1/5] Choisir vos comptes'
        ChooseOld = 'Sélectionnez l''ancien dossier Rewards qui contient Start-Rewards.cmd et .env.'
        Imported = '{0} adresse(s) trouvée(s) dans votre ancien dossier.'
        AccountCount = 'Combien de comptes voulez-vous configurer ? Tapez 1 ou 2'
        AskEmail = 'Saisissez l''adresse Microsoft du compte {0}'
        BadEmail = 'Saisissez une adresse valide que vous n''avez pas encore utilisée.'
        NeedAccounts = 'Cette installation accepte un ou deux comptes.'
        Accounts = 'Comptes sélectionnés'
        NodeStep = '[2/5] Vérifier Node.js et installer les composants nécessaires'
        DependenciesFailed = 'L''installation des composants a échoué. Vérifiez votre connexion Internet et relancez le programme.'
        BuildStep = '[3/5] Installer Chromium et préparer Rewards. Laissez cette fenêtre ouverte pendant le téléchargement.'
        ChromiumFailed = 'L''installation de Chromium a échoué. Vérifiez votre connexion Internet et relancez le programme.'
        BuildFailed = 'La préparation de Rewards a échoué. Copiez le message ci-dessus pour obtenir de l''aide.'
        BuildReady = 'Rewards est prêt. Ouvrez Install.cmd quand vous pourrez vous connecter à Microsoft.'
        LinkStep = '[4/5] Connecter chaque compte en mode mobile et ordinateur'
        Resume = 'Toutes les connexions sont enregistrées. Appuyez sur Entrée pour terminer, ou tapez R pour les refaire'
        LoginStep = 'Connexion {0} sur {1} | {2} | {3}'
        Mobile = 'mobile'
        Desktop = 'ordinateur'
        AlreadySaved = 'Connexion déjà enregistrée. Étape suivante.'
        MicrosoftSignIn = 'Dans le navigateur, choisissez l''adresse ci-dessus et suivez les instructions de Microsoft.'
        KeepOpen = 'Laissez la page Rewards ouverte jusqu''à ce que le navigateur se ferme tout seul.'
        OpenBrowser = 'Appuyez maintenant sur ENTRÉE pour ouvrir le navigateur en mode {0}, ou tapez Q pour reprendre plus tard'
        LoginFailed = 'La connexion n''a pas abouti. Relancez Install.cmd pour reprendre.'
        LoginSaved = 'Connexion enregistrée.'
        ShortcutStep = '[5/5] Créer un raccourci de lancement'
        Complete = 'Installation terminée.'
        FindShortcut = 'Recherchez {0} dans le menu Démarrer ou dans la palette de commandes PowerToys.'
        ShortcutTaken = 'Les noms de raccourcis sont déjà utilisés. Ouvrez Start Rewards.cmd dans ce dossier.'
        InstallFolder = 'Dossier d''installation : {0}'
        LaunchHint = 'Pour démarrer Rewards, tapez OUI dans le lanceur.'
        CloseSetup = 'Appuyez sur Entrée pour fermer le programme d''installation'
    }
}

if (-not $Language -and (Test-Path -LiteralPath $languageFile -PathType Leaf)) {
    $savedLanguage = (Get-Content -LiteralPath $languageFile -Raw).Trim()
    if ($savedLanguage -in 'en', 'fr') { $Language = $savedLanguage }
}
if (-not $Language -and $Mode -in 'Install', 'Update', 'Link') {
    Write-Host '1. English'
    Write-Host '2. Français'
    do { $selection = (Read-Host 'Language / Langue [1/2]').Trim() }
    until ($selection -in '1', '2')
    $Language = if ($selection -eq '2') { 'fr' } else { 'en' }
}
if ($Language -and $Mode -in 'Install', 'Update', 'Link') {
    Set-Content -LiteralPath $languageFile -Value $Language -Encoding Ascii
}
if (-not $Language) { $Language = 'en' }
$messages = $translations[$Language]

function T([string]$Key) {
    $messages[$Key] -f $args
}

function Test-Node {
    if (-not (Get-Command node.exe -ErrorAction SilentlyContinue) -or
        -not (Get-Command npm.cmd -ErrorAction SilentlyContinue)) { return $false }
    return ((& node.exe --version) -match '^v(2[4-9]|[3-9]\d|\d{3,})\.')
}

function Ensure-Node {
    if (Test-Node) { return }
    Write-Host (T NeedNode)
    if ((Get-Command winget.exe -ErrorAction SilentlyContinue) -and
        (Read-Host (T OfferWinget)) -eq '') {
        Write-Host (T NodePrompts)
        & winget.exe install --id OpenJS.NodeJS.LTS --exact --source winget
        $nodeFolder = Join-Path $env:ProgramFiles 'nodejs'
        if (Test-Path -LiteralPath (Join-Path $nodeFolder 'node.exe') -PathType Leaf) {
            $env:Path = "$nodeFolder;$env:Path"
        }
        if (Test-Node) { return }
    }
    Write-Host (T NodePage)
    if ((Read-Host (T OfferNodePage)) -eq '') {
        Start-Process 'https://nodejs.org/en/download'
    }
    throw (T RerunNode)
}

function Read-AccountEmails([string]$Folder) {
    $envFile = Join-Path $Folder '.env'
    if (-not (Test-Path -LiteralPath $envFile -PathType Leaf)) { return }
    $found = @{}
    foreach ($line in Get-Content -LiteralPath $envFile) {
        if ($line -match '^\s*ACCOUNT_([1-9]\d*)_EMAIL\s*=\s*(.+?)\s*$') {
            $index = [int]$Matches[1]
            $email = $Matches[2].Trim().Trim('"', "'")
            if ($email -notmatch $emailPattern) { throw (T InvalidAccount $index) }
            if ($found.ContainsKey($index) -or $found.Values -contains $email) { throw (T DuplicateAccounts) }
            $found[$index] = $email
        }
    }
    foreach ($index in ($found.Keys | Sort-Object)) { $found[$index] }
}

function Select-PreviousFolder {
    Add-Type -AssemblyName System.Windows.Forms
    $dialog = New-Object System.Windows.Forms.FolderBrowserDialog
    try {
        $dialog.Description = T SelectFolder
        $dialog.RootFolder = 'MyComputer'
        $dialog.ShowNewFolderButton = $false
        if ($dialog.ShowDialog() -eq 'OK') { $dialog.SelectedPath }
    } finally {
        $dialog.Dispose()
    }
}

function Save-Settings([string[]]$Emails) {
    $lines = for ($i = 0; $i -lt $Emails.Count; $i++) {
        $slot = $i + 1
        "ACCOUNT_{0}_EMAIL={1}" -f $slot, $Emails[$i]
        "ACCOUNT_{0}_SAVE_FINGERPRINT_MOBILE=true" -f $slot
        "ACCOUNT_{0}_SAVE_FINGERPRINT_DESKTOP=true" -f $slot
    }
    $lines | Set-Content -LiteralPath '.env' -Encoding Ascii
}

function New-Configuration([int]$Count) {
    $config = Get-Content -LiteralPath 'config.example.json' -Raw | ConvertFrom-Json
    $config.clusters = $Count
    $config.accountDelay.min = '0sec'
    $config.accountDelay.max = '0sec'
    $config.searchSettings.queryEngines = @('google')
    $config.workers.doVisualSearch = $false
    $config | ConvertTo-Json -Depth 20 | Set-Content -LiteralPath 'config.json' -Encoding Ascii
}

function Read-Sessions {
    $result = & node.exe --disable-warning=ExperimentalWarning 'session-status.mjs'
    if ($LASTEXITCODE -ne 0) { throw (T CheckFailed) }
    $parsed = ConvertFrom-Json -InputObject ($result -join [Environment]::NewLine)
    foreach ($session in $parsed) {
        if ($null -ne $session) { $session }
    }
}

function Test-Session($Sessions, [string]$Email, [string]$Platform) {
    return [bool]($Sessions | Where-Object { $_.email -eq $Email -and $_.platform -eq $Platform })
}

function Add-LaunchShortcut([string]$ProgramsFolder = [Environment]::GetFolderPath('Programs')) {
    $shell = New-Object -ComObject WScript.Shell
    $target = Join-Path $PSHOME 'powershell.exe'
    $arguments = '-NoProfile -STA -ExecutionPolicy Bypass -File "{0}" -Mode Launch' -f (Join-Path $PSScriptRoot 'Rewards.ps1')
    foreach ($name in $shortcutName, "$shortcutName (guided install)") {
        $path = Join-Path $ProgramsFolder "$name.lnk"
        $shortcut = $shell.CreateShortcut($path)
        if ((Test-Path -LiteralPath $path) -and
            ($shortcut.TargetPath -ne $target -or $shortcut.Arguments -ne $arguments)) { continue }
        $shortcut.TargetPath = $target
        $shortcut.Arguments = $arguments
        $shortcut.WorkingDirectory = $PSScriptRoot
        $shortcut.Description = T ShortcutDescription
        $shortcut.Save()
        foreach ($old in (Get-ChildItem -LiteralPath $ProgramsFolder -Filter 'Rewards Script v*.lnk' -File)) {
            if ($old.FullName -eq $path -or ($old.Attributes -band [IO.FileAttributes]::ReparsePoint) -or
                $old.Name -notmatch '^Rewards Script v\d+\.\d+\.\d+(?: \(guided install\))?\.lnk$') { continue }
            $previous = $shell.CreateShortcut($old.FullName)
            if ($previous.TargetPath -eq $target -and $previous.Arguments -eq $arguments -and
                $previous.WorkingDirectory -eq $PSScriptRoot) {
                Remove-Item -LiteralPath $old.FullName
            }
        }
        return $name
    }
}

function Confirm-Build {
    if (-not (Test-Path -LiteralPath 'dist\index.js' -PathType Leaf)) {
        throw (T MissingBuild)
    }
}

function Test-ManualSignInBuild {
    $compiledLogin = 'dist\browser\auth\Login.js'
    return (Test-Path -LiteralPath $compiledLogin -PathType Leaf) -and
        [bool](Select-String -LiteralPath $compiledLogin -Pattern 'REWARDS_LAUNCHER_LANGUAGE' -SimpleMatch -Quiet)
}

function Offer-GitHubUpdate {
    $updater = Join-Path $PSScriptRoot 'GitHub Update.ps1'
    $channelFile = Join-Path $PSScriptRoot 'release-channel.json'
    if (-not (Test-Path -LiteralPath $updater -PathType Leaf) -or
        -not (Test-Path -LiteralPath $channelFile -PathType Leaf)) { return }
    try {
        $channel = Get-Content -LiteralPath $channelFile -Raw | ConvertFrom-Json
        if ($channel.enabled -ne $true) { return }
        if ($channel.repository -notmatch '^[A-Za-z0-9-]+/[A-Za-z0-9_.-]+$' -or
            $channel.version -notmatch '^\d{1,5}\.\d{1,5}\.\d{1,5}$') { throw 'Invalid release channel.' }
        $release = Invoke-RestMethod -Uri "https://api.github.com/repos/$($channel.repository)/releases/latest" -Headers @{
            Accept = 'application/vnd.github+json'
            'User-Agent' = 'Rewards-Script-Windows-Launcher'
        } -TimeoutSec 6
    } catch {
        Write-Host (T UpdateUnavailable)
        return
    }
    if ($release.prerelease -or $release.draft -or $release.tag_name -notmatch '^v\d{1,5}\.\d{1,5}\.\d{1,5}$') { return }
    $installed = [version]$channel.version
    $latest = [version]$release.tag_name.Substring(1)
    if ($latest -le $installed) { return }
    if ($latest.Major -ne $installed.Major) {
        Write-Host (T UpdateMajor $latest)
        return
    }
    if ((Read-Host (T UpdateQuestion $latest)) -ne (T UpdateYes)) { return }
    $arguments = '-NoProfile -ExecutionPolicy Bypass -File "{0}" -InstallFolder "{1}" -Tag {2}' -f $updater, $PSScriptRoot, $release.tag_name
    Start-Process powershell.exe -ArgumentList $arguments -WorkingDirectory (Split-Path -Parent $PSScriptRoot) -WindowStyle Normal
    exit 0
}

if ($Mode -eq 'Library') { return }

try {
    if ($Mode -eq 'Shortcut') {
        $name = Add-LaunchShortcut
        if ($name) { Write-Output $name }
        exit 0
    }
    Get-ChildItem Env: | Where-Object Name -Match '^(ACCOUNT_\d+_|CONFIG_)' | ForEach-Object {
        Remove-Item -LiteralPath ("Env:" + $_.Name)
    }
    $emails = @(Read-AccountEmails $PSScriptRoot)
    if ($Mode -in 'Launch', 'Check') {
        if ($Mode -eq 'Launch') { Offer-GitHubUpdate }
        Confirm-Build
        if ($Mode -eq 'Launch' -and -not (Test-ManualSignInBuild)) { throw (T MissingBuild) }
        if ($emails.Count -notin 1, 2) { throw (T SetupFirst) }
        if (-not (Test-Node)) { throw (T MissingNode) }
        $sessions = @(Read-Sessions)
        foreach ($email in $emails) {
            foreach ($platform in $platforms) {
                if (-not (Test-Session $sessions $email $platform)) {
                    throw (T MissingLogin $email (T $platform))
                }
            }
        }
        Write-Host (T SessionsReady $emails.Count) -ForegroundColor Green
        if ($Mode -eq 'Check') { exit 0 }
        $emails | ForEach-Object { Write-Host "  $_" }
        $prompt = if ($emails.Count -eq 1) { T StartPromptOne } else { T StartPrompt }
        $choice = Read-Host $prompt
        if ($choice -eq 'R' -or ($choice -eq 'A' -and $emails.Count -eq 1)) {
            $setup = Join-Path $PSScriptRoot 'Rewards Setup.ps1'
            if (Test-Path -LiteralPath $setup -PathType Leaf) {
                $setupMode = if ($choice -eq 'A') { '-AddAccount' } else { '-Reconnect' }
                & powershell.exe -NoProfile -STA -ExecutionPolicy Bypass -File $setup $setupMode -PreviewLanguage $Language
                exit $LASTEXITCODE
            }
            throw (T SetupFirst)
        }
        if ($choice -cne (T StartWord)) { exit 0 }
        $env:REWARDS_LAUNCHER_LANGUAGE = $Language
        & npm.cmd start
        $runStatus = $LASTEXITCODE
        Write-Host (T ExitStatus $runStatus)
        [void](Read-Host (T Close))
        exit $runStatus
    }

    Write-Host (T SetupTitle $displayVersion) -ForegroundColor Cyan
    if ($Mode -eq 'Link') {
        Confirm-Build
        if ($emails.Count -notin 1, 2) { throw (T SetupFirst) }
        if (-not (Test-Node)) { throw (T MissingNode) }
    } else {
        Write-Host (T AccountStep) -ForegroundColor Cyan
        if ($emails.Count -eq 0) {
            if ($Mode -in 'Update', 'Prepare') {
                if (-not $PreviousFolder) { $PreviousFolder = Select-PreviousFolder }
                if (-not $PreviousFolder) { exit 0 }
                $emails = @(Read-AccountEmails $PreviousFolder)
                if ($emails.Count -notin 1, 2) { throw (T ChooseOld) }
                Write-Host (T Imported $emails.Count)
            } else {
                do { $count = Read-Host (T AccountCount) }
                until ($count -in '1', '2')
                for ($slot = 1; $slot -le [int]$count; $slot++) {
                    do {
                        $email = (Read-Host (T AskEmail $slot)).Trim()
                        $valid = $email -match $emailPattern -and $emails -notcontains $email
                        if (-not $valid) { Write-Host (T BadEmail) }
                    } until ($valid)
                    $emails += $email
                }
            }
            Save-Settings $emails
        }
        if ($emails.Count -notin 1, 2) { throw (T NeedAccounts) }
        if (-not (Test-Path -LiteralPath 'config.json' -PathType Leaf)) { New-Configuration $emails.Count }
        Write-Host (T Accounts)
        $emails | ForEach-Object { Write-Host "  $_" }

        Write-Host (T NodeStep) -ForegroundColor Cyan
        Ensure-Node
        & npm.cmd ci --include=dev --no-audit --no-fund
        if ($LASTEXITCODE -ne 0) { throw (T DependenciesFailed) }
        Write-Host (T BuildStep) -ForegroundColor Cyan
        & npm.cmd run install:browser
        if ($LASTEXITCODE -ne 0) { throw (T ChromiumFailed) }
        & npm.cmd run build
        if ($LASTEXITCODE -ne 0) { throw (T BuildFailed) }
        Confirm-Build
        if ($Mode -eq 'Prepare') {
            Write-Host (T BuildReady) -ForegroundColor Green
            exit 0
        }
    }

    Write-Host (T LinkStep) -ForegroundColor Cyan
    $sessions = @(Read-Sessions)
    $hasMissingSession = $false
    foreach ($email in $emails) {
        foreach ($platform in $platforms) {
            if (-not (Test-Session $sessions $email $platform)) { $hasMissingSession = $true }
        }
    }
    $refresh = -not $hasMissingSession -and (Read-Host (T Resume)) -eq 'R'
    $step = 0
    $total = $emails.Count * $platforms.Count
    foreach ($email in $emails) {
        foreach ($platform in $platforms) {
            $step++
            Write-Host (T LoginStep $step $total (T $platform) $email) -ForegroundColor Cyan
            if (-not $refresh -and (Test-Session $sessions $email $platform)) {
                Write-Host (T AlreadySaved)
                continue
            }
            Write-Host (T MicrosoftSignIn)
            Write-Host (T KeepOpen)
            if ((Read-Host (T OpenBrowser (T $platform))) -eq 'Q') { exit 0 }
            & node.exe 'scripts/main/manualLogin.js' --email $email --platform $platform --fresh
            if ($LASTEXITCODE -ne 0 -or -not (Test-Session @(Read-Sessions) $email $platform)) {
                throw (T LoginFailed)
            }
            Write-Host (T LoginSaved) -ForegroundColor Green
        }
    }

    Write-Host (T ShortcutStep) -ForegroundColor Cyan
    $createdName = Add-LaunchShortcut
    Write-Host (T Complete) -ForegroundColor Green
    if ($createdName) {
        Write-Host (T FindShortcut $createdName)
    } else {
        Write-Host (T ShortcutTaken)
    }
    Write-Host (T InstallFolder $PSScriptRoot)
    Write-Host (T LaunchHint)
    [void](Read-Host (T CloseSetup))
} catch {
    Write-Host $_.Exception.Message -ForegroundColor Red
    exit 1
}
