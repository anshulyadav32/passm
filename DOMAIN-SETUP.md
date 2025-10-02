# Bitwarden Password Manager - Domain Configuration
# Domain: passmanager.dev0-1.com

## SSL Certificate Information
- **Certificate Thumbprint**: 21137B351308C673DB34F37B881BA563D7ACCBF2
- **Subject**: CN=passmanager.dev0-1.com
- **DNS Names**: 
  - passmanager.dev0-1.com
  - www.passmanager.dev0-1.com
  - api.passmanager.dev0-1.com
  - identity.passmanager.dev0-1.com
- **Location**: Cert:\CurrentUser\My

## URL Configuration
- **Web Vault**: https://passmanager.dev0-1.com
- **API**: https://api.passmanager.dev0-1.com:5001
- **Identity**: https://identity.passmanager.dev0-1.com:33657
- **Events**: https://passmanager.dev0-1.com:46274
- **Notifications**: https://passmanager.dev0-1.com:61841

## Server Configuration
- **API Server**: Port 5001 (HTTPS)
- **Identity Server**: Port 33657 (HTTPS)
- **Events Server**: Port 46274 (HTTPS)
- **Notifications Server**: Port 61841 (HTTPS)

## Client Configuration
- **Development Port**: 443 (HTTPS)
- **Configuration File**: `/clients/apps/web/config/local.json`

## Web Server Options

### Option 1: IIS (Windows)
- Use `web.config` file in `/clients/apps/web/`
- Configure SSL certificate binding in IIS Manager
- Set up URL rewrite rules for API proxying

### Option 2: Nginx
- Use `nginx-passmanager.conf` configuration
- Update SSL certificate paths in configuration
- Restart nginx service

## Local Development Setup

### 1. Hosts File (requires admin privileges)
Run the PowerShell script:
```powershell
.\update-hosts.ps1
```

Or manually add to `C:\Windows\System32\drivers\etc\hosts`:
```
127.0.0.1 passmanager.dev0-1.com
127.0.0.1 www.passmanager.dev0-1.com
127.0.0.1 api.passmanager.dev0-1.com
127.0.0.1 identity.passmanager.dev0-1.com
```

### 2. Start Services
```bash
# Start API Server (from server directory)
dotnet run --project src/Api/Api.csproj --urls "https://api.passmanager.dev0-1.com:5001"

# Start Web Client (from clients/apps/web directory)
npm run build:oss:watch
```

### 3. Access Application
- Open browser to: https://passmanager.dev0-1.com
- Accept SSL certificate warning (self-signed certificate)

## Security Notes
- SSL certificates are self-signed for development only
- Do not use in production environment
- Certificate password: bitwarden123 (if exported)

## Troubleshooting
1. **Certificate Issues**: Ensure certificate is installed in CurrentUser\My store
2. **DNS Issues**: Verify hosts file entries and flush DNS cache
3. **Proxy Errors**: Check that all backend services are running on correct ports
4. **CORS Issues**: Ensure allowed hosts include the new domain