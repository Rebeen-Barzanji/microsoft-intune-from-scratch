# 07 – iOS / iPadOS

## Policies

| Policy | Type | Settings |
|---|---|---|
| **iOS Automatic Updates** | Settings catalog → DDM → Software Update Settings | Download, Install OS Updates, Install Security Update = Always On |
| **iOS Wi-Fi** | Templates → Wi-Fi | SSID `CORP-WIFI`, WPA/WPA2-Personal, auto-join, not hidden |

Rebuilt from Miradore and still on the list: 6-digit passcode, iOS compliance policy, Safari kiosk mode for specific iPads, home/lock screen wallpaper.

## Enrollment profiles

- **With user affinity**: personal iPhones/iPads; the user signs in during Setup Assistant.
- **Without user affinity**: shared or kiosk iPads; nobody signs in, so policies must target **device** groups.

## Adding store apps for a team (example: media iPad)

1. **ABM → Apps & Services → App Store**: search the app, **check the publisher**, add licenses.
2. **Intune → Tenant administration → Connectors and tokens → Apple VPP tokens → Sync** (or wait for the automatic sync).
3. **Apps → iOS/iPadOS**: the app appears automatically.
4. Assign to a small dedicated group (e.g. `iPad-Media`), **Required**, **license type: Device**.

Tips learned:
- Many apps share a name ("Teleprompter"). Ask the requester for the exact App Store link.
- Vendors often have several apps; confirm which one (e.g. a mobile companion app vs. a capture app).
- Check whether an app still exists. **Microsoft Lists for iOS/Android was retired in November 2025**; the replacement is Lists in the browser or in Teams.

## In-app subscriptions on managed devices

A request came in: "the subscribe button in app X does nothing."

Diagnosis:
- No restrictions profile on iOS blocked in-app purchases.
- The device had **no Apple Account** signed in, so there was nothing to bill.

Resolution: buy the subscription on the **vendor's website** with a company payment method and sign in inside the app. No Apple Account and no policy change needed, and the company owns the subscription.

## Apple Account strategy

| Option | Verdict |
|---|---|
| No Apple Account, apps via VPP device licensing | **Default** for corporate devices |
| **Managed Apple Accounts** (ABM federated with Entra ID) | Only if users need iCloud Drive, Notes sync, FaceTime/iMessage; can't make purchases |
| One shared Apple Account for all devices | Avoid: device limits, single 2FA phone, single point of failure |
| Personal Apple Accounts on corporate devices | Avoid: company data in private backups, purchases billed privately, messy offboarding |
| One company-owned Apple Account for a specific device | Acceptable exception for unavoidable App Store purchases |
