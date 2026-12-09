JERVER

≽^•⩊•^≼

A low-budget Linux home server for a five-person household, built for
Haaga-Helia's Linux Servers course in December 2026. It's in real use:
the family uses it for ad blocking, and friends play Minecraft on it.



WHAT IT DOES
------------

Pi-hole
  DNS and ad blocking for every device at home.
  Reachable only from the home network.

Minecraft
  Modded server (Homestead 2.0.1, Fabric), max 8 players.
  Reachable from the internet, whitelisted players only.

DuckDNS
  Keeps a domain name pointing at the home's changing IP address.

Backups
  Nightly to a second SSD, and a weekly encrypted copy to OneDrive.


HARDWARE
--------

Used Dell OptiPlex 7050 SFF, bought for 140 euros.

  CPU:      Intel Core i5-7500, 4 cores
  RAM:      32 GB DDR4 (16 GB came with it, 16 GB reused from my old PC)
  System:   512 GB NVMe SSD
  Backups:  240 GB SATA SSD, reused from my PC

The small-form-factor model was chosen over mini PCs because it takes
desktop RAM, so my old sticks could be reused instead of buying new ones.


SECURITY
--------

The server is open to the internet, so it's hardened in layers.

  SSH:            key login only, no root login, home network only
  Firewall (UFW): everything blocked by default. Only the Minecraft
                  ports are open to the internet
  fail2ban:       bans IPs after failed logins
  Updates:        automatic security updates in a fixed time window
  Minecraft:      runs as its own user, sandboxed with systemd
  Other:          rkhunter daily scans, kernel network hardening

Lynis hardening index: 61 on a fresh install, 75 at the end with all
services running.


BACKUPS
-------

Follows the 3-2-1 rule: three copies, on two devices, one off-site.

  Every morning at 06:00, the Minecraft server, Pi-hole settings and
  /etc are saved to the backup SSD. 7 backups are kept.

  Every Sunday, my PC downloads an encrypted copy and saves it to
  OneDrive. 4 copies are kept.

  jerver only has the public encryption key, so it can't decrypt the
  off-site copies. The PC uses its own SSH key that can only download
  that one file.

Both a full restore and decrypting the OneDrive copy were tested.


DAILY MAINTENANCE
-----------------

  06:00  Backup
  06:15  Security updates, restarting services if needed
  06:30  Reboot, only if an update needs it


REPOSITORY
----------

  configs/      Configuration files and scripts copied from the server
  docs/log.md   Day-by-day log of what I did, problems and solutions


BUILT WITH
----------

Ubuntu Server 26.04 LTS, systemd, UFW, fail2ban, Pi-hole, Fabric, age,
zstd, Git.

AI (Claude) was used as a guide for planning, creating script and
troubleshooting. Everything was built and tested by me.

Thank you for reading and taking interest!


-Jeremias Pohto ₍^. .^₎⟆