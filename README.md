# Microsoft Intune from Scratch: Identity, Devices and Migration for a Mixed Fleet

A real-world, end-to-end project: building **Microsoft Entra ID** security and **Microsoft Intune** device management from zero for a mid-sized company with around **90 devices** across **Windows, Android, macOS, iOS and iPadOS**, and replacing a third-party MDM (Miradore) for Apple devices **without wiping them**.

> All company names, domains, serial numbers, user names, e-mail addresses, Wi-Fi names, Apple IDs, tokens and keys have been removed or replaced with placeholders (`contoso.com`, `<SERIAL>`, `CORP-WIFI`). Nothing in this repository identifies the organization it was built for.

---

## At a glance

| Area | What was built |
|---|---|
| **Identity** | Conditional Access replacing Security Defaults (MFA for all, legacy auth blocked with a controlled LOB exception, report-only rollout); authentication methods migration with Authenticator for all and SMS for field staff; Temporary Access Pass |
| **Apple Business Manager** | ABM account created from scratch: organization verification, roles, devices added via Apple Configurator, MDM servers, Apps and Books |
| **Intune foundation** | Licensing (M365 Business Premium), MDM user scope, connectors (Managed Google Play, Apple ADE, APNs, VPP) |
| **Groups and assignments** | Groups per platform, per company domain and per purpose (dynamic device groups for Macs, one Android group per domain, team groups for specific apps, user groups for authentication methods), each linked to its policies and apps |
| **Windows (~30)** | Entra join + automatic MDM enrollment; existing laptops moved off Miradore without reimaging; Defender Antivirus, Defender for Endpoint (EDR), firewall; BitLocker and compliance gap analysis |
| **Android (~55)** | Android Enterprise fully managed via Managed Google Play, enrollment with token/QR code, app lifecycle, compliance, device handover process |
| **macOS** | Compliance, FileVault with key escrow, DDM software updates, restrictions, VPP + PKG apps |
| **iOS/iPadOS** | DDM updates, Wi-Fi, VPP apps with device licensing, Apple Account strategy |
| **Migration** | Miradore → Intune for Windows (re-join per device) and Apple (ABM migration with deadline on OS 26+, plus a scripted fallback for manually enrolled Macs) |
| **Operations** | Runbooks, troubleshooting, lessons learned, PowerShell/Graph scripts for reporting and automation |

## Architecture

```mermaid
flowchart LR
    ENTRA[Microsoft Entra ID<br/>Conditional Access, MFA,<br/>dynamic groups, licenses] --- INT[Microsoft Intune]
    MGP[Managed Google Play] --- INT
    ABM[Apple Business Manager] -- ADE + VPP tokens --> INT
    APNS[Apple Push Notification service] --- INT
    INT --> WIN[Windows<br/>Entra joined]
    MIR -. re-join .-> WIN
    INT --> AND[Android Enterprise<br/>fully managed]
    INT --> MAC[macOS]
    INT --> IOS[iOS / iPadOS]
    MIR[Miradore - legacy MDM] -. migration without wipe .-> INT
```

## Repository structure

```
docs/
  01-architecture-and-planning.md   Starting point, phases, decisions
  02-identity-and-access.md         Conditional Access, MFA, authentication methods
  03-intune-foundation.md           ABM setup, connectors, tokens, group and assignment model, TAP
  04-windows.md                     Enrollment, Defender, EDR, firewall, BitLocker gap
  05-android.md                     Android Enterprise setup, app cases, handover
  06-macos.md                       Compliance, FileVault, updates, restrictions, apps
  07-ios-ipados.md                  Updates, Wi-Fi, apps, Apple Account strategy
  08-apple-migration-runbook.md     Miradore -> Intune without wipe (two methods)
  09-troubleshooting.md             Errors seen in practice and how they were solved
  10-lessons-learned.md             What I would do differently
  11-command-reference.md           Every command and cmdlet, explained
  12-case-study-manually-enrolled-mac.md  A real remote migration, including dead ends
scripts/
  macos/
    intune-enroll-after-unenroll.sh Waits for old MDM removal, then triggers ADE enrollment
    check-enrollment-status.sh      Prints MDM/ADE/FileVault status on a Mac
  powershell/
    Connect-Graph.ps1               Connects with least-privilege scopes
    New-DynamicDeviceGroups.ps1     Creates the platform device groups
    Export-IntuneInventory.ps1      Exports managed devices (OS, compliance, last sync)
    Get-StaleEntraDevices.ps1       Finds old/duplicate device objects
    Get-NonCompliantDevices.ps1     Lists non-compliant devices with reasons
    Get-AppInstallFailures.ps1      Reports app install status per device
    Remove-ThirdPartyAV-TrendMicro.ps1  Removes a legacy antivirus so Defender becomes active
```

## Key takeaways

1. **Identity first.** Conditional Access in report-only mode, then enforcement, then turning off Security Defaults: never a gap in protection.
2. **Licensing is enrollment, except for devices that already have an MDM.** For new Windows devices, a license plus a work-account sign-in was enough. Laptops already managed by Miradore had to be disconnected and re-joined under Access work or school first.
3. **Dynamic device groups beat user groups** for corporate devices.
4. **Move the Apple VPP token deliberately.** The old MDM stops updating apps immediately; migrate soon after.
5. **Not every Apple device can migrate without a wipe.** ABM's migration with deadline needs OS 26+ and Automated Device Enrollment; manually enrolled Macs need another path.
6. **Never wipe in the old MDM before ABM points to the new one.**
7. **Compliance gaps hide without Conditional Access.** A missing Windows compliance policy only surfaced when a new device showed up.
8. **Some problems are not Intune problems.** Carrier-restricted apps, retired vendor apps and in-app purchases need process, not policy.

## Tools used

Microsoft Entra admin center · Microsoft Intune admin center · Microsoft Defender for Endpoint · Managed Google Play · Apple Business Manager · Microsoft Graph PowerShell SDK · macOS `profiles`, `fdesetup`, `launchctl` · Windows `dsregcmd`, BitLocker cmdlets · Miradore (legacy)

## How this was built

All configuration was done and verified by me in the admin portals. For planning and troubleshooting I used an AI assistant (Claude) as a sparring partner: reading portal screenshots, checking vendor documentation, testing hypotheses and drafting scripts. The [case study](docs/12-case-study-manually-enrolled-mac.md) shows what that looked like on a real migration day.

## About the scripts

The configuration was built in the admin portals. The PowerShell scripts are Microsoft Graph equivalents for automating, auditing and reporting on the same setup. Test every script in your own environment before production use. Portal paths reflect the admin centers as of late 2026.

## License

MIT
