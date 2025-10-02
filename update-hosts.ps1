# PowerShell script to update hosts file for passmanager.dev0-1.com development

# Check if running as Administrator
if (-NOT ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")) {
    Write-Warning "This script requires Administrator privileges. Please run PowerShell as Administrator."
    Write-Host "Attempting to restart with admin privileges..." -ForegroundColor Yellow
    Start-Process powershell.exe "-File `"$PSCommandPath`"" -Verb RunAs
    exit
}

$hostsFile = "$env:SystemRoot\System32\drivers\etc\hosts"
$domain = "passmanager.dev0-1.com"

# Backup hosts file
$backupFile = "$hostsFile.backup.$(Get-Date -Format 'yyyyMMdd-HHmmss')"
Copy-Item $hostsFile $backupFile
Write-Host "Hosts file backed up to: $backupFile" -ForegroundColor Green

# Entries to add
$entries = @(
    "127.0.0.1 passmanager.dev0-1.com",
    "127.0.0.1 www.passmanager.dev0-1.com",
    "127.0.0.1 api.passmanager.dev0-1.com",
    "127.0.0.1 identity.passmanager.dev0-1.com"
)

Write-Host "Updating hosts file..." -ForegroundColor Green

# Read current hosts file
$currentHosts = Get-Content $hostsFile

# Check if entries already exist
$updated = $false
foreach ($entry in $entries) {
    if ($currentHosts -notcontains $entry) {
        Add-Content -Path $hostsFile -Value $entry
        Write-Host "Added: $entry" -ForegroundColor Yellow
        $updated = $true
    } else {
        Write-Host "Already exists: $entry" -ForegroundColor Gray
    }
}

if ($updated) {
    Write-Host "`nHosts file updated successfully!" -ForegroundColor Green
} else {
    Write-Host "`nNo changes needed - all entries already exist." -ForegroundColor Green
}

# Flush DNS cache
Write-Host "Flushing DNS cache..." -ForegroundColor Cyan
ipconfig /flushdns | Out-Null
Write-Host "DNS cache flushed." -ForegroundColor Green

Write-Host "`n=== Domain Setup Complete! ===" -ForegroundColor Cyan
Write-Host "You can now access:" -ForegroundColor White
Write-Host "  🌐 Web Application: https://passmanager.dev0-1.com" -ForegroundColor Green
Write-Host "  🔗 API Endpoint: https://passmanager.dev0-1.com/api" -ForegroundColor Green
Write-Host "  🔐 Identity Server: https://passmanager.dev0-1.com/identity" -ForegroundColor Green

Write-Host "`nNext steps:" -ForegroundColor Yellow
Write-Host "1. Configure your web server (Apache/Nginx) with the provided configuration files" -ForegroundColor White
Write-Host "2. Install the SSL certificate in your web server" -ForegroundColor White
Write-Host "3. Start your Bitwarden server and client applications" -ForegroundColor White
Write-Host "4. Test the setup by visiting https://passmanager.dev0-1.com" -ForegroundColor White

Write-Host "`nPress any key to continue..." -ForegroundColor Gray
$null = $Host.UI.RawUI.ReadKey("NoEcho,IncludeKeyDown")