<#
.SYNOPSIS
    Lists Entra ID device objects that have not signed in for a given number of days,
    and device names that occur more than once (typical after re-enrollments).
.DESCRIPTION
    Read-only. Review the output before deleting anything in the Entra admin center.
.EXAMPLE
    .\Get-StaleEntraDevices.ps1 -Days 90 -OperatingSystem MacMDM
#>
param(
    [int]$Days = 90,
    [string]$OperatingSystem   # optional filter, e.g. MacMDM, iPhone, iPad, Windows, AndroidForWork
)

$cutoff = (Get-Date).AddDays(-$Days)

$all = Get-MgDevice -All -Property displayName,operatingSystem,operatingSystemVersion,approximateLastSignInDateTime,isManaged,trustType,id

if ($OperatingSystem) {
    $all = $all | Where-Object { $_.OperatingSystem -eq $OperatingSystem }
}

Write-Host "`n=== Not signed in since $($cutoff.ToString('yyyy-MM-dd')) ===" -ForegroundColor Cyan
$all | Where-Object { $_.ApproximateLastSignInDateTime -and $_.ApproximateLastSignInDateTime -lt $cutoff } |
    Sort-Object ApproximateLastSignInDateTime |
    Select-Object DisplayName, OperatingSystem, OperatingSystemVersion, ApproximateLastSignInDateTime, IsManaged, Id |
    Format-Table -AutoSize

Write-Host "`n=== Duplicate display names ===" -ForegroundColor Cyan
$all | Group-Object DisplayName | Where-Object Count -gt 1 | ForEach-Object {
    $_.Group | Select-Object DisplayName, OperatingSystem, ApproximateLastSignInDateTime, IsManaged, Id
} | Format-Table -AutoSize

Write-Host "`n=== Not managed by MDM ===" -ForegroundColor Cyan
$all | Where-Object { -not $_.IsManaged } |
    Select-Object DisplayName, OperatingSystem, ApproximateLastSignInDateTime, Id |
    Format-Table -AutoSize
