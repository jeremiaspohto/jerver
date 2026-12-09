# Project log

(Some logs are written by Claude Opus 5.5. I give it a quick rundown of what I do plus the occasional screenshot. Prompted to make the writing clearer and to correct my typos. All logs are read and corrected by Jeremias Pohto in case of inaccuracy.)

## 2026-12-04

### Hardware
- Bought a used Dell OptiPlex 7050 SFF (i5-7500, 16 GB, 512 GB NVMe) from Tori.fi for €146, pickup 5 Dec
- Removed 2×8 GB DDR4 sticks (G.Skill Ripjaws) from my old PC to upgrade the server to 32 GB

### Installation media
- Downloaded Ubuntu Server 26.04.1 LTS
- Verified the ISO with `Get-FileHash` against the official SHA256SUMS: match
- Flashed the USB with Rufus 4.16 (GPT, UEFI non-CSM)
- **Problem:** first attempt on an old 8 GB stick failed with error `0xC0030003` ("The system cannot find the path specified")
- **Solution:** used a newer 64 GB stick, which worked first time. Rufus switched to "Large FAT32" because the drive is over 32 GB; UEFI still reads it as normal FAT32

### SSH key
- Generated an Ed25519 key pair on my PC (`ssh-keygen -t ed25519 -C "jere@pc"`) with a passphrase
- Chose Ed25519 over RSA: shorter keys, faster, and the current recommended default
- **Problem:** first tried saving the key into a folder in Documents; ssh-keygen expects a file name, and Documents may sync to the cloud
- **Solution:** used the default location `~/.ssh/id_ed25519`, where the SSH client finds it automatically
- Added the public key to GitHub as an authentication key, so the Ubuntu installer can import it

### Git and GitHub
- Installed Git with `winget install Git.Git`, created the public repo `jerver` ( :D )
- **Problem:** my first commits used my personal email address, and screenshots were pushed to the public repo. Both would stay visible in the Git history even after deleting them. I realized this is not smart for privacy and security.
- **Solution:** turned on GitHub's private email setting, set Git to use the no-reply address, then deleted and recreated the repo. I checked the commit email with `git log --format="%an <%ae>"` before pushing
- Screenshots are now kept in OneDrive instead of the repo






## 2026-12-05

### Home network (checked in the Deco app)
- Network: fibre → media converter → main TP-Link Deco (router mode) → switch → wired PCs; other Decos over Wi-Fi mesh
- LAN 192.168.0.0/24, Deco at 192.168.0.1, DHCP pool .100–.250
- FREE for static IPs: .2–.99. Chose 192.168.0.10 for jerver!
- Deco DHCP settings have Primary/Secondary DNS fields (needed for Pi-hole later) and address reservation too
- Limitation: the Deco has no VLANs, so jerver shares the network with family devices

### Pickup and hardware check
- Picked up the OptiPlex. Checked in BIOS before paying: correct CPU, RAM and NVMe, no BIOS passwords set
- Original RAM: 2× SK hynix 8 GB DDR4-2400. Installed my 2× Ripjaws for a total of 32 GB
- Also found a HyperX Fury 2×4 GB kit, kept as spares, its kinda bad, but good to keep :)
- Windows Task Manager confirmed **32 GB, 4/4 slots, but 2133 MHz instead of 2400**
- **Why:** OptiPlex BIOS doesn't support XMP, so the Ripjaws run at their default speed and all sticks run at the speed of the slowest one. Doesn't matter for my use. 2133 MHz is plenty, esp with 32 gigs of it.
- Network card is an **Intel I219-LM** (business version), not I219-V as I first thought. Shouldnt matter.
- PSU is 180 W 80 PLUS Platinum if anyone cares

### BIOS
- SATA Operation: RAID → **AHCI** . Windows still booted afterwards, so it already had the AHCI driver
- AC Recovery → **Power On** (just makes the server restart by itself after a power cut, which I have a lot of unfortunately)
- Boot mode: UEFI
- **Problem:** F12 (boot menu) did nothing on my cheap LVLup keyboard. F2 worked fine
- **Cause:** on that keyboard F12 is a Win-lock key, and Fn+F12 turns on a "GType" mode. Neither sends a real F12
- **Solution:** borrowed the keyboard from my main PC
- ePSA diagnostics (BIOS 1.27.0): quick test passed, "no problems found". Full memory test and BIOS update postponed because I was too excited to get Linux on this thing

