# macOS SMB Drive Automation

A small script that connects Macs to Windows SMB shares when the Macs can't follow a DFS path.

## Use case

Windows PCs open a set of shared folders without trouble, but Macs that **aren't joined to Active Directory** can't.

## The problem

On the Mac, you sign in to the share and then get:

> There was a problem connecting to the server.

## Why it happens

The Windows shares are reached through a **DFS namespace** (for example, `\\corp.example.com\namespace\ShareA`). DFS points to the real file server by a short name, like `fileserver01`.

- **Domain-joined Windows PCs** fill in the rest of the name automatically → `fileserver01.corp.example.com`
- **Macs that aren't on the domain** may not, so they can't find the server

The sign-in works. The Mac just can't find where to go.

## How to troubleshoot it

| Step | Where | Command | What it tells you |
|---|---|---|---|
| 1 | Windows | `net use` | Whether the share uses a DFS path |
| 2 | Windows | Mapped drive → Properties → **DFS** tab | The real server behind the DFS path |
| 3 | Mac | `nslookup fileserver01.corp.example.com` | Whether the full server name resolves |
| 4 | Mac | `nc -zv fileserver01.corp.example.com 445` | Whether the Mac can reach SMB on the server |
| 5 | Mac | `open smb://fileserver01.corp.example.com/ShareA` | Whether a direct connection works |

## The fix

Skip the DFS path and connect the Mac **straight to the server's full name**. The script ([`scripts/mount-shares.sh`](scripts/mount-shares.sh)) does that:

- Mounts the shares for whoever is logged in, even when run as root
- Exits quietly if the server isn't reachable (for example, off-network)
- Skips shares that are already mounted

## How to use it

1. Edit the server and share names at the top of the script.
2. Run it on a Mac, or deploy it with any MDM that supports custom scripts.
3. The first time, the user signs in with their domain account and can save the password to their Keychain. After that, the shares reconnect without asking.

## Good to know

- **If a share moves to a new server, update the script.** Windows follows DFS to the new server automatically. A direct connection doesn't.
- After a password change, the user is asked to sign in again.

## Disclaimer

This repository contains generalized technical examples. All server names, domain names, and share names are fictional. It does not describe any specific organization's environment.
