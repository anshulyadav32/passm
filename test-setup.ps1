# SSL Domain Setup Test Script
Write-Host "=== Bitwarden SSL Domain Setup Test ===" -ForegroundColor Cyan

# Test 1: Check hosts file entries
Write-Host "`n1. Testing hosts file entries..." -ForegroundColor Yellow
$hostsFile = "$env:SystemRoot\System32\drivers\etc\hosts"
$hostsContent = Get-Content $hostsFile
$domains = @("passmanager.dev0-1.com", "www.passmanager.dev0-1.com", "api.passmanager.dev0-1.com", "identity.passmanager.dev0-1.com")

foreach ($domain in $domains) {
    if ($hostsContent | Select-String $domain) {
        Write-Host "  ✅ $domain" -ForegroundColor Green
    } else {
        Write-Host "  ❌ $domain - Missing from hosts file" -ForegroundColor Red
    }
}

# Test 2: Check SSL certificate
Write-Host "`n2. Testing SSL certificate..." -ForegroundColor Yellow
$certThumbprint = "FE4ECBE8C8749DE5D9C9E09875BF49940AEB7488"
$cert = Get-ChildItem -Path "Cert:\CurrentUser\My" | Where-Object { $_.Thumbprint -eq $certThumbprint }

if ($cert) {
    Write-Host "  ✅ SSL certificate found" -ForegroundColor Green
    Write-Host "    Subject: $($cert.Subject)" -ForegroundColor Gray
    Write-Host "    Expires: $($cert.NotAfter)" -ForegroundColor Gray
} else {
    Write-Host "  ❌ SSL certificate not found" -ForegroundColor Red
}

# Test 3: Check configuration files
Write-Host "`n3. Testing configuration files..." -ForegroundColor Yellow
$configFiles = @(
    "c:\Users\admin\OneDrive\Desktop\dev\passwordmanager\clients\apps\web\config\local.json",
    "c:\Users\admin\OneDrive\Desktop\dev\passwordmanager\server\src\Api\Properties\launchSettings.json",
    "c:\Users\admin\OneDrive\Desktop\dev\passwordmanager\apache-passmanager.conf",
    "c:\Users\admin\OneDrive\Desktop\dev\passwordmanager\nginx-passmanager.conf"
)

foreach ($file in $configFiles) {
    if (Test-Path $file) {
        Write-Host "  ✅ $(Split-Path $file -Leaf)" -ForegroundColor Green
    } else {
        Write-Host "  ❌ $(Split-Path $file -Leaf) - File not found" -ForegroundColor Red
    }
}

# Test 4: DNS Resolution
Write-Host "`n4. Testing DNS resolution..." -ForegroundColor Yellow
try {
    $dnsResult = Resolve-DnsName "passmanager.dev0-1.com" -ErrorAction SilentlyContinue
    if ($dnsResult -and $dnsResult.IPAddress -contains "127.0.0.1") {
        Write-Host "  ✅ DNS resolution working" -ForegroundColor Green
    } else {
        Write-Host "  ❌ DNS resolution failed or incorrect IP" -ForegroundColor Red
    }
} catch {
    Write-Host "  ❌ DNS resolution error: $($_.Exception.Message)" -ForegroundColor Red
}

# Test 5: Port availability
Write-Host "`n5. Testing port availability..." -ForegroundColor Yellow
$ports = @(443, 5001, 8080, 33657, 46274, 61841)
foreach ($port in $ports) {
    try {
        $connection = Test-NetConnection -ComputerName "127.0.0.1" -Port $port -InformationLevel Quiet -WarningAction SilentlyContinue
        if ($connection) {
            Write-Host "  ✅ Port $port - In use" -ForegroundColor Green
        } else {
            Write-Host "  ⚠️  Port $port - Available" -ForegroundColor Yellow
        }
    } catch {
        Write-Host "  ⚠️  Port $port - Available" -ForegroundColor Yellow
    }
}

Write-Host "`n=== Test Complete ===" -ForegroundColor Cyan
Write-Host "`nNext steps:" -ForegroundColor White
Write-Host "1. If hosts file entries are missing, run update-hosts.ps1 as Administrator" -ForegroundColor Gray
Write-Host "2. Configure your web server (Apache/Nginx) with the provided configuration" -ForegroundColor Gray
Write-Host "3. Start your Bitwarden services" -ForegroundColor Gray
Write-Host "4. Access https://passmanager.dev0-1.com" -ForegroundColor Gray