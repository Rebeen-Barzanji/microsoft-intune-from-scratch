<#
.SYNOPSIS
    Lists non-compliant Intune devices and which compliance policy each one fails.
.EXAMPLE
    .\Get-NonCompliantDevices.ps1
#>

$devices = Get-MgDeviceManagementManagedDevice -All -Filter "complianceState eq 'noncompliant'" `
    -Property id,deviceName,operatingSystem,osVersion,userPrincipalName,lastSyncDateTime

foreach ($d in $devices) {
    $states = Get-MgDeviceManagementManagedDeviceCompliancePolicyState -ManagedDeviceId $d.Id -All |
        Where-Object { $_.State -notin @('compliant','notApplicable') }

    foreach ($s in $states) {
        [pscustomobject]@{
            Device    = $d.DeviceName
            Platform  = $d.OperatingSystem
            OS        = $d.OsVersion
            User      = $d.UserPrincipalName
            Policy    = $s.DisplayName
            State     = $s.State
            LastSync  = $d.LastSyncDateTime
        }
    }
} | Sort-Object Platform, Device | Format-Table -AutoSize

<#
Tip: "Default Device Compliance Policy" failing on "Has a compliance policy assigned"
means the platform has no compliance policy at all (seen with Windows in this project).
#>
