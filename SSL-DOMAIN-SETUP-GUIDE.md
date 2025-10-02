# 🔐 Bitwarden Password Manager - SSL Domain Setup Guide
## Domain: passmanager.dev0-1.com

This guide provides complete instructions for setting up SSL and domain configuration for your Bitwarden password manager development environment.

## 📋 Prerequisites

- Windows 10/11 with PowerShell
- Administrator privileges
- Apache or Nginx web server
- .NET SDK (for Bitwarden server)
- Node.js and npm (for Bitwarden client)

## 🔧 Quick Setup

### 1. Run the Hosts File Update (Required)
```powershell
# Run as Administrator
.\update-hosts.ps1
```

### 2. Install SSL Certificate

#### For IIS (Windows):
1. Open IIS Manager
2. Import certificate: `server\dev\ssl-certs\passmanager.dev0-1.com.pfx`
3. Password: `bitwarden123`
4. Bind certificate to site on port 443

#### For Apache:
```bash
# Copy configuration
cp apache-passmanager.conf /etc/apache2/sites-available/passmanager.dev0-1.com.conf

# Extract certificate files (if needed)
openssl pkcs12 -in passmanager.dev0-1.com.pfx -out passmanager.dev0-1.com.crt -nokeys -passin pass:bitwarden123
openssl pkcs12 -in passmanager.dev0-1.com.pfx -out passmanager.dev0-1.com.key -nocerts -nodes -passin pass:bitwarden123

# Enable site
a2ensite passmanager.dev0-1.com
systemctl reload apache2
```

#### For Nginx:
```bash
# Copy configuration
cp nginx-passmanager.conf /etc/nginx/sites-available/passmanager.dev0-1.com

# Update certificate paths in config file
sed -i 's|/path/to/certs/|/etc/nginx/ssl/|g' /etc/nginx/sites-available/passmanager.dev0-1.com

# Extract and install certificates
openssl pkcs12 -in passmanager.dev0-1.com.pfx -out /etc/nginx/ssl/passmanager.dev0-1.com.crt -nokeys -passin pass:bitwarden123
openssl pkcs12 -in passmanager.dev0-1.com.pfx -out /etc/nginx/ssl/passmanager.dev0-1.com.key -nocerts -nodes -passin pass:bitwarden123

# Enable site
ln -s /etc/nginx/sites-available/passmanager.dev0-1.com /etc/nginx/sites-enabled/
nginx -t && systemctl reload nginx
```

### 3. Start Bitwarden Services

#### Start API Server:
```powershell
cd server
dotnet run --project src/Api/Api.csproj --urls "https://127.0.0.1:5001"
```

#### Start Additional Services (if needed):
```powershell
# Identity Server
dotnet run --project src/Identity/Identity.csproj --urls "https://127.0.0.1:33657"

# Events Server  
dotnet run --project src/Events/Events.csproj --urls "https://127.0.0.1:46274"

# Notifications Server
dotnet run --project src/Notifications/Notifications.csproj --urls "https://127.0.0.1:61841"
```

#### Start Web Client:
```powershell
cd clients/apps/web
npm run build:oss:watch
```

### 4. Access Your Application
🌐 **Main URL**: https://passmanager.dev0-1.com

## 📁 Generated Files

| File | Purpose |
|------|---------|
| `apache-passmanager.conf` | Apache virtual host configuration |
| `nginx-passmanager.conf` | Nginx server configuration |
| `ssl-certs/passmanager.dev0-1.com.pfx` | SSL certificate (PKCS#12 format) |
| `clients/apps/web/config/local.json` | Client configuration |
| `server/src/Api/Properties/launchSettings.json` | Server HTTPS configuration |
| `update-hosts.ps1` | Hosts file update script |

## 🔐 SSL Certificate Details

- **Domain**: passmanager.dev0-1.com
- **Subject Alternative Names**: 
  - passmanager.dev0-1.com
  - www.passmanager.dev0-1.com
  - api.passmanager.dev0-1.com
  - identity.passmanager.dev0-1.com
  - localhost
- **Certificate Format**: PKCS#12 (.pfx)
- **Certificate Password**: `bitwarden123`
- **Validity**: 365 days
- **Key Algorithm**: RSA 2048-bit

## 🌐 URL Structure

| Service | URL | Local Backend |
|---------|-----|---------------|
| Web Application | https://passmanager.dev0-1.com | webpack dev server :8080 |
| API | https://passmanager.dev0-1.com/api | https://127.0.0.1:5001 |
| Identity | https://passmanager.dev0-1.com/identity | https://127.0.0.1:33657 |
| Events | https://passmanager.dev0-1.com/events | https://127.0.0.1:46274 |
| Notifications | https://passmanager.dev0-1.com/notifications | https://127.0.0.1:61841 |

## 🔧 Configuration Options

### Path-Based Routing (Default)
All services are accessible under the main domain with different paths:
- ✅ Easier to set up
- ✅ Single SSL certificate
- ✅ Works well with reverse proxy

### Subdomain-Based Routing (Alternative)
Each service has its own subdomain:
- 🔧 Requires DNS configuration for each subdomain
- 🔧 More complex web server setup
- ✅ Better service isolation

## 🚨 Troubleshooting

### Common Issues:

1. **"Site can't be reached"**
   - Verify hosts file entries
   - Check if web server is running
   - Ensure port 443 is not blocked

2. **SSL Certificate Warnings**
   - Normal for self-signed certificates
   - Click "Advanced" → "Proceed to passmanager.dev0-1.com"
   - Or import certificate to trusted root store

3. **API Connection Errors**
   - Verify backend services are running
   - Check proxy configuration in web server
   - Ensure SSL proxy settings allow self-signed certificates

4. **WebSocket Connection Issues**
   - Check notifications service is running
   - Verify WebSocket proxy configuration
   - Test with browser developer tools

### Debug Commands:

```powershell
# Check if hosts file entries exist
Get-Content C:\Windows\System32\drivers\etc\hosts | Select-String "passmanager"

# Test DNS resolution
nslookup passmanager.dev0-1.com

# Check if ports are listening
netstat -an | findstr ":443"
netstat -an | findstr ":5001"

# Test SSL certificate
curl -k https://passmanager.dev0-1.com
```

## 🔄 Reverting Changes

To remove the domain setup:

1. **Remove hosts file entries:**
   ```powershell
   # Edit C:\Windows\System32\drivers\etc\hosts
   # Remove lines containing passmanager.dev0-1.com
   ```

2. **Remove SSL certificate:**
   ```powershell
   # Open certmgr.msc
   # Navigate to Personal > Certificates
   # Delete passmanager.dev0-1.com certificates
   ```

3. **Disable web server sites:**
   ```bash
   # Apache
   a2dissite passmanager.dev0-1.com
   
   # Nginx
   rm /etc/nginx/sites-enabled/passmanager.dev0-1.com
   ```

## 📞 Support

If you encounter issues:

1. Check the troubleshooting section above
2. Verify all prerequisites are installed
3. Ensure you have administrator privileges
4. Check web server error logs
5. Review Bitwarden server logs

## 🔒 Security Notes

⚠️ **Important**: This setup is for development only!

- SSL certificates are self-signed (not trusted by browsers)
- Passwords are stored in plain text in configuration files
- No production security hardening applied
- Local-only access (127.0.0.1)

For production deployment, use:
- Valid SSL certificates from a trusted CA
- Proper secret management
- Security hardening
- Load balancing and redundancy