# 11 – Command Reference

Every command and cmdlet used in this project, with what it does.

## macOS (Terminal)

| Command | Purpose |
|---|---|
| `sw_vers` | Show macOS version (migration needs 26+) |
| `system_profiler SPHardwareDataType` | Hardware details incl. serial number |
| `profiles status -type enrollment` | Is the Mac enrolled in an MDM, and via ADE or not |
| `sudo profiles show -type enrollment` | Which MDM server Apple Business Manager assigns to this Mac |
| `sudo profiles renew -type enrollment` | Re-check ADE assignment and start enrollment into the assigned MDM |
| `profiles list` | Installed configuration profiles |
| `sudo profiles status -type bootstraptoken` | Whether a bootstrap token is escrowed (needed for FileVault/software update management) |
| `fdesetup status` | FileVault on/off |
| `sudo fdesetup haspersonalrecoverykey` | Whether a personal recovery key exists |
| `/usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate` | Firewall state |
| `csrutil status` | System Integrity Protection state |
| `spctl --status` | Gatekeeper state |
| `sudo launchctl bootstrap system <plist>` | Load a LaunchDaemon (used by the migration script) |
| `sudo launchctl bootout system/<label>` | Unload a LaunchDaemon |

## Windows (PowerShell / cmd)

| Command | Purpose |
|---|---|
| `Get-BitLockerVolume -MountPoint C:` | Encryption and protection status |
| `(Get-BitLockerVolume C:).KeyProtector` | Key protectors incl. recovery password |
| `manage-bde -status` | Classic BitLocker status |
| `dsregcmd /status` | Entra join state, MDM URLs, PRT |
| `Get-MpComputerStatus` | Defender Antivirus status |

## Microsoft Graph PowerShell SDK

```powershell
Install-Module Microsoft.Graph -Scope CurrentUser
Connect-MgGraph -Scopes "DeviceManagementManagedDevices.Read.All","Device.Read.All","Group.ReadWrite.All"
```

| Cmdlet | Purpose |
|---|---|
| `Get-MgDeviceManagementManagedDevice -All` | All Intune devices (OS, compliance, encryption, last sync) |
| `Get-MgDeviceManagementManagedDeviceCompliancePolicyState` | Which compliance policies a device fails |
| `Get-MgDeviceAppManagementMobileApp` | Intune apps (find app ID) |
| `Invoke-MgGraphRequest ... /beta/deviceManagement/reports/getDeviceInstallStatusReport` | Per-device app install status |
| `Get-MgDevice -All` | Entra device objects (stale/duplicate cleanup) |
| `New-MgGroup -GroupTypes DynamicMembership -MembershipRule ...` | Create dynamic device groups |
| `Get-MgGroupMember -GroupId <id>` | Check dynamic group membership |
| `Get-MgInformationProtectionBitlockerRecoveryKey -All` | List BitLocker key IDs per device (key metadata) |

## Dynamic group rules

```text
# Company-owned Macs
(device.deviceOSType -eq "MacMDM") -and (device.deviceOwnership -eq "Company")

# Company-owned iPhones and iPads
((device.deviceOSType -eq "iPhone") -or (device.deviceOSType -eq "iPad")) -and (device.deviceOwnership -eq "Company")
```

## Portal paths used most

| Task | Path |
|---|---|
| ADE devices, sync, assign profile | Intune → Devices → Enrollment → Apple → Enrollment program tokens → *token* → Devices |
| VPP token sync | Intune → Tenant administration → Connectors and tokens → Apple VPP tokens |
| FileVault key / local admin password | Intune → Devices → macOS → *device* → Passwords and keys |
| BitLocker key | Entra → Devices → All devices → *device* → BitLocker keys |
| Migrate device in ABM | ABM → Devices → *device* → Assign Device Management → Add Deadline |
| Default MDM server | ABM → Preferences → MDM Server Assignment |
| Temporary Access Pass | Entra → Users → *user* → Authentication methods → Add |