### Ubuntu install, attempt 1 (failed)
- **Problem 1:** couldn't type `/` in the subnet field even after picking the Finnish layout. The installer screen stayed on the US layout for whatever reason
- **Workaround:** the `-` key types `/` on a US layout. Used only letters and numbers in the password, because they're in the same places on both layouts
- Static IP 192.168.0.10/24, gateway 192.168.0.1, DNS 1.1.1.1 and 9.9.9.9 (Cloudflare and Quad9, temporary until Pi-hole)
- Storage: whole NVMe disk, LVM, no encryption (LUKS would need a passphrase at every boot, which breaks automatic restart after a power cut)
- **Problem 2:** the install hung on "copying metadata from /cdrom" for 30+ minutes
- **Investigation:** opened a shell from the installer's Help menu and read the logs:
  - `curtin-install.log` said "Installation finished", so the base system was installed
  - `ps aux` showed no apt/dpkg/curtin processes running
  - `subiquity-server-info.log` showed the installer stuck in a `"WAITING"` state since the base install finished
  - `/target/usr/sbin/sshd` and the user config file were missing, so the system would have been unusable
- **Cause found later:** the profile screen (name, server name, username, password) never appeared in attempt 1, so the installer was waiting for information it never got. Couldn't confirm why the screen was skipped, because the logs were lost on reboot
- Rebooting booted the half-finished install (`localhost login:`), with no user account

### Ubuntu install, attempt 2
- Booted from the USB in a rear USB 3.0 port
- Used **keyboard auto-detection** instead of choosing manually. This time the Finnish layout worked in the installer too
- Same network and storage settings as attempt 1
- The profile screen appeared this time: server name `jerver`, user `jere`
- SSH: installed OpenSSH, imported my key from GitHub (fingerprint matched my ssh-keygen output), password login over SSH turned off
- Skipped Ubuntu Pro (for now....)
- No snaps

### Result
- Installation finished. After reboot the console showed `jerver login:`, so the hostname and user settings were applied this time
- First SSH login from my PC worked: `ssh jere@192.168.0.10`, key only, no password
- Installed 53 pending updates with `sudo apt update && sudo apt full-upgrade -y`
- Set the timezone to Finnish time: `sudo timedatectl set-timezone Europe/Helsinki` (the server was on UTC)

### Lynis baseline (before hardening)
- Installed Lynis 3.1.6 from the Ubuntu repository and ran `sudo lynis audit system`
- **Hardening index: 61/100** (BEFORE HARDENING)





## 2026-12-05 (NIGHT) – Hardening starts

### SSH hardening
- Created `/etc/ssh/sshd_config.d/10-hardening.conf`: no root login, no passwords, `AllowUsers jere`, `MaxAuthTries 3`, `LoginGraceTime 30`, X11 forwarding off, idle sessions closed after ~10 min
- Named the file `10-` on purpose: OpenSSH uses the **first** value it finds and reads files in alphabetical order, so a `99-` file could be overridden by the installer's `50-cloud-init.conf`
- Tested with `sudo sshd -t` before restarting, kept the old session open, and logged in from a new tab
- Verified the active settings with `sudo sshd -T | grep ...`
- Self-test from the server to itself gave `Permission denied (publickey)` with no password prompt, which confirmed password login is off

### Firewall (UFW)
- Default deny incoming, allow outgoing
- SSH allowed **only from the LAN** (192.168.0.0/24) with `limit` (6+ attempts in 30 s gets blocked)
- Allowed SSH **before** enabling the firewall, so I wouldn't lock myself out
- Copied the SSH config to the repo with `scp`

## 2026-12-06 – Hardening continues

