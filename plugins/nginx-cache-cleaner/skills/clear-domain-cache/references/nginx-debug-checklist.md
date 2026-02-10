# Nginx Debugging Checklist for Domain Access Issues

When debugging Nginx configurations and dealing with inconsistent domain access behavior, work through this systematic checklist to isolate and resolve issues.

## Pre-Debugging: Clear Client State

Before testing Nginx configuration, establish a clean client environment:

### 1. Clear DNS Cache

```bash
# macOS
sudo dscacheutil -flushcache
sudo killall -HUP mDNSResponder

# Linux (systemd)
sudo resolvectl flush-caches
# or
sudo systemd-resolve --flush-caches

# Linux (nscd)
sudo systemctl restart nscd

# Linux (dnsmasq)
sudo systemctl restart dnsmasq
```

**Verify:**
```bash
dig example.com +short
# or
nslookup example.com
```

### 2. Clear Browser Caches

- **HSTS Cache**: See `references/browser-hsts-guide.md` for detailed steps
- **HTTP Cache**: Clear browsing data (all time)
- **Cookies**: Clear site cookies
- **Best practice**: Use curl for testing to avoid browser caches entirely

### 3. Verify Clean State

```bash
# Test domain with curl (bypasses all browser caches)
curl -I -L http://example.com
curl -I -L https://example.com

# Use test-domain.sh script for comprehensive checks
./scripts/test-domain.sh example.com
```

## Nginx Configuration Debugging

### 1. Validate Configuration Syntax

```bash
# Test configuration syntax
sudo nginx -t

# Expected output:
# nginx: the configuration file /etc/nginx/nginx.conf syntax is ok
# nginx: configuration file /etc/nginx/nginx.conf test is successful
```

**Common syntax errors:**
- Missing semicolons
- Unmatched braces
- Invalid directives
- Typos in variable names

### 2. Check Configuration Files

```bash
# Main configuration
cat /etc/nginx/nginx.conf

# Site configurations
ls -la /etc/nginx/sites-enabled/
cat /etc/nginx/sites-enabled/example.com

# Included configurations
grep -r "include" /etc/nginx/
```

**What to check:**
- Correct `server_name` directive
- Proper `listen` directives (80 for HTTP, 443 for HTTPS)
- SSL certificate paths (if using HTTPS)
- Root directory and index files
- Location blocks and their order
- Upstream definitions (if using proxy_pass)

### 3. Reload/Restart Nginx

```bash
# Reload (preferred - graceful)
sudo nginx -s reload

# Restart (kills all connections)
sudo systemctl restart nginx

# Check status
sudo systemctl status nginx

# Verify process is running
ps aux | grep nginx
```

### 4. Check Nginx Logs

```bash
# Error log (most important for debugging)
sudo tail -f /var/log/nginx/error.log

# Access log
sudo tail -f /var/log/nginx/access.log

# Site-specific logs (if configured)
sudo tail -f /var/log/nginx/example.com.error.log
sudo tail -f /var/log/nginx/example.com.access.log

# Watch logs in real-time while testing
sudo tail -f /var/log/nginx/error.log /var/log/nginx/access.log
```

**What to look for:**
- 404 errors → Check root directory and file paths
- 403 errors → Check file permissions
- 502/504 errors → Check upstream services
- SSL errors → Check certificate configuration
- Redirect loops → Check redirect rules

### 5. Check File Permissions

```bash
# Nginx user (usually www-data or nginx)
ps aux | grep nginx | head -1

# Check ownership and permissions
ls -la /var/www/html/
ls -la /path/to/your/site/

# Fix permissions if needed
sudo chown -R www-data:www-data /var/www/html/
sudo chmod -R 755 /var/www/html/
sudo chmod 644 /var/www/html/index.html
```

**Permission checklist:**
- Nginx process user can read all files
- Directories: 755 (rwxr-xr-x)
- Files: 644 (rw-r--r--)
- No files owned by root unless necessary

### 6. Verify DNS Resolution

```bash
# Check A record
dig example.com A +short

# Check AAAA record (IPv6)
dig example.com AAAA +short

# Check from specific DNS server
dig @8.8.8.8 example.com

# Full DNS query
dig example.com ANY
```

**Common issues:**
- Domain resolves to wrong IP
- DNS propagation not complete
- Local /etc/hosts override
- DNS caching

### 7. Check /etc/hosts

```bash
# Check for local overrides
cat /etc/hosts | grep example.com

# If testing locally, ensure correct mapping
# 127.0.0.1 example.com
```

### 8. Verify Port Binding

```bash
# Check what's listening on port 80/443
sudo lsof -i :80
sudo lsof -i :443

# Or using netstat
sudo netstat -tlnp | grep :80
sudo netstat -tlnp | grep :443

# Or using ss
sudo ss -tlnp | grep :80
```

