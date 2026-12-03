<#
.SYNOPSIS
    Uninstalls Trend Micro products silently and lets Microsoft Defender Antivirus
    return to active mode.

.DESCRIPTION
    Deploy via Intune: Devices -> Scripts and remediations -> Platform scripts -> Add (Windows)
      - Run this script using the logged on credentials : No   (runs as SYSTEM)
      - Enforce script signature check                   : No
      - Run script in 64 bit PowerShell Host             : Yes
    Assign to the Windows device group. A platform script runs once per device.

    What it does:
      1. Finds every Trend Micro entry in the Windows uninstall registry (64- and 32-bit)
      2. Uninstalls MSI-based products with msiexec /x /qn, others via QuietUninstallString
      3. Removes a forced Defender passive-mode setting, if present
      4. Updates Defender signatures and logs Defender's running mode
    Defender re-enables itself automatically once no other antivirus is registered;
    a restart is usually needed before AMRunningMode shows "Normal".

    Log: C:\ProgramData\IntuneScripts\Remove-TrendMicro.log

.NOTES
    Many Trend Micro agents are protected by an uninstall password. If msiexec returns
    1603 or the product remains, disable the uninstall protection in the Trend Micro
    console (or request the vendor's uninstall tool) and run again.
    Test on one device before assigning to all devices.
#>

$logDir = 'C:\ProgramData\IntuneScripts'
$log    = Join-Path $logDir 'Remove-TrendMicro.log'
New-Item -ItemType Directory -Path $logDir -Force | Out-Null
Start-Transcript -Path $log -Append | Out-Null

function Get-TrendMicroProducts {
    $paths = @(
        'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*',
        'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*'
    )
    Get-ItemProperty -Path $paths -ErrorAction SilentlyContinue |
        Where-Object { $_.DisplayName -match 'Trend Micro' -or $_.Publisher -match 'Trend Micro' }
}

$products = Get-TrendMicroProducts
if (-not $products) {
    Write-Output 'No Trend Micro products found.'
} else {
    foreach ($p in $products) {
        Write-Output "Found: $($p.DisplayName) $($p.DisplayVersion)"

        if ($p.PSChildName -match '^\{[0-9A-Fa-f\-]+\}$') {
            # MSI product: uninstall by product code
            $proc = Start-Process -FilePath 'msiexec.exe' `
                -ArgumentList "/x $($p.PSChildName) /qn /norestart /l*v `"$logDir\TrendMicro-msi.log`"" `
                -Wait -PassThru
            Write-Output "msiexec exit code: $($proc.ExitCode)  (0 or 3010 = success, 1603 = failed, often uninstall password)"
        }
        elseif ($p.QuietUninstallString) {
            $proc = Start-Process -FilePath 'cmd.exe' -ArgumentList "/c $($p.QuietUninstallString)" -Wait -PassThru
            Write-Output "Quiet uninstall exit code: $($proc.ExitCode)"
        }
        else {
            Write-Output "No silent uninstall command available for $($p.DisplayName). Vendor uninstall tool required."
        }
    }
}

# Remove a forced passive mode, if someone set it (normally only used on servers)
$atpKey = 'HKLM:\SOFTWARE\Policies\Microsoft\Windows Advanced Threat Protection'
if ((Get-ItemProperty -Path $atpKey -Name 'ForceDefenderPassiveMode' -ErrorAction SilentlyContinue).ForceDefenderPassiveMode -eq 1) {
    Remove-ItemProperty -Path $atpKey -Name 'ForceDefenderPassiveMode' -ErrorAction SilentlyContinue
    Write-Output 'Removed ForceDefenderPassiveMode.'
}

# Report what is left and Defender's state
$remaining = Get-TrendMicroProducts
if ($remaining) {
    Write-Output "Still installed: $(($remaining.DisplayName) -join ', ')"
} else {
    Write-Output 'Trend Micro fully removed.'
}

try {
    Update-MpSignature -ErrorAction Stop
    Write-Output 'Defender signatures updated.'
} catch {
    Write-Output "Signature update not possible yet: $($_.Exception.Message)"
}

Get-MpComputerStatus |
    Select-Object AMRunningMode, AntivirusEnabled, RealTimeProtectionEnabled, AntivirusSignatureLastUpdated |
    Format-List | Out-String | Write-Output

Write-Output 'A restart is usually required before AMRunningMode changes to Normal.'
Stop-Transcript | Out-Null
exit 0
