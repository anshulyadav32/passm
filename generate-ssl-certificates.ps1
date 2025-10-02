# Enhanced SSL Certificate Generation Script for passmanager.dev0-1.com
# This script creates certificates in multiple formats for different web servers

$domain = "passmanager.dev0-1.com"
$certDir = ".\ssl-certs"
$opensslPath = "openssl" # Assumes OpenSSL is in PATH

# Create certificates directory
if (!(Test-Path $certDir)) {
    New-Item -ItemType Directory -Path $certDir -Force
    Write-Host "Created directory: $certDir" -ForegroundColor Green
}

Write-Host "=== Generating SSL Certificates for $domain ===" -ForegroundColor Cyan

# Method 1: Using OpenSSL (if available)
try {
    # Test if OpenSSL is available
    & $opensslPath version 2>$null
    $opensslAvailable = $true
    Write-Host "OpenSSL detected, generating certificates..." -ForegroundColor Green
} catch {
    $opensslAvailable = $false
    Write-Host "OpenSSL not found, using PowerShell certificates..." -ForegroundColor Yellow
}

if ($opensslAvailable) {
    # Generate private key
    & $opensslPath genrsa -out "$certDir\$domain.key" 2048
    
    # Create certificate signing request
    $configContent = @"
[req]
distinguished_name = req_distinguished_name
req_extensions = v3_req
prompt = no

[req_distinguished_name]
C = US
ST = Development
L = Local
O = Bitwarden Dev
OU = IT Department
CN = $domain

[v3_req]
keyUsage = keyEncipherment, dataEncipherment
extendedKeyUsage = serverAuth
subjectAltName = @alt_names

[alt_names]
DNS.1 = $domain
DNS.2 = www.$domain
DNS.3 = api.$domain
DNS.4 = identity.$domain
DNS.5 = localhost
IP.1 = 127.0.0.1
"@
    
    $configContent | Out-File -FilePath "$certDir\$domain.conf" -Encoding ASCII
    
    # Generate certificate signing request
    & $opensslPath req -new -key "$certDir\$domain.key" -out "$certDir\$domain.csr" -config "$certDir\$domain.conf"
    
    # Generate self-signed certificate
    & $opensslPath x509 -req -days 365 -in "$certDir\$domain.csr" -signkey "$certDir\$domain.key" -out "$certDir\$domain.crt" -extensions v3_req -extfile "$certDir\$domain.conf"
    
    # Create PEM format (certificate + key combined)
    Get-Content "$certDir\$domain.crt", "$certDir\$domain.key" | Set-Content "$certDir\$domain.pem"
    
    # Create PFX format for Windows/IIS
    & $opensslPath pkcs12 -export -out "$certDir\$domain.pfx" -inkey "$certDir\$domain.key" -in "$certDir\$domain.crt" -password pass:bitwarden123
    
    Write-Host "OpenSSL certificates generated successfully!" -ForegroundColor Green
} else {
    # Fallback: Use PowerShell New-SelfSignedCertificate
    Write-Host "Generating certificates using PowerShell..." -ForegroundColor Yellow
    
    $params = @{
        'Subject' = "CN=$domain"
        'DnsName' = @($domain, "www.$domain", "api.$domain", "identity.$domain", "localhost")
        'KeyAlgorithm' = 'RSA'
        'KeyLength' = 2048
        'NotAfter' = (Get-Date).AddDays(365)
        'CertStoreLocation' = 'Cert:\CurrentUser\My'
        'KeyUsage' = 'DigitalSignature', 'KeyEncipherment'
        'TextExtension' = @("2.5.29.37={text}1.3.6.1.5.5.7.3.1")
    }
    
    $cert = New-SelfSignedCertificate @params
    
    # Export to PFX
    $certPassword = ConvertTo-SecureString -String "bitwarden123" -Force -AsPlainText
    Export-PfxCertificate -Cert $cert -FilePath "$certDir\$domain.pfx" -Password $certPassword
    
    # Export to CRT (Base64)
    Export-Certificate -Cert $cert -FilePath "$certDir\$domain.cer" -Type CERT
    
    # Convert CER to CRT format
    $certContent = Get-Content "$certDir\$domain.cer" -Encoding Byte
    $certBase64 = [System.Convert]::ToBase64String($certContent)
    $certPem = "-----BEGIN CERTIFICATE-----`n"
    for ($i = 0; $i -lt $certBase64.Length; $i += 64) {
        $line = $certBase64.Substring($i, [Math]::Min(64, $certBase64.Length - $i))
        $certPem += "$line`n"
    }
    $certPem += "-----END CERTIFICATE-----"
    $certPem | Out-File -FilePath "$certDir\$domain.crt" -Encoding ASCII
    
    Write-Host "PowerShell certificates generated!" -ForegroundColor Green
    Write-Host "Note: Private key export requires additional steps for PowerShell certificates" -ForegroundColor Yellow
}

# Create installation instructions
$instructions = @"
# SSL Certificate Installation Instructions

## Files Generated:
- $domain.crt  : Certificate file (for Apache/Nginx)
- $domain.key  : Private key file (for Apache/Nginx) - OpenSSL only
- $domain.pem  : Combined certificate + key (for some applications)
- $domain.pfx  : PKCS#12 format (for Windows/IIS)
- $domain.conf : OpenSSL configuration file

## Certificate Details:
- Domain: $domain
- Subject Alternative Names: www.$domain, api.$domain, identity.$domain, localhost
- Validity: 365 days
- Key Algorithm: RSA 2048-bit
- Password (for PFX): bitwarden123

## Installation Commands:

### For Apache:
sudo cp $domain.crt /etc/ssl/certs/
sudo cp $domain.key /etc/ssl/private/
sudo chmod 644 /etc/ssl/certs/$domain.crt
sudo chmod 600 /etc/ssl/private/$domain.key

### For Nginx:
sudo cp $domain.crt /etc/nginx/ssl/
sudo cp $domain.key /etc/nginx/ssl/
sudo chmod 644 /etc/nginx/ssl/$domain.crt
sudo chmod 600 /etc/nginx/ssl/$domain.key

### For Windows/IIS:
1. Double-click $domain.pfx
2. Import to Local Machine > Personal
3. Use password: bitwarden123
"@

$instructions | Out-File -FilePath "$certDir\INSTALLATION.txt" -Encoding UTF8

Write-Host "`n=== Certificate Generation Complete! ===" -ForegroundColor Green
Write-Host "Certificates saved to: $certDir" -ForegroundColor Yellow
Write-Host "Check INSTALLATION.txt for setup instructions" -ForegroundColor Yellow

# List generated files
Write-Host "`nGenerated files:" -ForegroundColor Cyan
Get-ChildItem $certDir | ForEach-Object { Write-Host "  $($_.Name)" -ForegroundColor White }