<#
.SYNOPSIS
    Shows the per-device install status of one Intune app (e.g. to see why an
    Android app stays "Install pending").
.DESCRIPTION
    Uses the Intune reporting endpoint (Graph beta), the same data as
    Apps -> <app> -> Device install status in the portal.
.EXAMPLE
    .\Get-AppInstallFailures.ps1 -AppName "Voicemail"
#>
param(
    [Parameter(Mandatory)]
    [string]$AppName
)

$app = Get-MgDeviceAppManagementMobileApp -Filter "startswith(displayName,'$AppName')" -All |
       Select-Object -First 1
if (-not $app) { throw "App '$AppName' not found." }
Write-Host "App: $($app.DisplayName)  ($($app.Id))" -ForegroundColor Cyan

# No column selection: column names of reporting endpoints change over time,
# so the script reads the schema returned with the data.
$body = @{
    filter = "(ApplicationId eq '$($app.Id)')"
    top    = 1000
} | ConvertTo-Json

$tmp = Join-Path $env:TEMP "appstatus.json"
Invoke-MgGraphRequest -Method POST `
    -Uri 'https://graph.microsoft.com/beta/deviceManagement/reports/getDeviceInstallStatusReport' `
    -Body $body -ContentType 'application/json' -OutputFilePath $tmp

$report  = Get-Content $tmp -Raw | ConvertFrom-Json
$columns = $report.Schema.Column

$rows = foreach ($v in $report.Values) {
    $o = [ordered]@{}
    for ($i = 0; $i -lt $columns.Count; $i++) { $o[$columns[$i]] = $v[$i] }
    [pscustomobject]$o
}

$stateCol = $columns | Where-Object { $_ -match 'InstallState$' } | Select-Object -First 1
if ($stateCol) {
    $rows | Group-Object $stateCol | Select-Object Name, Count | Format-Table
    $rows | Where-Object { $_.$stateCol -notmatch '^installed$' } | Format-Table -AutoSize
} else {
    $rows | Format-Table -AutoSize
}

Remove-Item $tmp -ErrorAction SilentlyContinue
