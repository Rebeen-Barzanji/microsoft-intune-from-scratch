# 08 – Apple Migration Runbook: Miradore → Intune without wiping

Two methods, chosen per device based on how it was enrolled in the old MDM.

```mermaid
flowchart TD
    S[Device in Miradore] --> Q1{OS 26 or newer?}
    Q1 -- no --> U[Update OS first]
    U --> Q1
    Q1 -- yes --> Q2{Enrollment type in old MDM}
    Q2 -- Automated Device Enrollment --> A[Method A<br/>ABM migration with deadline]
    Q2 -- Enrolled by MDM / manual --> B[Method B<br/>Unenroll + scripted re-enrollment]
```

Check the enrollment type in Miradore: Device → Main → **Enrollment → Type**.

## Preparation (both methods)

- [ ] OS version 26+ on the device
- [ ] User has an Intune license (assigned hours, not minutes, before)
- [ ] iOS/iPadOS: user in the iOS group (if user-based); macOS: dynamic group handles it
- [ ] User informed: data stays, takes ~15 minutes, Microsoft password ready, device charged and online
- [ ] Wi-Fi: if the network came from an old-MDM profile, the user may need to rejoin once
- [ ] Files in OneDrive or a Time Machine backup

## Method A – ABM migration with deadline (ADE-enrolled devices)

1. **ABM** → Devices → Inventory → search serial → select.
2. **Assign Device Management** → choose the Intune server → **Add Deadline** (more than 1 day, at most 90 days; ≤30 days if VPP apps are involved) → Continue → Confirm.
3. **Intune** → Enrollment program tokens → *token* → Devices → **Sync**. Wait until the serial appears; check **Policy Assigned**, otherwise **Assign policy**.
4. **User**: clicks the notification (macOS: System Settings → General → Device Management; iOS: Settings → General → VPN & Device Management) and signs in. At the deadline the migration is enforced (full-screen prompt on Mac, restart on iPhone/iPad).
5. **Verify** in Intune: device listed, compliant, apps installing, FileVault key escrowed (rotate if missing).
6. **Remove** the device record in the old MDM.

> If **Add Deadline** is greyed out, ABM considers the device ineligible. Typical reason: it was not enrolled via ADE. Use Method B.
> Also greyed out when the device is *already* assigned to the target server; the deadline must be set during the actual change.

## Method B – Manually enrolled Macs

The Mac is already assigned to Intune in ABM but is still managed by the old MDM. A Mac can only have one MDM, so the old one must be removed first, and the enrollment then triggered.

1. **ABM**: assign the Mac to the Intune server (no deadline possible).
2. **Intune**: Sync, confirm serial + assigned profile.
3. **Old MDM**: deploy `scripts/macos/intune-enroll-after-unenroll.sh` as a script (runs as root via the MDM agent). It installs a LaunchDaemon that waits until no MDM is enrolled, then runs `profiles renew -type enrollment`.
4. **Old MDM**: **Retire / remove from management** (never wipe).
5. **User**: within about a minute a *Device Enrollment* notification appears → click → sign in with the Microsoft account.

Manual alternative to steps 3–4 (on site): retire in the old MDM, then on the Mac:

```bash
sudo profiles renew -type enrollment
```

### The admin password problem

Installing the MDM profile may require local admin credentials. Remote tools (TeamViewer, Teams, AnyDesk) **cannot see or type into macOS password dialogs**; the screen goes black on purpose. Options: the user types the password (communicated by phone, rotated afterwards), someone on site, or a managed local admin after enrollment. Once in Intune, scripts run as root and per-device admin passwords are managed, so this problem disappears.

## Never do

- **Wipe/Delete** in the old MDM or Intune during migration
- **Remove from organization** or **Unassign device management** in ABM
- Click "allow MDM to manage your VPP account" in the old MDM

## Decommission

1. All devices show the Intune server in ABM and report to Intune.
2. Remove the old MDM server from ABM → Preferences → MDM servers.
3. Cancel the old MDM subscription.
