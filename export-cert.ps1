$thumbprint = "FE4ECBE8C8749DE5D9C9E09875BF49940AEB7488"
$cert = Get-ChildItem -Path "Cert:\CurrentUser\My\$thumbprint"
$pwd = ConvertTo-SecureString -String "bitwarden123" -Force -AsPlainText
$pfxPath = "c:\Users\admin\OneDrive\Desktop\dev\passwordmanager\server\dev\ssl-certs\passmanager.dev0-1.com.pfx"

Export-PfxCertificate -Cert $cert -FilePath $pfxPath -Password $pwd
Write-Host "Certificate exported to: $pfxPath"