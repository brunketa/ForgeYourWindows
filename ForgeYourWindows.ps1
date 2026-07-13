# Forge Your Windows!

$principal = New-Object Security.Principal.WindowsPrincipal(
    [Security.Principal.WindowsIdentity]::GetCurrent()
)

$isAdmin = $principal.IsInRole(
    [Security.Principal.WindowsBuiltInRole]::Administrator
)

if (-not $isAdmin) {
    Start-Process powershell.exe `
        -Verb RunAs `
        -ArgumentList @(
        "-NoExit",
        "-NoProfile",
        "-ExecutionPolicy", "Bypass",
        "-File", "`"$PSCommandPath`""
    )

    exit
}

$assetsPath = Join-Path $PSScriptRoot "assets"
$appsPath = Join-Path $assetsPath "apps.json"
$winhanceConfigPath = Join-Path $assetsPath "FYW_Winhance.winhance"

function Ask-YesNo {
    param([string]$Question)

    while ($true) {
        $answer = Read-Host "$Question [y/n]"

        switch ($answer.Trim().ToLower()) {
            "y" { return $true }
            "yes" { return $true }
            "d" { return $true }
            "da" { return $true }

            "n" { return $false }
            "no" { return $false }
            "ne" { return $false }

            default {
                Write-Host "Please enter y/n. I know, very advanced technology." -ForegroundColor Yellow
            }
        }
    }
}

function Set-RegValue {
    param(
        [string]$Path,
        [string]$Name,
        [object]$Value,
        [string]$Type = "DWord"
    )

    try {
        if (-not (Test-Path $Path)) {
            New-Item -Path $Path -Force | Out-Null
        }

        $existing = Get-ItemProperty -Path $Path -Name $Name -ErrorAction SilentlyContinue

        if ($null -ne $existing) {
            Set-ItemProperty -Path $Path -Name $Name -Value $Value -Force
        }
        else {
            New-ItemProperty `
                -Path $Path `
                -Name $Name `
                -Value $Value `
                -PropertyType $Type `
                -Force | Out-Null
        }
    }
    catch {
        throw "Registry write failed for $Path :: $Name. $($_.Exception.Message)"
    }
}

function Invoke-Step {
    param(
        [string]$StepName,
        [scriptblock]$Action
    )

    try {
        & $Action
    }
    catch {
        Write-Host "$StepName failed." -ForegroundColor Red
        Write-Host $_.Exception.Message -ForegroundColor DarkRed
    }
}

function Create-RestorePoint {
    Write-Host "Creating system restore point..." -ForegroundColor Cyan

    try {
        Enable-ComputerRestore -Drive "C:\" -ErrorAction SilentlyContinue
        Checkpoint-Computer -Description "Forge Your Windows! Before Tweaks" -RestorePointType "MODIFY_SETTINGS"

        Write-Host "Restore point created." -ForegroundColor Green
    }
    catch {
        Write-Host "Restore point was not created. Windows may block multiple restore points within 24 hours." -ForegroundColor Yellow
        Write-Host $_.Exception.Message -ForegroundColor DarkYellow
    }
}

