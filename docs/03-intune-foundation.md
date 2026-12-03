# 03 – Intune Foundation

## Apple Business Manager (set up from scratch)

There was no Apple Business Manager account at the start, so Apple devices couldn't be managed centrally or enrolled automatically.

1. **Enrolled the organization** in Apple Business Manager (business.apple.com): company details, D-U-N-S number, verification by Apple.
2. **Roles**: administrator accounts for IT, with permission to assign devices to management services.
3. **Devices**: existing iPhones, iPads and Macs that weren't bought through an Apple-authorized channel were added with **Apple Configurator** (iPhone app for Macs, Mac app for iOS devices). New purchases are linked to ABM through the reseller's customer number.
4. **MDM servers**: one server for the legacy MDM, one for Intune (uploading the public key from Intune, downloading the server token back into Intune).
5. **Apps and Books**: location token for VPP, later moved to Intune.

> Devices added with Apple Configurator have a 30-day provisional period in which users can remove them from management. After that they behave like any ABM device, which matters for migration eligibility later.

## Apple connections

| Component | Where | Notes |
|---|---|---|
| **APNs certificate** | Devices → Enrollment → Apple → MDM Push Certificate | Renew yearly **with the same Apple ID**, or every Apple device must re-enroll |
| **ADE / enrollment program token** | Devices → Enrollment → Apple → Enrollment program tokens | Renew yearly in ABM; note the expiry date |
| **Enrollment profiles** | Enrollment program tokens → *token* → Profiles | Separate profiles for macOS and iOS/iPadOS; with user affinity for personal devices |
| **VPP / Apps & Books token** | Tenant administration → Connectors and tokens → Apple VPP tokens | Automatic app updates enabled |

### Moving the VPP token from the old MDM

A VPP token can only be actively managed by one MDM. When Intune took over the token, Miradore immediately lost the ability to install or update store apps. Miradore then showed a banner asking to "allow MDM to manage your Apple VPP account". **Clicking that would take the token back**, so it was deliberately ignored.

Effect in practice: Miradore's action log filled with failed app updates (OneDrive, Office, password manager). This is expected and is the reason migration should follow token transfer quickly.

## Default MDM server in ABM

ABM → Preferences → **MDM Server Assignment** → Default server = the Intune server, for each device type. New purchases then land in Intune automatically.

## Dynamic device groups

Created in Entra ID, membership type **Dynamic Device**:

| Group | Rule |
|---|---|
| `MacOS-Devices` | `(device.deviceOSType -eq "MacMDM") -and (device.deviceOwnership -eq "Company")` |
| `iOS-Devices` | `((device.deviceOSType -eq "iPhone") -or (device.deviceOSType -eq "iPad")) -and (device.deviceOwnership -eq "Company")` |

An existing assigned group can be converted (Properties → Membership type → Dynamic Device). Existing policy assignments stay; old user members are removed.

**Processing time:** "Dynamic rules processing status" can show *Not started* for 15–30 minutes after creation. That is normal.

**Check stale objects:** the group may contain more device objects than Intune shows as enrolled (old test enrollments, re-enrolled devices). See `scripts/powershell/Get-StaleEntraDevices.ps1`.

## Group and assignment model

Every policy and app is assigned to a group, never to individual devices. Groups were created per platform, per company domain where needed, and per purpose.

```mermaid
flowchart LR
    subgraph Device groups
        GM[CompanyA-MacOS-Devices<br/>dynamic device]
        GI[CompanyA-iOS-Devices]
        GA1[CompanyA-Android-Devices]
        GA2[CompanyB-Android-Devices]
        GAW[CompanyA/B-Android-Devices-WA<br/>WhatsApp users]
        GW[Defender-Windows]
    end
    subgraph User groups
        GD[Drivers-SMS-Auth<br/>per company]
        GP[CA-Pilot-Users]
        GALL[All users / all employees<br/>dynamic]
    end
    GM --> M1[Compliance, FileVault,<br/>DDM updates, restrictions]
    GM --> M5[VPP + PKG apps]
    GI --> I1[DDM updates, Wi-Fi]
    GA1 --> A1[Android compliance + Play apps]
    GA2 --> A1
    GAW --> A3[WhatsApp from Managed Play]
    GW --> W1[Defender Antivirus<br/>Defender for Endpoint]
    GD --> D1[SMS authentication method]
    GP --> C1[Conditional Access pilot]
    GALL --> C2[Org-wide policies]
```

| Group (anonymized) | Membership | Assigned policies and apps |
|---|---|---|
| `CompanyA-MacOS-Devices` | **Dynamic device** | macOS Compliance, macOS FileVault, macOS Automatic Updates (DDM), macOS Restrictions, Office apps, OneDrive, Windows App, password manager, mail attachment viewer, design tool (VPP, Required, device license), desktop AI client (PKG) |
| `CompanyA-iOS-Devices` | Assigned (to be converted to dynamic device) | iOS Automatic Updates (DDM), corporate Wi-Fi profile, store apps |
| `CompanyA-Android-Devices`, `CompanyB-Android-Devices` | Assigned, **one per company domain** | Android Enterprise Compliance, Managed Google Play apps; retired carrier app set to **Uninstall**, restricted carrier app set to **Available** |
| `CompanyA-Android-Devices-WA`, `CompanyB-Android-Devices-WA` | Assigned subgroups per company | **WhatsApp** from Managed Google Play, only for users who need it for work instead of the whole fleet |
| `Defender-Windows` | Assigned | Microsoft Defender Antivirus policies (target: MDM and Defender for Endpoint security settings management), EDR onboarding, firewall |
| `Drivers-SMS-Auth` (one per company) | Assigned users | SMS sign-in method; excluded from the Authenticator policy |
| `CA-Pilot-Users` | Assigned users | Pilot scope for Conditional Access before org-wide enforcement |
| `All users`, `All employees` | **Dynamic user** | Org-wide targeting without manual upkeep |
| Break-glass / LOB service account | Exclusions | Excluded from Conditional Access policies as required |

Principles:
- **Device groups for device settings** (compliance, encryption, updates, apps with device licensing).
- **User groups for identity settings** (authentication methods, Conditional Access).
- **Small purpose groups for exceptions** instead of exceptions inside big policies.
- **Same group for install and uninstall**: when removing an app, assign *Uninstall* to the same group that had *Required*.
- Policy sets were not used for Apple apps because they don't support VPP apps.

## Licensing

- Each user needs an Intune-including license (here: Microsoft 365 Business Premium).
- Assign it **well before** enrollment. A license assigned minutes before sign-in caused enrollment failures until it synced.

## Temporary Access Pass (TAP)

To set up a device for a user without knowing their password:

1. Entra → Protection → Authentication methods → Policies → enable **Temporary Access Pass**.
2. User → Authentication methods → Add → TAP, **multi-use**, a few hours.
3. Use it in Setup Assistant **and** in Company Portal (that's why multi-use).

## Network

Intune announced new service endpoints. Only relevant if the firewall uses a strict outbound allowlist; with normal outbound HTTPS nothing changes.
