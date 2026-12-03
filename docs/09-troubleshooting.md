# 09 – Troubleshooting (seen in practice)

| Symptom | Cause | Fix |
|---|---|---|
| `portal.manage.microsoft.com`: "Unexpected error. Contact your IT department" while enrolling a Mac | Wrong route: ABM devices enroll in Setup Assistant, not via the web portal (also: private browsing breaks sign-in cookies) | Enroll via Setup Assistant / `profiles renew`; use a normal browser window |
| Windows laptop with license and work account does not appear in Intune | Laptop already joined/managed by another MDM (Miradore) | Admin sign-in → Access work or school → remove connection → Join this device to Microsoft Entra ID → sign in as user |
| Enrollment sign-in fails right after creating/licensing a user | License not yet synced | Wait, then retry; license users in advance |
| Device not listed under Enrollment program tokens → Devices | ABM change happened after the last token sync | Sync, wait (cooldown ~15 min), Refresh |
| "Last Contacted: Never" | Device assigned but not yet enrolled | Expected until Setup Assistant / migration completes |
| iPad setup: "Adding failed" (Hinzufügen fehlgeschlagen) | Device started setup before Intune had it with an enrollment profile | Assign profile first, then erase and restart setup |
| Wiped device re-enrolled into the **old** MDM | ABM still pointed to the old server | Change ABM assignment first, then wipe |
| ABM "Add Deadline" greyed out | Device not ADE-enrolled, or already assigned to target | Method B in the runbook |
| Dynamic group shows "Not started" | Processing queue | Wait 15–30 min |
| Cannot add members to a group | Group is dynamic | Expected; members come from the rule |
| Dynamic group has more devices than Intune shows | Stale Entra device objects | `Get-StaleEntraDevices.ps1`, clean up |
| Windows: "Has a compliance policy assigned – Error 65001" | No compliance policy for the platform | Create a Windows compliance policy |
| Android app "Install pending" for most devices | App not offered by Google Play to those devices | Check managed Play Store on device; set to Available |
| Uninstalled app remains on devices after deleting it | Deleting the app removed the uninstall assignment | Re-add app, assign Uninstall, wait, then delete |
| iOS in-app purchase button does nothing | No Apple Account on device | Buy subscription via vendor website |
| Old MDM action log full of failed VPP app updates | VPP token moved to Intune | Expected; migrate devices |
| Remote session goes black at password prompt | macOS secure input protection | User types the password; or scripted/on-site approach |
