<#
.SYNOPSIS
    Creates dynamic Entra ID device groups for corporate macOS and iOS/iPadOS devices.
.DESCRIPTION
    Equivalent of the portal steps in docs/03-intune-foundation.md.
    Skips a group if one with the same display name already exists.
.EXAMPLE
    .\Connect-Graph.ps1
    .\New-DynamicDeviceGroups.ps1 -Prefix "CORP"
#>
param(
    [string]$Prefix = 'CORP'
)

$groups = @(
    @{
        Name = "$Prefix-MacOS-Devices"
        Description = 'All company-owned Macs managed by Intune (dynamic)'
        Rule = '(device.deviceOSType -eq "MacMDM") -and (device.deviceOwnership -eq "Company")'
    },
    @{
        Name = "$Prefix-iOS-Devices"
        Description = 'All company-owned iPhones and iPads managed by Intune (dynamic)'
        Rule = '((device.deviceOSType -eq "iPhone") -or (device.deviceOSType -eq "iPad")) -and (device.deviceOwnership -eq "Company")'
    }
)

foreach ($g in $groups) {
    $existing = Get-MgGroup -Filter "displayName eq '$($g.Name)'" -ErrorAction SilentlyContinue
    if ($existing) {
        Write-Host "Exists, skipped: $($g.Name)" -ForegroundColor Yellow
        continue
    }

    $nickname = ($g.Name -replace '[^a-zA-Z0-9]', '').ToLower()

    New-MgGroup -DisplayName $g.Name `
        -Description $g.Description `
        -MailEnabled:$false `
        -MailNickname $nickname `
        -SecurityEnabled:$true `
        -GroupTypes @('DynamicMembership') `
        -MembershipRule $g.Rule `
        -MembershipRuleProcessingState 'On' | Out-Null

    Write-Host "Created: $($g.Name)" -ForegroundColor Green
}

Write-Host "`nDynamic membership can take 15-30 minutes to populate."
