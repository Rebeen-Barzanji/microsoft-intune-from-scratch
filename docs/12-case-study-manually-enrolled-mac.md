# 12 – Case Study: Migrating a Manually Enrolled Mac Remotely

A real migration day, step by step, including the dead ends. It shows how a problem was narrowed down rather than just the final answer.

## Situation

- MacBook Air, **macOS 27**, standard user (no local admin rights), user in another office.
- Device in ABM, assigned to the legacy MDM, managed by Miradore.
- Goal: move it to Intune **without a wipe**, remotely, while the user is in a seminar.

## 1. First attempt: ABM migration with deadline

ABM → device → Assign Device Management → Intune server → **Add Deadline**.

**Result:** the assignment succeeded, but *Add Deadline* was **greyed out**. Without a deadline there is no migration prompt; the new server only applies at the next reset.

Hypothesis 1: the deadline can only be set while actually changing servers.
Test: assigned back to the legacy server, then to Intune again. **Still greyed out.** Rejected.

## 2. Finding the real cause

Apple's documentation says the deadline is unavailable when the device doesn't meet the requirements. OS version was fine, so the enrollment method was next.

Miradore → device → **Enrollment → Type**:

| Device | Type | Deadline possible |
|---|---|---|
| iPad (earlier test) | Automated device enrollment | Yes |
| This Mac | **Enrolled by MDM** (manual) | **No** |

**Root cause:** the Mac had been enrolled manually, not through Automated Device Enrollment, so ABM's migration feature doesn't apply.

**Lesson:** enrollment type must be part of the migration inventory from day one.

## 3. Fallback design

A Mac can only have one MDM. The sequence has to be:

1. Remove the legacy MDM.
2. Trigger ADE enrollment (`profiles renew -type enrollment`), which now points to Intune because ABM was already changed.

Problem: after step 1, the legacy MDM can no longer run anything on the Mac, and the user has no admin rights to run step 2.

### Why remote control didn't help

Teams screen sharing and TeamViewer both go black at macOS password prompts. That's deliberate macOS protection against capturing admin credentials, so switching tools doesn't help.

### Solution: a self-triggering LaunchDaemon

Deployed **through the legacy MDM while it still manages the Mac** (scripts run as root, no password needed):

- The script installs a LaunchDaemon that checks every minute whether any MDM is still enrolled (`profiles status -type enrollment`).
- As soon as the legacy MDM is retired, it runs `profiles renew -type enrollment` and removes itself.
- Script: [`scripts/macos/intune-enroll-after-unenroll.sh`](../scripts/macos/intune-enroll-after-unenroll.sh)

## 4. Execution

| Step | Status |
|---|---|
| ABM assigned to Intune server | Done |
| Intune token sync, enrollment profile assigned to serial | Done |
| Script deployed via legacy MDM, action log "Completed" | Done |
| Retire in legacy MDM during a call with the user | Scheduled |
| User approves enrollment, signs in with work account | Pending |
| Verify compliance, apps, FileVault key escrow | Pending |

> Result to be added after the session. Known risk: macOS may still ask for admin credentials when the user approves the enrollment profile.

## How the work was done

Planning and troubleshooting were done together with an AI assistant (Claude) as a sparring partner: interpreting admin-portal screenshots, checking Apple and Microsoft documentation, ruling hypotheses in or out, and drafting the script and user communication. Every change in the portals was made and verified by me.
