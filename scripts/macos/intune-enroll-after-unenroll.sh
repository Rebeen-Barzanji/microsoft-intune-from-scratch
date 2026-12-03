#!/bin/bash
#
# intune-enroll-after-unenroll.sh
#
# Purpose
#   Migrate a manually enrolled Mac from a legacy MDM to Intune without a wipe.
#   Deploy this script through the LEGACY MDM (it runs as root via the MDM agent).
#   It installs a LaunchDaemon that waits until the legacy MDM profile is gone
#   (after you "Retire" the device in the legacy MDM), then triggers Automated
#   Device Enrollment, which now points to Intune in Apple Business Manager.
#
# Prerequisites
#   - Mac is assigned to the Intune MDM server in Apple Business Manager
#   - Intune has synced the ADE token and assigned an enrollment profile
#   - macOS 26 or later recommended
#
# Behaviour
#   - Checks once per minute for up to 12 hours (awake time)
#   - Runs `profiles renew -type enrollment` once no MDM is enrolled
#   - Removes itself afterwards
#
# Note
#   The user may still be asked for admin credentials when approving enrollment.

set -euo pipefail

LABEL="com.example.intune-enroll"
WORKER="/Library/Scripts/intune-enroll.sh"
PLIST="/Library/LaunchDaemons/${LABEL}.plist"

mkdir -p /Library/Scripts

cat > "$WORKER" <<'EOF'
#!/bin/bash
LABEL="com.example.intune-enroll"
PLIST="/Library/LaunchDaemons/${LABEL}.plist"
LOG="/var/log/intune-enroll.log"

for i in $(seq 1 720); do
  if /usr/bin/profiles status -type enrollment | grep -q "MDM enrollment: No"; then
    echo "$(date) legacy MDM removed, triggering ADE enrollment" >> "$LOG"
    /usr/bin/profiles renew -type enrollment >> "$LOG" 2>&1
    rm -f "$PLIST"
    rm -f "$0"
    /bin/launchctl bootout "system/${LABEL}" 2>/dev/null
    exit 0
  fi
  sleep 60
done

echo "$(date) timeout, legacy MDM still enrolled" >> "$LOG"
rm -f "$PLIST" "$0"
/bin/launchctl bootout "system/${LABEL}" 2>/dev/null
exit 1
EOF
chmod 755 "$WORKER"

cat > "$PLIST" <<EOF
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
  <key>Label</key><string>${LABEL}</string>
  <key>ProgramArguments</key>
  <array><string>${WORKER}</string></array>
  <key>RunAtLoad</key><true/>
</dict>
</plist>
EOF
chown root:wheel "$PLIST"
chmod 644 "$PLIST"

/bin/launchctl bootstrap system "$PLIST"
echo "LaunchDaemon ${LABEL} installed and started."
exit 0
