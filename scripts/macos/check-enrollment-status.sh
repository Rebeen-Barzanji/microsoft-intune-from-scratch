#!/bin/bash
#
# check-enrollment-status.sh
# Prints MDM, ADE, FileVault and OS status of a Mac. Run with sudo for full output.

echo "=== macOS ==="
sw_vers

echo
echo "=== Serial number ==="
system_profiler SPHardwareDataType | awk -F': ' '/Serial Number/ {print $2}'

echo
echo "=== MDM / ADE enrollment ==="
profiles status -type enrollment

echo
echo "=== ADE assignment (what Apple says this Mac should enroll into) ==="
profiles show -type enrollment 2>/dev/null | grep -E "ConfigurationURL|OrganizationName" || echo "Run with sudo to see ADE details"

echo
echo "=== Installed configuration profiles ==="
profiles list 2>/dev/null | grep -i "attribute: name" || profiles list

echo
echo "=== FileVault ==="
fdesetup status
fdesetup haspersonalrecoverykey 2>/dev/null && echo "(personal recovery key present: see above true/false)"

echo
echo "=== Bootstrap token (needed for many MDM features) ==="
profiles status -type bootstraptoken 2>/dev/null || echo "Run with sudo"

echo
echo "=== Firewall / SIP / Gatekeeper ==="
/usr/libexec/ApplicationFirewall/socketfilterfw --getglobalstate
csrutil status
spctl --status
