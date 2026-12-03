# 04 – Windows

Around 30 Windows laptops, cloud-only (no on-premises AD).

## Enrollment: Entra join + automatic MDM enrollment

No imaging, no Autopilot hashes needed for the existing fleet:

1. **Entra ID → Mobility (MDM and WIP) → Microsoft Intune**: MDM user scope set so licensed users are enrolled automatically.
2. Assign the user a **Microsoft 365 Business Premium** license (includes Intune).
3. User signs in with the **work account** during Windows setup (or Settings → Accounts → Access work or school → Connect → Join this device to Microsoft Entra ID).
4. The device is Entra joined and enrolled in Intune in one step; policies and apps follow.

Verify on the device with `dsregcmd /status` (`AzureAdJoined : YES`, MDM URLs populated) and in Intune → Devices → Windows.

Next step for new hardware: register devices in **Windows Autopilot** (via the reseller) for zero-touch provisioning.

## The real challenge: existing laptops from Miradore

The existing laptops were already joined/registered and managed by Miradore. Assigning a license and signing in did **not** enroll them in Intune, because a device can only report to one MDM and the existing work-account connection didn't trigger Intune enrollment.

What worked, per laptop:

1. Sign in on the laptop with an **admin account**.
2. **Settings → Accounts → Access work or school**: remove the existing connection (the old registration / MDM link).
3. Reconnect: **Connect → Join this device to Microsoft Entra ID**, using the user's work account (user licensed with Business Premium beforehand).
4. Restart and sign in **as the user** with the work account.
5. The device enrolls automatically through the MDM user scope and appears in **Intune → Devices → Windows** shortly after.

Things to watch:
- Signing in with the work account can create a **new user profile**. Make sure files are in OneDrive (Known Folder Move) or copied beforehand.
- Remove the device from Miradore afterwards so it isn't listed in two systems.
- Check with `dsregcmd /status` that `AzureAdJoined : YES` and the MDM URLs point to Intune.

Doing this laptop by laptop is manual but needs no reimaging. For new devices, Autopilot removes the effort entirely.

## Security policies

Targeted at the assigned group `Defender-Windows`. The antivirus policies target both **MDM** and **MicrosoftSense** (Defender for Endpoint security settings management), so settings apply through Intune and through the Defender sensor.


| Policy | Type |
|---|---|
| Microsoft Defender Antivirus – Windows | Endpoint security → Antivirus |
| NGP Windows default policy | Microsoft Defender Antivirus |
| Microsoft Defender for Endpoint – Windows | Endpoint detection and response (EDR onboarding) |
| Default EDR policy for all devices | Endpoint detection and response |
| Firewall Windows default policy | Endpoint security → Firewall |

## Gap analysis

A newly enrolled Windows device showed:

```
Default Device Compliance Policy
  Has a compliance policy assigned   Error   65001 (Not applicable)
```

**Cause:** there was **no Windows compliance policy** at all. The built-in default policy flags every device that isn't covered by a real one. It didn't block anything because Conditional Access isn't in use.

### BitLocker

- No BitLocker policy existed (Endpoint security → Disk encryption was empty).
- Recovery keys were nevertheless visible in **Entra ID → Devices → device → BitLocker keys**: modern Entra-joined laptops encrypt automatically and escrow the key.
- Automatic encryption is **not guaranteed** (hardware support, join type, sign-in type), so an explicit policy is still planned.

### Planned

1. **BitLocker policy** – Endpoint security → Disk encryption → BitLocker
   - Require device encryption, silent encryption, recovery key escrow to Entra ID before enabling, key rotation after use.
2. **Windows compliance policy** – Devices → Compliance → Windows 10 and later
   - Require BitLocker, Secure Boot, firewall, antivirus, antispyware, Defender Antimalware; minimum OS version.
   - Pilot on one device first; older PCs without BitLocker turn noncompliant immediately.
3. **Conditional Access** – only after compliance has been green for a while.

## Useful checks on a device

```powershell
# BitLocker status of the system drive
Get-BitLockerVolume -MountPoint "C:" | Select-Object MountPoint, VolumeStatus, ProtectionStatus, EncryptionPercentage

# Key protectors (shows whether a recovery password exists)
(Get-BitLockerVolume -MountPoint "C:").KeyProtector | Select-Object KeyProtectorType, KeyProtectorId

# Entra join and MDM state
dsregcmd /status

# Force an Intune check-in (Company Portal / Settings sync alternative)
Start-Process "ms-settings:workplace"
```

## Replacing a third-party antivirus with Microsoft Defender (in progress)

**Finding:** the Defender portal showed *"Defender Antivirus not active"* with mode **EDR in block mode** on a laptop. Software inventory revealed a legacy third-party agent (Trend Micro Apex One / Worry-Free Business Security Services) still installed after its license had expired. Windows automatically puts Defender into **passive mode** while another antivirus is registered, so devices were relying on an expired product.

**Plan:**
1. Remove the legacy agent with [`Remove-ThirdPartyAV-TrendMicro.ps1`](../scripts/powershell/Remove-ThirdPartyAV-TrendMicro.ps1), deployed as an Intune **platform script** (runs as SYSTEM). Remediations were not used because they require Windows Enterprise licensing.
2. The agent is protected by an uninstall password; the vendor's uninstallation tool is being requested through the reseller, as the vendor console is no longer accessible after the license ended.
3. After removal and a restart, Defender returns to **active mode** automatically; the existing antivirus policies (`Defender-Windows` group) apply immediately.
4. Verify per device: `Get-MpComputerStatus` shows `AMRunningMode : Normal`, and the Defender portal health status shows Defender Antivirus active.
5. Enable **Tamper Protection** tenant-wide so Defender can't be switched off again.

**Lesson:** when ending a security vendor contract, remove the agents **before** the license and console access expire.