**Common issues:**
- Another service using port 80/443 (Apache, other web server)
- Nginx not binding to correct interface
- Firewall blocking ports

### 9. Test Nginx Directly

```bash
# Test from localhost (bypasses DNS)
curl -I http://localhost
curl -I -H "Host: example.com" http://localhost

# Test specific server block
curl -I -H "Host: example.com" http://127.0.0.1

# Test HTTPS with self-signed cert
curl -I -k https://localhost
```

### 10. Check Firewall Rules

```bash
# Check firewall status (UFW - Ubuntu)
sudo ufw status

# Check iptables
sudo iptables -L -n

# Check if ports are open
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
```

## Server Block Configuration Review

### Essential Directives

```nginx
server {
    # Listen directive - MUST match expected protocol
    listen 80;                           # HTTP
    listen [::]:80;                      # HTTP IPv6
    listen 443 ssl http2;                # HTTPS with HTTP/2
    listen [::]:443 ssl http2;           # HTTPS IPv6

    # Server name - MUST match requested domain
    server_name example.com www.example.com;

    # Document root - MUST exist and be readable
    root /var/www/example.com/html;
    index index.html index.htm;

    # Access and error logs - helpful for debugging
    access_log /var/log/nginx/example.com.access.log;
    error_log /var/log/nginx/example.com.error.log;

    # SSL configuration (for HTTPS)
    ssl_certificate /etc/nginx/ssl/example.com.crt;
    ssl_certificate_key /etc/nginx/ssl/example.com.key;

    # Location block
    location / {
        try_files $uri $uri/ =404;
    }
}
```

### Common Configuration Mistakes

**1. Wrong server_name:**
```nginx
# Wrong - typo in domain
server_name exmaple.com;  # Missing 'a'

# Correct
server_name example.com www.example.com;
```

**2. Missing default_server:**
```nginx
# If this is the only site or main site
listen 80 default_server;
```

**3. Incorrect redirect configuration:**
```nginx
# Wrong - redirect loop
server {
    listen 80;
    server_name example.com;
    return 301 https://$server_name$request_uri;  # If HSTS is active, creates loop
}

# Better - be explicit
server {
    listen 80;
    server_name example.com www.example.com;
    return 301 https://example.com$request_uri;
}
```

**4. HSTS header issues:**
```nginx
# Problematic for debugging
add_header Strict-Transport-Security "max-age=31536000; includeSubDomains; preload" always;

# Better for debugging - short max-age
add_header Strict-Transport-Security "max-age=60" always;

# Best for debugging - conditional HSTS
map $host $sts_header {
    default "max-age=31536000";
    "~^(localhost|.*\.test)$" "";
}
add_header Strict-Transport-Security $sts_header always;
```

## Testing Matrix

Test all combinations to ensure consistent behavior:

| Client | Protocol | Expected Behavior | Test Command |
|--------|----------|-------------------|--------------|
| curl | HTTP | See Nginx response | `curl -I http://example.com` |
| curl | HTTPS | See Nginx response | `curl -I https://example.com` |
| Browser (no cache) | HTTP | See Nginx response | Clear cache, use incognito |
| Browser (no cache) | HTTPS | See Nginx response | Clear cache, use incognito |
| Browser (with cache) | HTTP | May see cached version | Normal browsing |
| Browser (with HSTS) | HTTP | Force upgrade to HTTPS | After receiving HSTS header |

### Curl Testing Commands

```bash
# Basic HTTP test
curl -I http://example.com

# Basic HTTPS test
curl -I https://example.com

# Follow redirects
curl -I -L http://example.com

# Verbose output (shows TLS handshake, headers)
curl -v https://example.com

# Test specific path
curl -I http://example.com/api/health

# Cache-bypassing headers
curl -I -H "Cache-Control: no-cache" -H "Pragma: no-cache" http://example.com

# Test with specific Host header (useful for testing before DNS changes)
curl -I -H "Host: example.com" http://192.168.1.100

# Ignore SSL certificate errors (for self-signed certs)
curl -I -k https://example.com

# Show timing information
curl -I -w "Time: %{time_total}s\nHTTP Code: %{http_code}\n" https://example.com

# Test from specific IP (bypassing DNS)
curl -I --resolve example.com:443:192.168.1.100 https://example.com
```

## Systematic Debugging Process

Follow this order to efficiently isolate issues:

### Phase 1: Verify Nginx is Working

1. ✅ Nginx process running: `ps aux | grep nginx`
2. ✅ Configuration valid: `sudo nginx -t`
3. ✅ Ports open: `sudo lsof -i :80`
4. ✅ Localhost responds: `curl -I http://localhost`

### Phase 2: Verify DNS Resolution

1. ✅ Domain resolves: `dig example.com +short`
2. ✅ Resolves to correct IP: Compare with server IP
3. ✅ No /etc/hosts override: `grep example.com /etc/hosts`
4. ✅ DNS cache cleared: Run flush-dns.sh