### fail2ban
- Installed fail2ban and wrote `/etc/fail2ban/jail.local`: sshd jail (5 fails in 10 min = 1 h ban) and recidive jail (3 bans in a day = 1 week ban), bans done through UFW
- **Problem:** only the sshd jail showed up
- **Cause:** apt started fail2ban right after install, before I wrote my config, and `systemctl enable --now` doesn't restart a running service
- **Solution:** `sudo systemctl restart fail2ban`, then both jails were running
- **Test:** tried logging in as `hacker` from my mom's laptop 5 times. The 6th attempt timed out, fail2ban banned the laptop's IP, and a REJECT rule appeared at the top of UFW. Unbanned it afterwards with `fail2ban-client set sshd unbanip`

### Automatic security updates
- unattended-upgrades was already active. Added my own `52unattended-upgrades-local`: automatic reboot at 04:00 when needed, and removal of old kernels and unused packages
- Verified with `apt-config dump`, a dry run, and `systemctl list-timers`

### Kernel network hardening (sysctl)
- `/etc/sysctl.d/99-hardening.conf`: reverse path filtering, ignore ICMP redirects and source routing, log martian packets, SYN cookies, ignore broadcast pings, hide kernel pointers and dmesg from normal users
- Left IP forwarding alone on purpose (Tailscale or containers might need it later)

### rkhunter
- Installed with `--no-install-recommends` (otherwise it pulls in a mail server)
- First scan gave 3 warnings. Checked each one before whitelisting:
  - PermitRootLogin "not set": rkhunter only reads the main `sshd_config`, not the `.d` folder. Already verified as `no` with `sshd -T`
  - `/etc/.updated` and `/etc/.resolv.conf.systemd-resolved.bak`: both files say inside that systemd created them
- Whitelisted them in `/etc/rkhunter.conf.local`. The re-scan was clean
- Turned on daily scans and automatic baseline updates after apt upgrades (otherwise every update causes false alarms)

### Ubuntu Pro
- Decided **not** to enable it, to keep jerver independent from outside accounts. Main repo security updates and automatic patching are already in place

### Lynis quick wins
- Installed `libpam-tmpdir`, `apt-listchanges`, `debsums`, `apt-show-versions`, `libpam-pwquality`
- More SSH settings: `LogLevel VERBOSE` (logs which key logged in), agent and TCP forwarding off, `MaxSessions 2`, `TCPKeepAlive no`, legal banner
- Legal banner in `/etc/issue` and `/etc/issue.net`
- `UMASK 027` in `/etc/login.defs`. Side effect: files I create with sudo are now root-only (640). Good for security, but I need to remember `chmod` if a non-root service has to read a file
- Blocked unused network protocols (dccp, sctp, rds, tipc) in `/etc/modprobe.d/`
- **Problem:** `apt purge '?config-files'` asked if I want to remove all GRUB 2 files from `/boot/grub`
- **Cause:** the leftover package was `grub-pc` (the legacy BIOS version), but UEFI GRUB uses the same folder
- **Solution:** answered No, then checked `grub.cfg` exists, `grub-efi-amd64` and `shim-signed` are installed, and ran `update-grub`
- Removed the old 7.0.0-30 kernel with `apt autoremove` after checking the list and that the running kernel was 7.0.0-44
- **Reboot test passed:** the server came back by itself, with UFW and both fail2ban jails running

### Lynis suggestions I skipped and why
- GRUB password: physical threat, covered by BIOS password and disabling USB boot
- Separate /home and /var partitions: not worth it on a single-disk home server; LVM has free space if needed
- Changing the SSH port: security through obscurity; SSH is LAN-only and key-only anyway
- Password expiry: NIST SP 800-63B advises against forced periodic password changes, and SSH doesn't use passwords
- Password hashing rounds: Ubuntu already uses yescrypt
- apt-listbugs: uses Debian's bug tracker, doesn't fit Ubuntu
- Remote log host: no second server (yet)
- auditd, process accounting, AIDE, systemd service sandboxing: later / on Minecraft day

### Lynis scores
| Stage | Score |
|---|---|
| Fresh install | 61 |
| + UFW, fail2ban, rkhunter, auto-updates, sysctl | 69 |
| + Lynis quick wins | 75 |

### Repo
- Added all hardening configs to `configs/` and a `.gitattributes` (`* text=auto eol=lf`) so Linux configs keep Linux line endings






## 2026-12-07 – Pi-hole

