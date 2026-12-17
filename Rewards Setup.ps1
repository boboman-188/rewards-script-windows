param(
    [string]$PreviewFile,
    [ValidateSet('Welcome', 'Account', 'Login')]
    [string]$PreviewPage = 'Welcome',
    [ValidateSet('en', 'fr')]
    [string]$PreviewLanguage = 'en',
    [switch]$Reconnect,
    [switch]$AddAccount
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Windows.Forms,System.Drawing
[Windows.Forms.Application]::EnableVisualStyles()
. (Join-Path $PSScriptRoot 'Rewards.ps1') -Mode Library -Language en

$copy = @{
    en = @{
        Step1='Step 1 of 3'; Step2='Step 2 of 3'; Step3='Step 3 of 3'
        Accounts='Add your Microsoft account'; AccountHelp='Enter your email address. You will sign in on Microsoft''s website later.'
        First='Microsoft email address'; Second='Second Microsoft email address'; AddSecond='Add a second account'
        Continue='Review email addresses'; Invalid='Enter a valid email address for each account.'; Different='Enter two different email addresses.'
        Review='Check your email addresses'; ReviewHelp='Make sure these match the Microsoft accounts you plan to sign in with.'
        AddAccountTitle='Add a second account'; AddAccountHelp='Your first account stays active. We''ll add the second after its mobile and desktop sign-ins are saved.'
        AccountChanged='The existing account settings changed. Close setup and reopen the launcher.'
        Edit='Edit email addresses'; Confirm='Install and continue'
        Install='Installing Rewards'; Wait='Keep this window open. The first download may take a few minutes.'
        NodeMissing='Node.js needs to be installed first.'; NodeHelp='Click Install Node.js and follow any Windows prompts. Setup will continue when it''s ready.'
        NodeButton='Install Node.js'; Download='Open Node.js download'; CheckAgain='I installed Node.js'; NodeWeb='Choose the LTS Windows Installer (.msi). After it finishes, return here and click “I installed Node.js”.'
        NodeStage='Installing Node.js…'; Packages='Downloading the required files…'; Browser='Downloading the browser…'; Build='Preparing Rewards…'
        Retry='Try again'; InstallError='“{0}” failed (exit code {1}). Open the details to see what happened, or try again.'; Details='View error details'
        NoExitCode='Windows did not report whether this step succeeded. Please try again.'
        LogOutput='Command output'; LogErrors='Warnings and errors'
        SignIn='Sign in to Microsoft'; SignInNumber='Sign-in {0} of {1} · {2}'; SignInHelp='Click the button to open the browser. Sign in with the address shown below and leave the Rewards page open. Setup will continue when the browser closes.'
        Open='Open {0} sign-in'; Mobile='mobile'; Desktop='desktop'; Later='Finish later'; Waiting='Waiting for Microsoft sign-in'; WaitingHelp='Finish signing in in the browser. You can close the browser to try again.'
        SignInError='This sign-in wasn''t saved. Click the button to reopen the browser.'; Locked='Finish this step or close the sign-in browser first.'
        Done='You''re all set'; DoneHint='Open “{0}” from the Windows Start menu whenever you want to run Rewards. Setup is complete.'
        DoneNoLink='Open Start Rewards.cmd from the installation folder whenever you want to run Rewards.'
        Finish='Finish'; OpenFolder='Open installation folder'
        SignInAgain='Sign in again'; RenewTitle='Refresh your sign-ins'
        RenewHelp='If Rewards keeps asking for a password, sign in again on mobile and desktop. Setup replaces each saved sign-in after the new one succeeds.'
        AllSaved='Your sign-ins are saved'; SavedHelp='Finish setup if everything works. If Rewards gets stuck signing in, choose Sign in again.'
    }
    fr = @{
        Step1='Étape 1 sur 3'; Step2='Étape 2 sur 3'; Step3='Étape 3 sur 3'
        Accounts='Ajoutez votre compte Microsoft'; AccountHelp='Saisissez votre adresse e-mail. Vous vous connecterez ensuite sur le site de Microsoft.'
        First='Adresse e-mail Microsoft'; Second='Adresse e-mail du deuxième compte'; AddSecond='Ajouter un deuxième compte'
        Continue='Vérifier les adresses'; Invalid='Saisissez une adresse e-mail valide pour chaque compte.'; Different='Saisissez deux adresses différentes.'
        Review='Vérifiez vos adresses e-mail'; ReviewHelp='Vérifiez que ces adresses correspondent aux comptes Microsoft que vous utiliserez.'
        AddAccountTitle='Ajoutez un deuxième compte'; AddAccountHelp='Votre premier compte reste actif. Le second sera ajouté après les connexions mobile et ordinateur.'
        AccountChanged='La configuration des comptes a changé. Fermez cette fenêtre et rouvrez le lanceur.'
        Edit='Modifier les adresses'; Confirm='Installer et continuer'
        Install='Installation de Rewards'; Wait='Gardez cette fenêtre ouverte. Le premier téléchargement peut prendre quelques minutes.'
        NodeMissing='Il faut d''abord installer Node.js.'; NodeHelp='Cliquez sur Installer Node.js et suivez les instructions de Windows. L''installation reprendra ensuite.'
        NodeButton='Installer Node.js'; Download='Télécharger Node.js'; CheckAgain='J''ai installé Node.js'; NodeWeb='Choisissez le programme d''installation Windows LTS (.msi). Ensuite, revenez et cliquez sur « J''ai installé Node.js ».'
        NodeStage='Installation de Node.js…'; Packages='Téléchargement des fichiers…'; Browser='Téléchargement du navigateur…'; Build='Préparation de Rewards…'
        Retry='Réessayer'; InstallError='L''étape « {0} » a échoué (code {1}). Consultez les détails ou réessayez.'; Details='Afficher les détails'
        NoExitCode='Windows n''a pas indiqué si cette étape avait réussi. Réessayez.'
        LogOutput='Sortie de la commande'; LogErrors='Avertissements et erreurs'
        SignIn='Connectez-vous à Microsoft'; SignInNumber='Connexion {0} sur {1} · {2}'; SignInHelp='Cliquez pour ouvrir le navigateur. Connectez-vous avec l''adresse ci-dessous et laissez la page Rewards ouverte. L''installation reprendra à la fermeture du navigateur.'
        Open='Ouvrir la connexion {0}'; Mobile='mobile'; Desktop='sur ordinateur'; Later='Terminer plus tard'; Waiting='Connexion Microsoft en cours'; WaitingHelp='Terminez la connexion dans le navigateur. Pour réessayer, fermez le navigateur.'
        SignInError='La connexion n''a pas été enregistrée. Cliquez pour rouvrir le navigateur.'; Locked='Terminez cette étape ou fermez d''abord le navigateur de connexion.'
        Done='Tout est prêt'; DoneHint='Ouvrez « {0} » dans le menu Démarrer de Windows chaque fois que vous voulez lancer Rewards. L''installation est terminée.'
        DoneNoLink='Ouvrez Start Rewards.cmd dans le dossier d''installation chaque fois que vous voulez lancer Rewards.'
        Finish='Terminer'; OpenFolder='Ouvrir le dossier d''installation'
        SignInAgain='Se reconnecter'; RenewTitle='Renouvelez vos connexions'
        RenewHelp='Si Rewards redemande votre mot de passe en boucle, reconnectez-vous en mode mobile et ordinateur. Chaque connexion est remplacée après validation.'
        AllSaved='Vos connexions sont enregistrées'; SavedHelp='Terminez si tout fonctionne. Si Rewards tourne en boucle à la connexion, cliquez sur Se reconnecter.'
    }
}

$script:uiLanguage = 'en'
$script:job = $null
$script:accounts = @()
$script:accountDraft = @()
$script:loginQueue = @()
$script:loginIndex = 0
$script:progress = 0
$script:logs = $null
$background = [Drawing.ColorTranslator]::FromHtml('#F6F8FC')
$ink = [Drawing.ColorTranslator]::FromHtml('#17223B')
$muted = [Drawing.ColorTranslator]::FromHtml('#455470')
$accent = [Drawing.ColorTranslator]::FromHtml('#1256C3')
$warning = [Drawing.ColorTranslator]::FromHtml('#A32626')

function U([string]$Key) { $copy[$script:uiLanguage][$Key] -f $args }

$form = New-Object Windows.Forms.Form
$form.Text = 'Rewards Setup'
$form.ClientSize = [Drawing.Size]::new(612, 516)
$form.StartPosition = 'CenterScreen'
$form.FormBorderStyle = 'FixedDialog'
$form.MaximizeBox = $false
$form.BackColor = $background
$form.Font = [Drawing.Font]::new('Segoe UI', 11)
$form.ForeColor = $ink
$form.AutoScaleMode = 'Dpi'
$form.TopMost = $false

function Add-Label([string]$Text, [int]$X, [int]$Y, [int]$Width, [int]$Height, [float]$Size = 11, $Color = $ink) {
    $item = New-Object Windows.Forms.Label
    $item.Text = $Text
    $item.ForeColor = $Color
    $item.Font = [Drawing.Font]::new('Segoe UI', $Size)
    $item.SetBounds($X, $Y, $Width, $Height)
    $form.Controls.Add($item)
    $item
}

function Add-Button([string]$Text, [int]$X, [int]$Y, [int]$Width, [scriptblock]$Action, [switch]$Primary, [switch]$NoEnter) {
    $button = New-Object Windows.Forms.Button
    $button.Text = $Text
    $button.SetBounds($X, $Y, $Width, 49)
    $button.FlatStyle = 'Flat'
    $button.FlatAppearance.BorderColor = $accent
    if ($Primary) {
        $button.BackColor = $accent
        $button.ForeColor = [Drawing.Color]::White
    } else {
        $button.BackColor = [Drawing.Color]::White
        $button.ForeColor = $accent
    }
    $button.Add_Click($Action)
    $form.Controls.Add($button)
    if ($Primary -and -not $NoEnter) { $form.AcceptButton = $button }
}

function Show-Page([string]$Title, [string]$Description, [int]$Percent, [string]$Step = '') {
    $form.AcceptButton = $null
    foreach ($control in @($form.Controls)) { $control.Dispose() }
    $form.Controls.Clear()
    [void](Add-Label 'Rewards Setup' 35 26 360 28 11 $accent)
    [void](Add-Label $Step 448 26 136 28 10 $muted)
    $bar = New-Object Windows.Forms.ProgressBar
    $bar.SetBounds(38, 63, 536, 9)
    $bar.Value = $Percent
    $form.Controls.Add($bar)
    [void](Add-Label $Title 35 97 545 74 23)
    [void](Add-Label $Description 37 170 540 78 11 $muted)
}

function Set-Language([string]$Choice) {
    $script:uiLanguage = $Choice
    $script:messages = $translations[$Choice]
    Set-Content -LiteralPath $languageFile -Value $Choice -Encoding Ascii
    Show-AccountPage
}

function Show-AccountPage {
    if ($AddAccount) { Show-Page (U AddAccountTitle) (U AddAccountHelp) 10 (U Step1) }
    else { Show-Page (U Accounts) (U AccountHelp) 10 (U Step1) }
    $saved = if ($accountDraft.Count) { $accountDraft } else { @(Read-AccountEmails $PSScriptRoot) }
    $saved = @($saved)
    [void](Add-Label (U First) 37 250 530 26)
    $script:firstBox = New-Object Windows.Forms.TextBox
    $firstBox.SetBounds(39, 279, 533, 33)
    $firstBox.MaxLength = 254
    if ($saved.Count -ge 1) { $firstBox.Text = $saved[0] }
    $firstBox.ReadOnly = [bool]$AddAccount
    $form.Controls.Add($firstBox)

    $script:secondToggle = New-Object Windows.Forms.CheckBox
    $secondToggle.Text = U AddSecond
    $secondToggle.SetBounds(39, 321, 533, 29)
    $secondToggle.Checked = $AddAccount -or $saved.Count -eq 2
    $secondToggle.Enabled = -not $AddAccount
    $form.Controls.Add($secondToggle)
    $script:secondLabel = Add-Label (U Second) 37 354 530 26
    $script:secondBox = New-Object Windows.Forms.TextBox
    $secondBox.SetBounds(39, 383, 533, 33)
    $secondBox.MaxLength = 254
    if ($saved.Count -eq 2) { $secondBox.Text = $saved[1] }
    $form.Controls.Add($secondBox)
    $secondLabel.Visible = $secondToggle.Checked
    $secondBox.Visible = $secondToggle.Checked
    $secondToggle.Add_CheckedChanged({
        $secondLabel.Visible = $this.Checked
        $secondBox.Visible = $this.Checked
        Update-AccountValidation
    })
    $script:validation = Add-Label '' 37 419 530 25 10 $warning
    Add-Button (U Continue) 301 452 271 { Review-GuiAccounts } -Primary
    $script:accountContinue = $form.AcceptButton
    $firstBox.Add_TextChanged({ Update-AccountValidation })
    $secondBox.Add_TextChanged({ Update-AccountValidation })
    Update-AccountValidation
    if ($AddAccount) { [void]$secondBox.Focus() }
    else { [void]$firstBox.Focus() }
}

function Read-AccountDraft {
    $firstBox.Text.Trim()
    if ($secondToggle.Checked) { $secondBox.Text.Trim() }
}

function Get-AccountError([string[]]$Emails) {
    if ($Emails.Count -notin 1, 2) { return 'Invalid' }
    if ($AddAccount -and $Emails.Count -ne 2) { return 'Invalid' }
    foreach ($email in $Emails) {
        if ([string]::IsNullOrWhiteSpace($email) -or $email.Length -gt 254 -or
            $email -notmatch $emailPattern -or $email -match '\.\.|^\.|\.@') {
            return 'Invalid'
        }
    }
    if ($Emails.Count -eq 2 -and $Emails[0] -eq $Emails[1]) { return 'Different' }
}

function Update-AccountValidation {
    $errorKey = Get-AccountError @(Read-AccountDraft)
    $accountContinue.Enabled = -not $errorKey
    $accountContinue.BackColor = if ($errorKey) { [Drawing.Color]::Gainsboro } else { $accent }
    $accountContinue.FlatAppearance.BorderColor = $accountContinue.BackColor
    $form.AcceptButton = if ($accountContinue.Enabled) { $accountContinue } else { $null }
    $validation.Text = if ($errorKey) { U $errorKey } else { '' }
}

function Review-GuiAccounts {
    $chosen = @(Read-AccountDraft)
    if (Get-AccountError $chosen) {
        Update-AccountValidation
        return
    }
    $script:accountDraft = $chosen
    Show-Page (U Review) (U ReviewHelp) 16 (U Step1)
    for ($i = 0; $i -lt $chosen.Count; $i++) {
        $label = if ($i -eq 0) { U First } else { U Second }
        [void](Add-Label $label 37 (245 + $i * 82) 530 27 11 $muted)
        [void](Add-Label $chosen[$i] 37 (274 + $i * 82) 530 57 16)
    }
    Add-Button (U Edit) 38 447 241 { Show-AccountPage }
    Add-Button (U Confirm) 301 447 271 { Save-GuiAccounts } -Primary -NoEnter
}

function Save-GuiAccounts {
    try {
        $chosen = $accountDraft
        if (Get-AccountError $chosen) { Show-AccountPage; return }
        $script:accounts = $chosen
        if ($AddAccount) {
            # Only the sign-in subprocess sees account 2 until both sessions are ready.
            $env:ACCOUNT_2_EMAIL = $chosen[1]
            $env:ACCOUNT_2_SAVE_FINGERPRINT_MOBILE = 'true'
            $env:ACCOUNT_2_SAVE_FINGERPRINT_DESKTOP = 'true'
            Confirm-Build
            Begin-SignIns
            return
        }
        Save-Settings $chosen
        if (-not (Test-Path -LiteralPath 'config.json' -PathType Leaf)) {
            New-Configuration $chosen.Count
        } else {
            $settings = Get-Content -LiteralPath 'config.json' -Raw | ConvertFrom-Json
            if ($settings.clusters -ne $chosen.Count) {
                $settings.clusters = $chosen.Count
                $settings | ConvertTo-Json -Depth 20 | Set-Content -LiteralPath 'config.json' -Encoding Ascii
            }
        }
        Begin-Installation
    } catch { Show-ErrorPage $_.Exception.Message { Show-AccountPage } }
}

function Refresh-NodePath {
    $nodeFolder = Join-Path $env:ProgramFiles 'nodejs'
    if ((-not (Test-Node)) -and (Test-Path -LiteralPath (Join-Path $nodeFolder 'node.exe') -PathType Leaf)) {
        $env:Path = "$nodeFolder;$env:Path"
    }
}

function Begin-Installation {
    Refresh-NodePath
    if (-not (Test-Node)) { Show-NodePage; return }
    $readyFiles = @('dist\index.js', 'node_modules\patchright\package.json')
    $browserReady = Test-Path -LiteralPath '.chromium' -PathType Container
    if ($browserReady) {
        $browserReady = [bool](Get-ChildItem -LiteralPath '.chromium' -Filter chrome.exe -File -Recurse | Select-Object -First 1)
    }
    if ($browserReady -and -not ($readyFiles | Where-Object { -not (Test-Path -LiteralPath $_ -PathType Leaf) })) {
        if (Test-ManualSignInBuild) { Begin-SignIns }
        else { Start-InstallStep 2 }
        return
    }
    Start-InstallStep 0
}

function Show-NodePage([switch]$Manual) {
    $winget = Get-Command winget.exe -ErrorAction SilentlyContinue
    if ($Manual -or -not $winget) {
        Show-Page (U NodeMissing) (U NodeWeb) 20 (U Step2)
        Add-Button (U Download) 38 447 241 { Start-Process 'https://nodejs.org/en/download' }
        Add-Button (U CheckAgain) 301 447 271 { Begin-Installation } -Primary
        return
    }
    Show-Page (U NodeMissing) (U NodeHelp) 20 (U Step2)
    Add-Button (U Download) 38 447 241 { Show-NodePage -Manual }
    Add-Button (U NodeButton) 301 447 271 {
        Show-Page (U NodeStage) (U Wait) 24 (U Step2)
        Start-Task (Get-Command winget.exe).Source 'install --id OpenJS.NodeJS.LTS --exact --source winget --interactive --accept-source-agreements' 'node' 0
    } -Primary -NoEnter
}

$installSteps = @(
    @{ Key='Packages'; Percent=30; Arguments='/d /c npm.cmd ci --include=dev --no-audit --no-fund' }
    @{ Key='Browser'; Percent=48; Arguments='/d /c npm.cmd run install:browser' }
    @{ Key='Build'; Percent=64; Arguments='/d /c npm.cmd run build' }
)

function Start-InstallStep([int]$Index) {
    if ($Index -ge $installSteps.Count) {
        Confirm-Build
        Begin-SignIns
        return
    }
    $step = $installSteps[$Index]
    Show-Page (U Install) (U Wait) $step.Percent (U Step2)
    [void](Add-Label (U $step.Key) 37 272 530 37 15 $accent)
    Start-Task $env:ComSpec $step.Arguments 'install' $Index
}

function Begin-SignIns([switch]$Refresh) {
    $sessions = @(Read-Sessions)
    $emailsToLink = if ($AddAccount) { @($accounts[1]) } else { $accounts }
    $script:loginQueue = @(
        foreach ($email in $emailsToLink) {
            foreach ($platform in $platforms) {
                [pscustomobject]@{
                    Email=$email
                    Platform=$platform
                    Complete=(-not $Refresh -and (Test-Session $sessions $email $platform))
                }
            }
        }
    )
    $script:loginIndex = 0
    if (-not $AddAccount -and -not ($loginQueue | Where-Object { -not $_.Complete })) {
        Show-Page (U AllSaved) (U SavedHelp) 95 (U Step3)
        Add-Button (U SignInAgain) 38 447 241 { Show-RenewSignIns }
        Add-Button (U Finish) 301 447 271 { Show-Complete } -Primary
        return
    }
    Show-NextLogin
}

function Show-RenewSignIns {
    Show-Page (U RenewTitle) (U RenewHelp) 75 (U Step3)
    Add-Button (U Later) 38 447 241 { $form.Close() }
    Add-Button (U SignInAgain) 301 447 271 { Begin-SignIns -Refresh } -Primary -NoEnter
}

function Show-NextLogin([switch]$Retry) {
    while ($loginIndex -lt $loginQueue.Count -and $loginQueue[$loginIndex].Complete) { $script:loginIndex++ }
    if ($loginIndex -eq $loginQueue.Count) {
        if ($AddAccount) { Save-SecondAccount }
        Show-Complete
        return
    }
    $entry = $loginQueue[$loginIndex]
    $kind = U $entry.Platform
    $script:progress = 75 + [int](23 * $loginIndex / $loginQueue.Count)
    Show-Page (U SignIn) (U SignInHelp) $progress (U Step3)
    [void](Add-Label (U SignInNumber ($loginIndex + 1) $loginQueue.Count $kind) 37 257 530 34 14 $accent)
    [void](Add-Label $entry.Email 37 301 530 57 16)
    if ($Retry) { [void](Add-Label (U SignInError) 37 385 535 49 11 $warning) }
    Add-Button (U Later) 38 447 241 { $form.Close() }
    Add-Button (U Open $kind) 301 447 271 {
        $entry = $loginQueue[$loginIndex]
        Show-Page (U Waiting) (U WaitingHelp) $progress (U Step3)
        [void](Add-Label $entry.Email 37 280 530 57 16)
        $arguments = 'scripts/main/manualLogin.js --email {0} --platform {1} --fresh' -f $entry.Email, $entry.Platform
        Start-Task (Get-Command node.exe).Source $arguments 'login' $loginIndex
    } -Primary -NoEnter
}

function Save-SecondAccount {
    $saved = @(Read-AccountEmails $PSScriptRoot)
    if ($saved.Count -ne 1 -or $saved[0] -ne $accounts[0] -or
        (Select-String -LiteralPath '.env' -Pattern '^\s*ACCOUNT_2_' -Quiet)) { throw (U AccountChanged) }
    $config = Get-Content -LiteralPath 'config.json' -Raw | ConvertFrom-Json
    $originalConfig = [IO.File]::ReadAllBytes((Join-Path $PSScriptRoot 'config.json'))
    $config.clusters = 2
    [IO.File]::WriteAllText((Join-Path $PSScriptRoot 'config.json'), ($config | ConvertTo-Json -Depth 20))
    try {
        $entry = [Environment]::NewLine + ('ACCOUNT_2_EMAIL={0}' -f $accounts[1]) + [Environment]::NewLine +
            'ACCOUNT_2_SAVE_FINGERPRINT_MOBILE=true' + [Environment]::NewLine +
            'ACCOUNT_2_SAVE_FINGERPRINT_DESKTOP=true' + [Environment]::NewLine
        [IO.File]::AppendAllText((Join-Path $PSScriptRoot '.env'), $entry)
    } catch {
        [IO.File]::WriteAllBytes((Join-Path $PSScriptRoot 'config.json'), $originalConfig)
        throw
    }
}

function Show-Complete {
    $name = Add-LaunchShortcut
    $hint = if ($name) { U DoneHint $name } else { U DoneNoLink }
    Show-Page (U Done) $hint 100 (U Step3)
    Add-Button (U OpenFolder) 38 447 241 { Start-Process explorer.exe -ArgumentList ('"{0}"' -f $PSScriptRoot) }
    Add-Button (U Finish) 301 447 271 { $form.Close() } -Primary
}

function Show-ErrorPage([string]$ErrorText, [scriptblock]$Retry) {
    Show-Page (U Retry) $ErrorText 35 (U Step2)
    if ($logs) {
        Add-Button (U Details) 38 447 241 { Show-TaskDetails }
    }
    Add-Button (U Retry) 301 447 271 $Retry -Primary
}

function Show-TaskDetails {
    $details = New-Object Windows.Forms.Form
    try {
        $details.Text = U Details
        $details.StartPosition = 'CenterParent'
        $details.ClientSize = [Drawing.Size]::new(700, 420)
        $textBox = New-Object Windows.Forms.TextBox
        $textBox.Multiline = $true
        $textBox.ReadOnly = $true
        $textBox.ScrollBars = 'Both'
        $textBox.Dock = 'Fill'
        $textBox.Font = [Drawing.Font]::new('Consolas', 10)
        $lines = foreach ($stream in 'LogOutput', 'LogErrors') {
            U $stream
            $path = $logs[$stream]
            if (Test-Path -LiteralPath $path -PathType Leaf) { Get-Content -LiteralPath $path -Tail 100 }
            ''
        }
        $textBox.Lines = [string[]]$lines
        $details.Controls.Add($textBox)
        [void]$details.ShowDialog($form)
    } finally { $details.Dispose() }
}

function Start-Task([string]$File, [string]$Arguments, [string]$Kind, [int]$Index) {
    try {
        $stdout = Join-Path $PSScriptRoot '.setup-output.log'
        $stderr = Join-Path $PSScriptRoot '.setup-error.log'
        $script:logs = @{ LogOutput=$stdout; LogErrors=$stderr }
        $started = Start-Process -FilePath $File -ArgumentList $Arguments -WorkingDirectory $PSScriptRoot -WindowStyle Hidden -PassThru -RedirectStandardOutput $stdout -RedirectStandardError $stderr
        # Keep the native handle open so Windows PowerShell can read ExitCode after the child exits.
        [void]$started.Handle
        $script:job = @{ Process=$started; Kind=$Kind; Index=$Index }
        $timer.Start()
    } catch { Show-ErrorPage $_.Exception.Message { Begin-Installation } }
}

$timer = New-Object Windows.Forms.Timer
$timer.Interval = 350
$timer.Add_Tick({
    if (-not $job.Process.HasExited) { return }
    $timer.Stop()
    $status = $job.Process.ExitCode
    $kind = $job.Kind
    $index = $job.Index
    $script:job = $null
    try {
        switch ($kind) {
            'node' {
                Refresh-NodePath
                if (Test-Node) { Begin-Installation } else { Show-NodePage -Manual }
            }
            'install' {
                if ($status -eq 0) { Start-InstallStep ($index + 1) }
                else {
                    $script:retryInstallIndex = $index
                    $failure = if ($null -eq $status) { U NoExitCode } else { U InstallError (U $installSteps[$index].Key) $status }
                    Show-ErrorPage $failure { Start-InstallStep $retryInstallIndex }
                }
            }
            'login' {
                $entry = $loginQueue[$index]
                if ($status -eq 0 -and (Test-Session @(Read-Sessions) $entry.Email $entry.Platform)) {
                    $entry.Complete = $true
                    Show-NextLogin
                } else { Show-NextLogin -Retry }
            }
        }
    } catch { Show-ErrorPage $_.Exception.Message { Begin-Installation } }
})
$form.Add_FormClosing({
    if ($job) {
        $_.Cancel = $true
        [void][Windows.Forms.MessageBox]::Show($form, (U Locked), 'Rewards Setup')
    }
})
$form.Add_Shown({ $form.Activate() })

Get-ChildItem Env: | Where-Object Name -Match '^(ACCOUNT_\d+_|CONFIG_)' | ForEach-Object {
    Remove-Item -LiteralPath ("Env:" + $_.Name)
}
Show-Page 'Choose your language' 'Choisissez votre langue' 0
Add-Button 'English' 38 277 536 { Set-Language en } -Primary
Add-Button 'Français' 38 344 536 { Set-Language fr }
if ($Reconnect) {
    $script:uiLanguage = $PreviewLanguage
    $script:messages = $translations[$uiLanguage]
    $script:accounts = @(Read-AccountEmails $PSScriptRoot)
    if ($accounts.Count -in 1, 2) { Show-RenewSignIns }
}
if ($AddAccount) {
    $script:uiLanguage = $PreviewLanguage
    $script:messages = $translations[$uiLanguage]
    $existing = @(Read-AccountEmails $PSScriptRoot)
    if ($existing.Count -ne 1) { throw (U AccountChanged) }
    Show-AccountPage
}
if ($PreviewFile) {
    $script:uiLanguage = $PreviewLanguage
    switch ($PreviewPage) {
        'Account' { Show-AccountPage }
        'Login' {
            $script:loginQueue = @(
                [pscustomobject]@{Email='alex@example.com'; Platform='mobile'; Complete=$false}
                [pscustomobject]@{Email='alex@example.com'; Platform='desktop'; Complete=$false}
            )
            Show-NextLogin
        }
    }
    $form.ShowInTaskbar = $false
    $form.Opacity = 0
    $form.Show()
    [Windows.Forms.Application]::DoEvents()
    $bitmap = [Drawing.Bitmap]::new($form.Width, $form.Height)
    try {
        $form.DrawToBitmap($bitmap, [Drawing.Rectangle]::new(0, 0, $bitmap.Width, $bitmap.Height))
        $bitmap.Save($PreviewFile)
    } finally { $bitmap.Dispose(); $form.Dispose() }
} else {
    [void]$form.ShowDialog()
}