function Apply-PrivacyTweaks {
    Write-Host "Applying privacy tweaks..." -ForegroundColor Cyan
    Write-Host "Disabling telemetry, ads, suggestions and web search. Because apparently this needed to be a feature." -ForegroundColor DarkGray

    Set-RegValue "HKLM:\SOFTWARE\Policies\Microsoft\Windows\DataCollection" "AllowTelemetry" 0
    Set-RegValue "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\DataCollection" "AllowTelemetry" 0

    Set-RegValue "HKLM:\SOFTWARE\Policies\Microsoft\Windows\CloudContent" "DisableWindowsConsumerFeatures" 1
    Set-RegValue "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" "ContentDeliveryAllowed" 0
    Set-RegValue "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" "OemPreInstalledAppsEnabled" 0
    Set-RegValue "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" "PreInstalledAppsEnabled" 0
    Set-RegValue "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" "SilentInstalledAppsEnabled" 0
    Set-RegValue "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" "SystemPaneSuggestionsEnabled" 0
    Set-RegValue "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" "SubscribedContent-338387Enabled" 0
    Set-RegValue "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" "SubscribedContent-338388Enabled" 0
    Set-RegValue "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" "SubscribedContent-338389Enabled" 0
    Set-RegValue "HKCU:\Software\Microsoft\Windows\CurrentVersion\ContentDeliveryManager" "SubscribedContent-353698Enabled" 0

    Set-RegValue "HKCU:\Software\Microsoft\Windows\CurrentVersion\Search" "BingSearchEnabled" 0
    Set-RegValue "HKCU:\Software\Microsoft\Windows\CurrentVersion\Search" "CortanaConsent" 0
    Set-RegValue "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search" "DisableWebSearch" 1
    Set-RegValue "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search" "ConnectedSearchUseWeb" 0
    Set-RegValue "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search" "ConnectedSearchUseWebOverMeteredConnections" 0
    Set-RegValue "HKLM:\SOFTWARE\Policies\Microsoft\Windows\Windows Search" "EnableDynamicContentInWSB" 0

    Set-RegValue "HKCU:\Software\Microsoft\Windows\CurrentVersion\AdvertisingInfo" "Enabled" 0
    Set-RegValue "HKCU:\Software\Microsoft\Windows\CurrentVersion\Privacy" "TailoredExperiencesWithDiagnosticDataEnabled" 0

    Set-RegValue "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System" "EnableActivityFeed" 0
    Set-RegValue "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System" "PublishUserActivities" 0
    Set-RegValue "HKLM:\SOFTWARE\Policies\Microsoft\Windows\System" "UploadUserActivities" 0

    Set-RegValue "HKCU:\Software\Microsoft\Siuf\Rules" "NumberOfSIUFInPeriod" 0
    Set-RegValue "HKCU:\Software\Microsoft\Siuf\Rules" "PeriodInNanoSeconds" 0

    Set-RegValue "HKLM:\SOFTWARE\Policies\Microsoft\Dsh" "AllowNewsAndInterests" 0
    Set-RegValue "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "TaskbarDa" 0
    Set-RegValue "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "TaskbarMn" 0

    Write-Host "Privacy tweaks applied." -ForegroundColor Green
}

function Apply-ExplorerTweaks {
    Write-Host "Applying Explorer tweaks..." -ForegroundColor Cyan

    Set-RegValue "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "HideFileExt" 0
    Set-RegValue "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "Hidden" 1
    Set-RegValue "HKCU:\Software\Microsoft\Windows\CurrentVersion\Explorer\Advanced" "ShowSuperHidden" 0

    Stop-Process -Name explorer -Force -ErrorAction SilentlyContinue

    Write-Host "Explorer tweaks applied." -ForegroundColor Green
}

function Enable-DarkMode {
    Write-Host "Enabling dark mode..." -ForegroundColor Cyan

    Set-RegValue "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" "AppsUseLightTheme" 0
    Set-RegValue "HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize" "SystemUsesLightTheme" 0

    Write-Host "Dark mode enabled. Your eyes may now live." -ForegroundColor Green
}

function Disable-FastStartup {
    Write-Host "Disabling Fast Startup..." -ForegroundColor Cyan

    Set-RegValue "HKLM:\SYSTEM\CurrentControlSet\Control\Session Manager\Power" "HiberbootEnabled" 0

    Write-Host "Fast Startup disabled." -ForegroundColor Green
}

function Start-WindowsUpdate {
    Write-Host "Starting Windows Update..." -ForegroundColor Cyan

    try {
        UsoClient StartScan
        Start-Sleep -Seconds 3
        UsoClient StartDownload
        Start-Sleep -Seconds 3
        UsoClient StartInstall

        Start-Process "ms-settings:windowsupdate"

        Write-Host "Windows Update started. Settings opened because Microsoft made automation weird." -ForegroundColor Green
    }
    catch {
        Write-Host "Could not start Windows Update automatically. Opening Settings instead." -ForegroundColor Yellow
        Start-Process "ms-settings:windowsupdate"
    }
}

function Install-WingetApp {
    param($App)

    $wingetArgs = @(
        "install",
        "--id", $App.id,
        "--exact",
        "--silent",
        "--accept-package-agreements",
        "--accept-source-agreements"
    )

    if ($App.source) {
        $wingetArgs += @("--source", $App.source)
    }

    winget @wingetArgs
}

