<#
.SYNOPSIS
    Stops the "Get an app to open this 'ms-gamebar' link" popup.

.DESCRIPTION
    Windows shows the popup when something (a game, Win+G, a controller's Xbox
    button) opens a Game Bar link and Game Bar has been removed. This script
    registers a handler for those links that does nothing, and turns off the
    settings that trigger them. Changes apply to the current user only and do
    not need administrator rights.

.PARAMETER Undo
    Reverts the changes made by this script.
#>
[CmdletBinding()]
param([switch]$Undo)

# A child scope, so that 'irm | iex' leaves nothing behind in the caller's shell.
& {

$ErrorActionPreference = 'Stop'

$protocols = 'ms-gamebar', 'ms-gamebarservices', 'ms-gamingoverlay'
$settings = @(
    @{ Path = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\GameDVR'; Name = 'AppCaptureEnabled' }
    @{ Path = 'HKCU:\System\GameConfigStore'; Name = 'GameDVR_Enabled' }
    @{ Path = 'HKCU:\Software\Microsoft\GameBar'; Name = 'UseNexusForGameBarEnabled' }
)
$classes = 'HKCU:\Software\Classes'
$backup = 'HKCU:\Software\BlockGameBarPopup'
$marker = 'BlockGameBarPopup'
# systray.exe ships with Windows and exits immediately without showing anything.
$handler = '"{0}\System32\systray.exe"' -f $env:SystemRoot

function Get-Value($Path, $Name) {
    if (Test-Path $Path) { (Get-Item $Path).GetValue($Name, $null) }
}

# New-Item -Force wipes an existing key, so only create keys that are missing.
function Initialize-Key($Path) {
    if (-not (Test-Path $Path)) { New-Item -Path $Path -Force | Out-Null }
}

if ($Undo) {
    foreach ($protocol in $protocols) {
        $key = "$classes\$protocol"
        if ($null -ne (Get-Value $key $marker)) {
            Remove-Item -Path $key -Recurse -Force
            Write-Host "Removed handler for ${protocol}:"
        }
    }
    foreach ($s in $settings) {
        $old = Get-Value $backup $s.Name
        if ($null -eq $old) { continue }
        if ($old -eq 'absent') {
            Remove-ItemProperty -Path $s.Path -Name $s.Name -ErrorAction SilentlyContinue
        } else {
            Initialize-Key $s.Path
            Set-ItemProperty -Path $s.Path -Name $s.Name -Value ([int]$old) -Type DWord
        }
        Write-Host "Restored $($s.Name)"
    }
    if (Test-Path $backup) { Remove-Item -Path $backup -Recurse -Force }
    Write-Host 'Done. Changes reverted.'
    return
}

foreach ($protocol in $protocols) {
    $key = "$classes\$protocol"
    $command = "$key\shell\open\command"
    if ((Test-Path $command) -and ($null -eq (Get-Value $key $marker))) {
        Write-Warning "${protocol}: already has a handler for this user, leaving it alone."
        continue
    }
    Initialize-Key $command
    Set-ItemProperty -Path $key -Name '(default)' -Value "URL:$protocol"
    Set-ItemProperty -Path $key -Name 'URL Protocol' -Value ''
    Set-ItemProperty -Path $key -Name 'NoOpenWith' -Value ''
    Set-ItemProperty -Path $key -Name $marker -Value 1 -Type DWord
    Set-ItemProperty -Path $command -Name '(default)' -Value $handler
    Write-Host "Silenced ${protocol}: links"
}

Initialize-Key $backup
foreach ($s in $settings) {
    # Keep the first backup so running the script twice does not overwrite it.
    if ($null -eq (Get-Value $backup $s.Name)) {
        $current = Get-Value $s.Path $s.Name
        if ($null -eq $current) { $current = 'absent' }
        Set-ItemProperty -Path $backup -Name $s.Name -Value "$current" -Type String
    }
    Initialize-Key $s.Path
    Set-ItemProperty -Path $s.Path -Name $s.Name -Value 0 -Type DWord
    Write-Host "Turned off $($s.Name)"
}

if (Get-Command Get-AppxPackage -ErrorAction SilentlyContinue) {
    if (Get-AppxPackage -Name Microsoft.XboxGamingOverlay -ErrorAction SilentlyContinue) {
        Write-Warning 'Xbox Game Bar is still installed, so it may keep handling these links itself.'
    }
}

Write-Host 'Done. Sign out and back in if the popup still appears.'
}
