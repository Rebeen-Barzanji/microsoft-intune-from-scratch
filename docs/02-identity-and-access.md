# 02 – Identity and Access Foundation (Microsoft Entra ID)

Before managing devices, the identity layer was hardened. Device management without strong authentication only solves half the problem.

## Environment

- One Microsoft 365 tenant serving **two company domains** (sister companies), users licensed with **Microsoft 365 Business Premium** (includes Intune and Entra ID P1).
- Cloud-only identities, no on-premises Active Directory.

## From Security Defaults to Conditional Access

Security Defaults enforce MFA but are all-or-nothing. A legacy line-of-business application needed basic (legacy) authentication, which Security Defaults block. Conditional Access allowed a controlled exception.

### Policies

| # | Policy | Users | Target | Grant |
|---|---|---|---|---|
| 1 | **Require MFA – all users** | All users, excluding break-glass account | All resources | Require MFA |
| 2 | **Block legacy authentication – except LOB app** | All users, excluding the LOB service account | All resources | Block (client apps: Exchange ActiveSync, other clients) |
| 3 | **Allow legacy auth for LOB app** | LOB service account only | The required resource | Grant, with additional conditions (e.g. trusted location) |

### Rollout order (no lockouts)

1. Create all policies in **Report-only** mode, and test enforcement first with a small **CA pilot user group**.
2. Wait 48–72 hours and review **Sign-in logs** filtered by Conditional Access and **Insights and reporting**.
3. Switch policy 1 to **On**, test sign-ins across apps, wait for propagation.
4. Switch policies 2 and 3 to **On**, test the LOB application.
5. **Only then** disable Security Defaults, so there is never a window without protection.

## Authentication methods migration

Legacy per-user MFA and SSPR method settings were migrated to the unified **Authentication methods policy** using Microsoft's migration wizard (Entra ID → Authentication methods → Policies).

| Method | Target |
|---|---|
| **Microsoft Authenticator** (push + OTP) | All users, **excluding** the drivers group |
| **SMS** | Drivers groups only, one per company domain (field staff without smartphone app usage) |
| **Temporary Access Pass** | Enabled for admins to onboard users and set up devices without knowing passwords |

Group-based targeting made it possible to give one workforce segment a different, practical method without weakening it for everyone.

## Planned

- **Require compliant device** Conditional Access policy, once compliance policies exist and are green for every platform (see Windows gap analysis). Start in report-only.