### Phase 3: Verify Server Configuration

1. ✅ Correct server_name: Check nginx config
2. ✅ Correct listen directives: Check nginx config
3. ✅ Document root exists: `ls -la /var/www/example.com/html`
4. ✅ Files readable: Check permissions
5. ✅ No errors in logs: `tail /var/log/nginx/error.log`

### Phase 4: Verify Client State

1. ✅ DNS cache cleared: Run flush-dns.sh
2. ✅ HSTS cache cleared: See browser-hsts-guide.md
3. ✅ Browser cache cleared: Use incognito or curl
4. ✅ Curl test successful: `curl -I http://example.com`

### Phase 5: Verify End-to-End

1. ✅ HTTP works from curl
2. ✅ HTTPS works from curl
3. ✅ HTTP works from browser (incognito)
4. ✅ HTTPS works from browser (incognito)
5. ✅ Behavior consistent across clients

## Common Scenarios and Solutions

### Scenario 1: Domain Works in Curl, Not in Browser

**Likely cause:** Browser cache (HSTS, HTTP cache, DNS cache)

**Solution:**
1. Clear browser HSTS cache (see browser-hsts-guide.md)
2. Clear browser cookies and cache
3. Test in incognito mode
4. Check for HSTS header in response: `curl -I https://example.com | grep -i strict`

### Scenario 2: Domain Works on Server, Not from Remote Client

**Likely cause:** Firewall or DNS issue

**Solution:**
1. Check firewall: `sudo ufw status`
2. Open ports: `sudo ufw allow 80/tcp && sudo ufw allow 443/tcp`
3. Verify DNS from client: `dig example.com @8.8.8.8`
4. Test direct IP access: `curl -I -H "Host: example.com" http://SERVER_IP`

### Scenario 3: HTTP Works, HTTPS Doesn't

**Likely cause:** SSL certificate issue

**Solution:**
1. Check certificate files exist: `ls -la /etc/nginx/ssl/`
2. Verify certificate: `openssl x509 -in /etc/nginx/ssl/example.com.crt -text -noout`
3. Check private key: `openssl rsa -in /etc/nginx/ssl/example.com.key -check`
4. Check Nginx error log: `tail /var/log/nginx/error.log`
5. Test with self-signed cert acceptance: `curl -I -k https://example.com`

### Scenario 4: Inconsistent Behavior Across Clients

**Likely cause:** Different cache states

**Solution:**
1. Clear all client caches (DNS, HSTS, browser)
2. Use curl as baseline (no cache)
3. Test fresh browser profile
4. Compare response headers: `curl -I http://example.com` vs browser DevTools

### Scenario 5: Redirect Loop

**Likely cause:** Nginx redirect + HSTS interaction

**Solution:**
1. Check for redirect rules in Nginx config
2. Check for HSTS header: `curl -I https://example.com | grep -i strict`
3. Clear browser HSTS cache
4. Review redirect configuration:
```nginx
# Avoid this pattern if HSTS is active
return 301 https://$server_name$request_uri;

# Use explicit domain
return 301 https://example.com$request_uri;
```

## Quick Reference Commands

```bash
# Validate and reload Nginx
sudo nginx -t && sudo nginx -s reload

# Clear DNS cache (macOS)
sudo dscacheutil -flushcache && sudo killall -HUP mDNSResponder

# Test domain with curl
curl -I -L http://example.com

# Watch Nginx logs
sudo tail -f /var/log/nginx/error.log

# Check ports
sudo lsof -i :80 -i :443

# Test with custom Host header
curl -I -H "Host: example.com" http://SERVER_IP

# Full diagnostic
./scripts/test-domain.sh example.com
```

## Success Criteria

Your Nginx configuration is working correctly when:

✅ `sudo nginx -t` shows no errors
✅ `curl -I http://example.com` returns expected response
✅ `curl -I https://example.com` returns expected response (if using HTTPS)
✅ Browser (incognito) shows same behavior as curl
✅ No errors in `/var/log/nginx/error.log`
✅ All clients show consistent behavior after cache clearing
✅ Domain resolves to correct IP: `dig example.com +short`
✅ Nginx listening on correct ports: `sudo lsof -i :80`

## When to Use This Checklist

Use this checklist when:
- Setting up a new domain on Nginx
- Migrating a domain to new Nginx server
- Debugging inconsistent access behavior
- After changing Nginx configuration
- When clients report access issues
- Before declaring "Nginx configuration working"

## Additional Resources

- Nginx documentation: https://nginx.org/en/docs/
- Nginx configuration testing: `sudo nginx -T` (dump full config)
- SSL Labs test: https://www.ssllabs.com/ssltest/
- DNS propagation check: https://dnschecker.org/