function Install-UrlApp {
    param($App)

    $fileName = [IO.Path]::GetFileName(([Uri]$App.url).AbsolutePath)

    if (-not $fileName) {
        $fileName = "$($App.name).exe"
    }

    $tempFile = Join-Path $env:TEMP $fileName

    Write-Host "Downloading $($App.name)..." -ForegroundColor Cyan

    Invoke-WebRequest `
        -Uri $App.url `
        -OutFile $tempFile `
        -UseBasicParsing

    Write-Host "Running installer for $($App.name)..." -ForegroundColor Cyan

    Start-Process `
        -FilePath $tempFile `
        -Wait
}

function Install-PowerShellApp {
    param($App)

    powershell `
        -NoProfile `
        -ExecutionPolicy Bypass `
        -Command $App.command
}

function Install-AppsFromJson {
    if (-not (Test-Path $appsPath)) {
        Write-Host "apps.json not found: $appsPath" -ForegroundColor Red
        return
    }

    try {
        $apps = Get-Content $appsPath -Raw | ConvertFrom-Json
    }
    catch {
        Write-Host "apps.json is not valid JSON." -ForegroundColor Red
        Write-Host $_.Exception.Message -ForegroundColor DarkRed
        return
    }

    foreach ($app in $apps) {
        if (-not $app.name -or -not $app.type) {
            Write-Host "Skipping invalid app entry. Missing name or type." -ForegroundColor Yellow
            continue
        }

        Write-Host ""
        $shouldInstall = Ask-YesNo "Install $($app.name)?"

        if (-not $shouldInstall) {
            Write-Host "Skipping $($app.name)." -ForegroundColor DarkGray
            continue
        }

        Write-Host "Installing $($app.name)..." -ForegroundColor Cyan

        try {
            switch ($app.type.ToLower()) {
                "winget" {
                    if (-not (Get-Command winget -ErrorAction SilentlyContinue)) {
                        Write-Host "winget was not found. Install App Installer from Microsoft Store." -ForegroundColor Red
                        continue
                    }
                    Install-WingetApp -App $app
                }

                "url" {
                    Install-UrlApp -App $app
                }

                "powershell" {
                    Install-PowerShellApp -App $app
                }

                default {
                    Write-Host "Unknown installer type: $($app.type)" -ForegroundColor Red
                    continue
                }
            }

            Write-Host "$($app.name) completed." -ForegroundColor Green
        }
        catch {
            Write-Host "Failed to install $($app.name)." -ForegroundColor Red
            Write-Host $_.Exception.Message -ForegroundColor DarkRed
        }
    }
}

Clear-Host

Write-Host "=== Forge Your Windows! ===" -ForegroundColor Cyan
Write-Host "Minimal Windows setup without clicking through twenty installers like it's 2009." -ForegroundColor DarkGray
Write-Host ""

if (Test-Path $winhanceConfigPath) {
    Write-Host "Winhance config detected: $winhanceConfigPath" -ForegroundColor DarkGray
    Write-Host "Automatic Winhance config import is not enabled yet. Import it manually from Winhance if needed." -ForegroundColor DarkGray
    Write-Host ""
}

if (Ask-YesNo "Create a System Restore Point?") {
    Invoke-Step "Create restore point" { Create-RestorePoint }
}

if (Ask-YesNo "Apply privacy, ads, Bing and telemetry tweaks?") {
    Invoke-Step "Apply privacy tweaks" { Apply-PrivacyTweaks }
}

if (Ask-YesNo "Apply Explorer tweaks?") {
    Invoke-Step "Apply Explorer tweaks" { Apply-ExplorerTweaks }
}

if (Ask-YesNo "Enable dark mode?") {
    Invoke-Step "Enable dark mode" { Enable-DarkMode }
}

if (Ask-YesNo "Disable Fast Startup?") {
    Invoke-Step "Disable Fast Startup" { Disable-FastStartup }
}

if (Ask-YesNo "Install applications from assets/apps.json?") {
    Invoke-Step "Install applications" { Install-AppsFromJson }
}

if (Ask-YesNo "Start Windows Update?") {
    Invoke-Step "Start Windows Update" { Start-WindowsUpdate }
}

Write-Host ""
Write-Host "Setup completed." -ForegroundColor Green
Write-Host "Restart the PC when everything is done. Windows needs a nap after registry surgery." -ForegroundColor DarkGray

Pause