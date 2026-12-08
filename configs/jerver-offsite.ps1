$ErrorActionPreference = "Stop"
$dest = "$env:OneDriveConsumer\jerver-backup"
$key  = "$env:USERPROFILE\.ssh\jerver_backup"
$tmp  = "$env:TEMP\jerver-download.age"
if (-not $env:OneDriveConsumer) { throw "Personal OneDrive folder not found" }
New-Item -ItemType Directory -Force $dest | Out-Null

# cmd does the redirect because PowerShell 5.1 would corrupt binary data
cmd /c "ssh -T -i `"$key`" -o IdentitiesOnly=yes -o BatchMode=yes jere@192.168.0.10 > `"$tmp`""
if ($LASTEXITCODE -ne 0 -or (Get-Item $tmp).Length -lt 100MB) { throw "Download failed" }
Move-Item -Force $tmp "$dest\jerver-$(Get-Date -Format yyyy-MM-dd).tar.zst.age"

# Keep the 4 newest copies
Get-ChildItem $dest -Filter "jerver-*.age" | Sort-Object Name -Descending | Select-Object -Skip 4 | Remove-Item
