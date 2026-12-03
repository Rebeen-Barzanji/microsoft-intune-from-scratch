<#
.SYNOPSIS
    Connects to Microsoft Graph with the scopes used by the scripts in this folder.
.NOTES
    Install once:  Install-Module Microsoft.Graph -Scope CurrentUser
    Requires an admin to consent to the scopes on first use.
#>

$scopes = @(
    'DeviceManagementManagedDevices.Read.All',      # Intune devices
    'DeviceManagementConfiguration.Read.All',       # policies, compliance
    'DeviceManagementApps.Read.All',                # apps, install status
    'Device.Read.All',                              # Entra device objects
    'Group.ReadWrite.All',                          # create dynamic groups
    'BitlockerKey.ReadBasic.All'                    # BitLocker key metadata (not the keys)
)

Connect-MgGraph -Scopes $scopes -NoWelcome
Get-MgContext | Select-Object Account, TenantId, Scopes
