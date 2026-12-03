<#
.SYNOPSIS
    Exports all Intune managed devices to CSV: platform, OS version, ownership,
    compliance, encryption, enrollment type and last sync.
.DESCRIPTION
    Useful for migration planning (which devices are on OS 26+?) and for
    regular reporting. The output contains personal data; store it securely.
.EXAMPLE
    .\Export-IntuneInventory.ps1 -Path .\intune-inventory.csv
#>
param(
    [string]$Path = ".\intune-inventory-$(Get-Date -Format yyyyMMdd).csv"
)

$props = 'deviceName','operatingSystem','osVersion','managedDeviceOwnerType',
         'complianceState','isEncrypted','deviceEnrollmentType','lastSyncDateTime',
         'model','serialNumber','userPrincipalName'

$devices = Get-MgDeviceManagementManagedDevice -All -Property $props

$devices |
    Select-Object @{n='DeviceName';e={$_.DeviceName}},
                  @{n='Platform';e={$_.OperatingSystem}},
                  @{n='OSVersion';e={$_.OsVersion}},
                  @{n='Ownership';e={$_.ManagedDeviceOwnerType}},
                  @{n='Compliance';e={$_.ComplianceState}},
                  @{n='Encrypted';e={$_.IsEncrypted}},
                  @{n='EnrollmentType';e={$_.DeviceEnrollmentType}},
                  @{n='LastSync';e={$_.LastSyncDateTime}},
                  @{n='Model';e={$_.Model}},
                  @{n='Serial';e={$_.SerialNumber}},
                  @{n='User';e={$_.UserPrincipalName}} |
    Sort-Object Platform, DeviceName |
    Export-Csv -Path $Path -NoTypeInformation -Encoding UTF8

# Short summary on screen
$devices | Group-Object OperatingSystem | Select-Object Name, Count | Format-Table
$devices | Group-Object ComplianceState | Select-Object Name, Count | Format-Table

Write-Host "Exported $($devices.Count) devices to $Path"
