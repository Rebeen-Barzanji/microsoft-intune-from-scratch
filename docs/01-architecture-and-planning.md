# 01 – Architecture and Planning

## Starting point

- Mid-sized company with two company domains in one Microsoft 365 tenant.
- Around **90 devices**: ~55 Android phones, ~30 Windows laptops, MacBooks, iPhones and iPads.
- Cloud-only identities, no on-premises Active Directory.
- Security Defaults as the only identity protection.
- Apple devices **and Windows laptops** managed by a third-party MDM (**Miradore**); Android phones partly unmanaged.

## Goal

One platform for identity and device management: **Microsoft Entra ID + Microsoft Intune**. Every corporate device enrolled, secured by a baseline per platform, and Miradore retired.

## Phases

```mermaid
flowchart TD
    P1[1. Identity<br/>Conditional Access, MFA, auth methods] --> P2[2. Intune foundation<br/>licensing, MDM scope, groups, connectors]
    P2 --> P3[3. Windows<br/>Entra join + auto-enrollment, Defender, EDR, firewall]
    P2 --> P4[4. Android<br/>Managed Google Play, fully managed, apps, compliance]
    P2 --> P5[5. Apple<br/>ABM, APNs, ADE, VPP, policies]
    P5 --> P6[6. Migration<br/>Miradore to Intune without wipe]
    P3 --> P7[7. Operations<br/>compliance gaps, reporting, cleanup]
    P4 --> P7
    P6 --> P7
```

## Constraints

- **No data loss.** Users keep their files, accounts and settings.
- **Remote users** in other offices; the admin is not always on site.
- **Standard users** without local admin rights.
- **Field staff** (drivers) with different authentication needs.
- **Policy parity** before moving any device off the old MDM.

## Decisions

| Decision | Choice | Why |
|---|---|---|
| Identity protection | Conditional Access instead of Security Defaults | Allows a controlled exception for a legacy app |
| MFA methods | Authenticator for all, SMS for drivers group | Practical for field staff without weakening everyone |
| Windows enrollment | Entra join + automatic MDM enrollment; existing Miradore laptops re-joined via Access work or school | No imaging, no on-prem AD |
| Android management | Android Enterprise fully managed | Corporate-owned phones, full app control |
| Target groups (Apple) | Dynamic **device** groups | Policies apply before sign-in, no manual group upkeep |
| Apple app licensing | VPP **device** licensing | No Apple Account needed; licenses stay with the company |
| Apple OS updates | Declarative Device Management | Modern, status-reporting update management |
| Apple migration | ABM migration with deadline + scripted fallback | Only path that preserves user data |

## Inventory checklist used for the Apple migration

- [ ] Every Miradore configuration profile: purpose, settings, targets
- [ ] Every app: store (VPP) vs package (PKG), assignment type
- [ ] Every device: serial, user, OS version, **enrollment type** (ADE vs manual)
- [ ] Expiry dates: APNs certificate, ADE token, VPP token
- [ ] Profiles that were only tests and can be dropped
