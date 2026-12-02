#!/bin/bash
# Mount SMB shares for the logged-in Mac user.
# Can run as root (for example, from an MDM's custom script feature) or as the user.
# All server and share names below are fictional examples. Replace them with your own.

SERVER="fileserver01.corp.example.com"
SHARES=("ShareA" "ShareB")

# Who is logged in at the screen? Stop if nobody is.
user=$(/usr/bin/stat -f%Su /dev/console)
[[ -z "$user" || "$user" == "root" || "$user" == "loginwindow" ]] && exit 0
uid=$(/usr/bin/id -u "$user")

# Server not reachable on SMB (port 445)? Exit quietly instead of showing an error.
/usr/bin/nc -z -G 3 "$SERVER" 445 >/dev/null 2>&1 || exit 0

for name in "${SHARES[@]}"; do
  # Skip shares that are already mounted
  /sbin/mount | /usr/bin/grep -qi "/Volumes/${name} " && continue
  # Mount as the logged-in user, not as root
  /bin/launchctl asuser "$uid" /usr/bin/sudo -u "$user" /usr/bin/open "smb://${SERVER}/${name}"
done
exit 0