### Install
- Installed Pi-hole v6 with the official script. Downloaded it first and ran it separately instead of `curl | bash`, because the one-liner can hang on Ubuntu 26.04 and this way I could look at the script before running it as root
- Ran it with `umask 022`, because my hardening set the default to 027 and Pi-hole's own user might not have been able to read its files
- Upstream DNS: Quad9 (filtered, DNSSEC), blocks known malware domains too. Skipped the ECS version for privacy
- Blocklist: StevenBlack (about 80 600 domains)
- UFW: ports 53, 80 and 443 allowed only from the LAN. No DHCP ports, the Deco still handles DHCP

### Testing on my own PC first
- Before: `doubleclick.net` resolved to real addresses through the ISP's DNS. After: `0.0.0.0`
- Query Log showed Pi-hole blocking an Opera domain hidden behind a CNAME
- Cached answers took about 15 µs, forwarded ones about 13 ms

| Service | Result |
|---|---|
| Bank login | Works |
| Moodle, Teams | Works |
| Steam (Deadlock) | Works |
| Discord call | Works |
| Hintaopas links | Works |
| Google sponsored links | Works |

### Whole house
- Set Primary DNS to 192.168.0.10 in the Deco's DHCP settings. Left Secondary empty, because devices could use it to bypass Pi-hole
- Rollback: clear Primary DNS and reconnect the devices
- **Problem:** my iPhone said the network isn't compatible with iCloud Private Relay
- **Cause:** Pi-hole blocks Private Relay's domains by default, because it would bypass the filtering
- **Solution:** chose "Use Without Private Relay" for the home network
- Put my PC back on automatic DNS, and it got Pi-hole from the Deco
- My mom tested it too: no more ads for her hooray 
- **Reboot test passed:** Pi-hole, fail2ban and UFW came back by themselves
- Limitation: if jerver is down, DNS stops working for the whole house
- Gotta take good care of jerver
- Exported the Pi-hole settings with Teleporter. It warned that plain HTTP isn't encrypted, so I switched to the HTTPS admin page (self-signed certificate)

### Change of plans
- Dropped Samba: the family already has enough cloud storage, so nobody would use it
- No backup drive for now, because there's nothing important on jerver yet. Might get a used one when the Minecraft world is in real use

## 2026-12-07 (EVENING) – Minecraft server

### Choosing the server software
- First planned to use Paper, but I want to play the **Homestead 2.0.1** modpack with friends. It needs Fabric (Minecraft 1.20.1), and Paper can't run Fabric mods
- Used the official server pack and Java 21, which its README recommends. Max 8 players

### User and storage
- Made a system user `minecraft` that can't log in and has no sudo
- Made a separate 50 GB LVM volume for `/opt/minecraft`, so a growing world can't fill the system disk and take Pi-hole down with it
- Copied the pack to jerver with `scp` and looked inside the zip and the start script before running anything
- SHA-256 of the zip: `c00faa8e2e98cec40e1d2fcc49a8947fa6db679d9f30a9a0b05d30e98a20d244` (the pack page has no official one to compare with)
- Some files came out of the zip writable by everyone, fixed with `chmod`

### systemd service instead of the start script
- The pack's script restarts the server in a loop. I let systemd handle that, so it also starts at boot and stops cleanly
- 12 GB of RAM for Java, hard limit 18 GB, and lower CPU priority than Pi-hole
- Sandboxed, because it runs about 300 mods from different authors and is open to the internet. It can't see my home folder, can't gain root through sudo and can write almost only to `/opt/minecraft`
- Console commands go through a systemd socket (`/run/minecraft.stdin`)
- **Problem:** I sent whitelist commands, but the log was empty
- **Cause:** I had skipped creating the socket file and hadn't started the server. `tee` had made a normal file where the console should be
- **Solution:** deleted the file, created the socket and started the service

| Service | Exposure score (lower is better) |
|---|---|
| Minecraft | 3.1 |
| Pi-hole | 9.0 |
| SSH | 9.6 |
| fail2ban | 9.6 |

- Left the others as they are: SSH and Pi-hole are only reachable from the LAN, and fail2ban doesn't listen on the network

