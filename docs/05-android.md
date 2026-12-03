# 05 – Android Enterprise

The largest platform: around 55 corporate Samsung phones across both company domains.

## Setup

1. **Tenant administration → Connectors and tokens → Managed Google Play**: bind the tenant to a Managed Google Play enterprise account.
2. **Devices → Enrollment → Android → Corporate-owned, fully managed user devices**: create the enrollment profile. Its **Token** page shows the enrollment token and the same token as a **QR code**; it can be exported or revoked if it leaks.
3. **Enrollment**: factory-new or reset phone → tap the welcome screen 6 times → scan the **QR code** (or type the token) → sign in with the work account. (Samsung Knox Mobile Enrollment is the zero-touch alternative.)
4. **Apps**: approved in Managed Google Play, synced to Intune, assigned per group (Required / Available / Uninstall). Around 25 managed apps per device.
5. **Compliance**: "Android Enterprise Compliance" (fully managed, dedicated and corporate-owned work profile).

The legacy "device administrator" compliance policy from an earlier setup still exists; Microsoft ended device admin support on GMS devices at the end of 2024, so it is a cleanup candidate once confirmed unused.

## Case: carrier voicemail app stuck on "Install pending"

**Symptom:** A carrier's visual voicemail app was assigned as Required to ~40 phones. Almost all showed *Install pending*, two *Failed*, one *Installed*.

**Investigation:**

| Hypothesis | Test | Result |
|---|---|---|
| Android version too new | Compare installed vs pending devices | Rejected: an Android 17 device had it installed |
| Second SIM from another carrier | Check SIMs | Rejected: single-carrier fleet |
| Phone not recognized as that carrier | Settings → About phone → Status → Network operator | Rejected: correct carrier shown |
| Google Play hides the app | Search the app in the managed Play Store on an affected phone | **Confirmed: app not visible** |

**Conclusion:** the restriction sits between the carrier and Google Play (carrier/device targeting). Intune can only install what Play offers to the device.

**Actions:**
- Changed assignment from **Required** to **Available for enrolled devices** to stop false errors; eligible devices can still install it.
- Fallback for users: dial voicemail directly.
- Escalated to the carrier's business support with the list of affected numbers.

## Case: removing an unused app the right way

An old carrier app (previous provider) had to go.

1. Assignment → **Uninstall** for the same groups.
2. Wait until devices report it removed (days, not minutes).
3. **Only then** delete the app from Intune.

> Mistake made and learned from: deleting the app from Intune right away also deletes the uninstall instruction, so the app stays on devices. To recover, re-add it from Managed Google Play and assign Uninstall again.

## Case: handing a phone from a leaver to a new user

| Action | Effect |
|---|---|
| **Wipe** | Factory reset; all data and accounts removed. Correct for a handover |
| **Delete** | Only removes the Intune record; phone keeps all data. Never use for a handover |

Steps:
1. Check with the manager that nothing local must be kept (photos, SMS).
2. Remove private Google/Samsung accounts if possible (Factory Reset Protection).
3. Intune → device → Remove data → **Wipe** → *Wipe the device, but preserve the data plan* (keeps the eSIM number).
4. License the new user **first**, then re-enroll (Knox Mobile Enrollment / Zero-touch automatically, or QR code: tap the welcome screen 6 times).
5. Finish offboarding: block sign-in, convert mailbox, remove license.
