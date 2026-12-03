# 06 – macOS

All macOS policies target the dynamic device group `MacOS-Devices`.

## Compliance policy – "macOS Compliance"

Devices → Compliance → Create policy → macOS

| Setting | Value |
|---|---|
| System Integrity Protection | Require |
| Password | Require, min. 8 characters, expiry 740 days |
| FileVault encryption | Require |
| Firewall | Enable |
| Gatekeeper | Mac App Store and identified developers |
| Action for noncompliance | Mark noncompliant immediately |

Verification: Device → Device compliance showed *Compliant* for both this policy and the built-in "Default Device Compliance Policy".

## FileVault – "macOS FileVault"

Endpoint security → Disk encryption → macOS → FileVault

| Setting | Value |
|---|---|
| Enable | On |
| Defer | Enabled (encryption starts at next logout/login) |
| Max bypass attempts | 2 |
| Recovery key rotation | 12 months |
| Escrow location message | set (tells the user where the key is stored) |

Verification: Device → **Passwords and keys** shows the personal recovery key.

> Security note: a recovery key unlocks the disk. If a key is ever exposed (screenshot, chat, ticket), use **Rotate FileVault recovery key** immediately.

## Software updates – "macOS Automatic Updates" (DDM)

Devices → Configuration → Settings catalog → **Declarative Device Management → Software Update Settings**

| Setting | Value |
|---|---|
| Automatic actions – Download | Always On |
| Install OS Updates | Always On |
| Install Security Update | Always On |
| Allow Standard User OS Updates | Allowed |

## Restrictions – "macOS Restrictions" (rebuilt from Miradore)

Settings catalog → Restrictions, all set to **False**:

- Allow Assistant (Siri)
- Allow Genmoji, Image Playground, Mail Summary, Writing Tools (Apple Intelligence features)
- Allow Password AutoFill
- Allow Erase Content And Settings

> Some Apple Intelligence keys only exist in "deprecated" variants in the catalog; those were used because no replacement was offered yet.

## Apps

### Store apps (VPP, device licensing)

Assigned individually as **Required** with **license type: Device**:
Microsoft Word, Excel, PowerPoint, Outlook, OneDrive, Windows App, a password manager, a mail attachment viewer, a design tool.

Policy sets were **not** used, because they don't support VPP apps.

### Package app (PKG) – example: a desktop AI client

Apps → macOS → Add → **macOS app (PKG)**

| Field | Value |
|---|---|
| Package | vendor-signed `.pkg` from the official download |
| Minimum OS | macOS 13 |
| Detection rule | only the app's bundle ID |
| Ignore app version | Yes (the app updates itself) |

Ignoring the version avoids the classic loop where Intune reinstalls an app that has already self-updated.

### Pending

- A PDF suite installed via PKG in Miradore still needs to be packaged for Intune.

## Local admin account

ADE-enrolled Macs can get an Intune-managed local admin account whose password is visible under Device → Passwords and keys → **Show local admin password**, with rotation. This removes the need for shared "install" admin passwords.