### Testing
- First start took about 4 minutes, because it had to create the world
- Joined from my own PC and placed a few blocks
- **Restart test passed:** the world was saved, the server was back in about 1 minute and my blocks were still there
- "Can't keep up" showed up twice (2–3 seconds behind), once right after the first start. Need to test lag with more players

### Opening it to the internet
- Whitelist and online mode were on before I opened anything
- UFW and the Deco's port forwarding: only 25565/TCP (game) and 24454/UDP (voice chat)
- An outside status site could see the server, so there's no CGNAT
- Pi-hole's admin page did **not** open from my phone on 4G, which is what I wanted

### Dynamic DNS
- My public IP can change, so I made a free DuckDNS name for friends to use
- Own script, run every 5 minutes by a systemd timer. The token is in a root-only file and not in this repo
- **Problem:** DuckDNS answered `KO`
- **Cause:** the token file was empty (0 bytes), because pasting it into a hidden prompt didn't work
- **Solution:** pasted it with `nano` instead, then got `OK`
- Replaced the real name with a placeholder in the repo, because anyone could look up my IP from it






## 2026-12-08 – Backups

### Change of plans
- Got an unused 240 GB SSD (Kingston UV400) from my own PC, so I got a backup drive for free after all
- SMART check before using it: passed, 59% life left, no reallocated or uncorrectable sectors
- The Dell's caddy is made for 3.5" drives, so the SSD is held in place with duct tape :p

### Nightly backup
- Own script, run by a systemd timer at 06:00. First planned 03:30, but people are sometimes still playing then. Moved the automatic update reboot from 04:00 to 06:30 for the same reason
- Saves the Minecraft server, `/etc`, Pi-hole settings and the list of installed packages. Keeps 7 backups
- Pauses world saving during the copy, so the files don't change halfway
- Stops if the SSD isn't mounted, so it can't fill the system disk by accident
- First run: 1.2 GB in 11 seconds

### Off-site copy
- My PC downloads an encrypted copy to OneDrive every Sunday and keeps 4. With the live data and the SSD, this follows the 3-2-1 rule!!
- The PC fetches the file, so there's no OneDrive login on a server that's open to the internet
- It uses its own SSH key that can only download that one file, and only from the LAN
- Encrypted with `age`. jerver only has the public key, so it can't open the encrypted copies
- **Problem:** `age` on jerver gave an error with the key I made on my PC
- **Cause:** my PC had a newer version that makes post-quantum keys, and Ubuntu's version (1.2.1) doesn't support them
- **Solution:** made a standard key with jerver's version and saved it only on my PC. hackers come get my minecraft world if u can

### Testing
- **Restore test passed:** renamed the world folder, restored it from the backup, and `diff` found no differences. The server started and everything was fine in-game
- **Off-site test passed:** decrypted the copy on my PC, and its SHA-256 matched the backup on jerver
- **Friend test passed:** a friend joined over the internet
- 7 players at once on 7 Dec: no lag, but chunks loaded slowly when exploring. Probably because creating new terrain is heavy for a 4-core CPU

### Still to do
- Check that the first automatic backup ran
- Final Lynis run
- Measure power use





## 2026-12-09 – Maintenance window and final checks

### Server restarted at 06:12
- A friend was kicked from Minecraft, and when they tried to reconnect they got "Connection refused"
- The server was back in about a minute, but I wanted to know why it stopped
- **Cause:** the logs showed that the automatic updates installed a new libc, dbus and kernel at 06:11. After that, needrestart restarted every service using the old libraries, including Minecraft
- Ubuntu runs the updates at a random time between 06:00 and 07:00, so it can happen while people are playing
- **Solution:** fixed the update time to 06:15. Now everything happens in one maintenance window: backup at 06:00, updates at 06:15, reboot at 06:30 only if needed

### Checks
- First automatic backup ran at 06:00: 1.2 GB in 14 seconds
- The kernel update rebooted jerver at 06:30. Everything came back by itself, including the backup SSD
- All firmware is up to date. The NVMe's firmware had been updated earlier
- **Final Lynis score: 75.** It first showed 69, because two security updates had come out after the morning's update run. After installing them, it was back to 75 with all services running


