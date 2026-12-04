\# Project log



(some logs are written by Claude opus 5.5, after I give it a quick rundown of my process. prompted to make writing more clear and correct typos. all logs read and corrected by Jeremias Pohto in case of inaccuracy)



\## 2026-12-04



\### Hardware

\- Bought a used Dell OptiPlex 7050 SFF (i5-7500, 16 GB, 512 GB NVMe) from Tori.fi for €146, pickup 5 Dec

\- Removed 2×8 GB DDR4 sticks from my old PC to upgrade the server to 32 GB DDR4 @ 2400 MHz (max frequency supported by CPU)



\### Installation media

\- Downloaded Ubuntu Server 26.04.1 LTS

\- Verified the ISO with `Get-FileHash` against the official SHA256SUMS: match

\- Flashed the USB with Rufus 4.16 (GPT, UEFI non-CSM)

\- \*\*Problem:\*\* first attempt on an old 8 GB stick failed with error `0xC0030003` ("The system cannot find the path specified")

\- \*\*Solution:\*\* used a newer 64 GB stick, which worked first time. Rufus switched to "Large FAT32" because the drive is over 32 GB; UEFI still reads it as normal FAT32



\### SSH key

\- Generated an Ed25519 key pair on my PC (`ssh-keygen -t ed25519 -C "jere@pc"`) with a passphrase

\- Chose Ed25519 over RSA: shorter keys, faster, and the current recommended default

\- \*\*Problem:\*\* first tried saving the key into a folder in Documents; ssh-keygen expects a file name, and Documents may sync to the cloud

\- \*\*Solution:\*\* used the default location `\~/.ssh/id\_ed25519`, where the SSH client finds it automatically

\- Added the public key to GitHub as an authentication key, so the Ubuntu installer can import it



\### Git and GitHub

\- Installed Git with `winget install Git.Git`, created the public repo `jerver`

\- \*\*Problem:\*\* my first commits used my personal email address, and screenshots were pushed to the public repo. Both would stay visible in the Git history even after deleting them. I realized this is not smart for privacy and security.

\- \*\*Solution:\*\* turned on GitHub's private email setting, set Git to use the no-reply address, then deleted and recreated the repo. I checked the commit email with `git log --format="%an <%ae>"` before pushing

\- Screenshots are now kept in OneDrive instead of the repo



\### Open

\- Router admin login waiting for the password from my family (gateway 192.168.0.1). I need to check DHCP reservation, the DNS setting and the DHCP pool range

