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
- **Why:** OptiPlex BIOS doesn't support XMP, so the Ripjaws run at their default speed and all sticks run at the speed of the slowest one. Doesn't matter for my use. 211 MHz is plenty, esp with 32 gigs of it.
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
  - `ps aux` showed no processes running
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