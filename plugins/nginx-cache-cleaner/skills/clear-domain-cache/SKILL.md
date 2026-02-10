---
name: clear-domain-cache
description: This skill should be used when the user asks to "clear domain cache", "reset domain access state", "flush DNS for domain", "clear HSTS cache", "debug nginx configuration", "test nginx with clean state", "remove browser cache for domain", "initialize domain testing", or reports inconsistent domain access behavior across different clients. Provides comprehensive cache clearing for DNS, HSTS, and browser caches when debugging web server configurations.
version: 0.1.0
---

# Domain Cache Clearing for Nginx Debugging

When debugging Nginx configurations, client-side caches (DNS, HSTS, browser) often cause inconsistent access behavior across different clients. This makes it difficult to verify whether Nginx is configured correctly, as different clients may show different behaviors for the same domain.

This skill provides a systematic approach to "initialize" client state for a domain, clearing all caches to ensure clean, consistent testing conditions.

## When to Use This Skill

Use this skill when:
- Debugging Nginx server configurations for a domain
- Experiencing inconsistent domain access across different clients
- Verifying Nginx changes are live and working correctly
- Testing HTTP/HTTPS configurations and redirects
- Troubleshooting HSTS-related issues
- Need to confirm domain is properly hosted on Nginx

## The Cache Problem

Three types of caches interfere with Nginx debugging:

### 1. DNS Cache
- **Problem**: Domain resolves to old IP address
- **Impact**: Requests go to wrong server entirely
- **Persistence**: Minutes to hours (OS-dependent)

### 2. HSTS Cache
- **Problem**: Browser forces HTTPS even when typing `http://`
- **Impact**: Cannot test HTTP configurations; redirects happen client-side
- **Persistence**: Days to months (configured by `max-age` header)

### 3. Browser Cache
- **Problem**: Old HTML, CSS, JS files served from cache
- **Impact**: Changes to static files not visible
- **Persistence**: Until manually cleared or expires

## Quick Start: Clear All Caches

For comprehensive cache clearing, execute these steps in order:

### Step 1: Flush DNS Cache

Use the provided script to automatically detect OS and flush DNS cache:

```bash
cd ${CLAUDE_PLUGIN_ROOT}/skills/clear-domain-cache/scripts
chmod +x flush-dns.sh
./flush-dns.sh
```

The script handles:
- **macOS**: `dscacheutil -flushcache` and `killall -HUP mDNSResponder`
- **Linux (systemd)**: `resolvectl flush-caches` or `systemd-resolve --flush-caches`
- **Linux (nscd)**: `systemctl restart nscd`
- **Linux (dnsmasq)**: `systemctl restart dnsmasq`

**Manual alternative:**
```bash
# macOS
sudo dscacheutil -flushcache
sudo killall -HUP mDNSResponder

# Linux (systemd)
sudo resolvectl flush-caches

# Linux (nscd)
sudo systemctl restart nscd
```

### Step 2: Clear HSTS Cache

HSTS cache clearing is browser-specific. For detailed steps, consult:

**`references/browser-hsts-guide.md`** - Complete guide for all browsers

**Quick methods by browser:**

**Chrome/Edge/Brave:**
1. Navigate to `chrome://net-internals/#hsts`
2. Enter domain name under "Delete domain security policies"
3. Click "Delete"

**Firefox:**
1. Navigate to `about:support`
2. Find profile folder
3. Delete or edit `SiteSecurityServiceState.txt`

**Safari:**
1. Safari → Settings → Privacy → Manage Website Data
2. Search for domain and remove
3. Or delete `~/Library/Cookies/HSTS.plist`

**Alternative**: Use curl for testing (bypasses HSTS entirely)

### Step 3: Clear Browser Cache

**Recommended approach**: Use curl instead of browser for testing

If browser testing required:
1. Open browser settings → Privacy/Security
2. Clear browsing data (All time)
3. Select: Cookies, Cached images and files
4. Or use Incognito/Private mode

### Step 4: Test with Clean State

Use the provided test script for comprehensive verification:

```bash
cd ${CLAUDE_PLUGIN_ROOT}/skills/clear-domain-cache/scripts
chmod +x test-domain.sh
./test-domain.sh example.com
```

The script performs:
- HTTP and HTTPS requests with cache-bypassing headers
- HSTS header detection and warning
- DNS resolution verification
- Complete cache-bypassing curl test with verbose output
- Summary and recommendations

**Manual curl testing:**
```bash
# Test HTTP
curl -I -L http://example.com

# Test HTTPS
curl -I -L https://example.com

# Full cache-bypassing test
curl -v -L \
  -H 'Cache-Control: no-cache, no-store, must-revalidate' \
  -H 'Pragma: no-cache' \
  -H 'Expires: 0' \
  https://example.com
```

## Testing Strategy

### Use Curl as Baseline

Curl ignores all browser caches and HSTS policies, making it ideal for verifying Nginx configuration:

```bash
# Basic test
curl -I http://example.com

# Follow redirects
curl -I -L http://example.com

# Verbose output (shows full handshake)
curl -v https://example.com

# Test with specific Host header (before DNS propagation)
curl -I -H "Host: example.com" http://SERVER_IP
```

### Browser Testing (After Cache Clearing)

Only test with browsers after:
1. DNS cache cleared
2. HSTS cache cleared
3. Browser cache cleared
4. Curl tests pass successfully

Use Incognito/Private mode for isolated testing.

### Verify Consistent Behavior

Test from multiple clients to ensure consistency:
- Curl from server
- Curl from local machine
- Browser (after cache clearing)
- Different browsers
- Different devices

All should show identical behavior once caches are cleared.

## Common Nginx Debugging Scenarios

### Scenario 1: Cannot Test HTTP Configuration

**Problem**: Browser always redirects to HTTPS, even when typing `http://`

**Cause**: HSTS cache forcing HTTPS upgrade client-side

**Solution**:
1. Clear HSTS cache (see `references/browser-hsts-guide.md`)
2. Or use curl: `curl -I http://example.com`
3. Verify no HSTS header in response: `curl -I https://example.com | grep -i strict`

### Scenario 2: Domain Resolves to Wrong IP

**Problem**: Requests go to old server or wrong IP

**Cause**: DNS cache holding stale records

**Solution**:
1. Flush DNS: `./scripts/flush-dns.sh`
2. Verify resolution: `dig example.com +short`
3. Test direct IP: `curl -I -H "Host: example.com" http://NEW_IP`

### Scenario 3: Different Clients Show Different Behavior

**Problem**: Domain works on some devices, not others

**Cause**: Different cache states across clients

**Solution**:
1. Clear caches on all clients (DNS, HSTS, browser)
2. Use curl as baseline on all clients
3. Use `test-domain.sh` script for comprehensive checks
4. Verify DNS resolution on each client: `dig example.com`

### Scenario 4: Changes Not Visible

**Problem**: Updated Nginx config but behavior unchanged

**Causes**: Multiple possible causes

**Solution**:
1. Verify Nginx reloaded: `sudo nginx -t && sudo nginx -s reload`
2. Check Nginx logs: `sudo tail -f /var/log/nginx/error.log`
3. Clear client DNS cache
4. Test with curl (bypasses all caches)
5. Check response headers: `curl -I http://example.com`

## Nginx Configuration Verification

After clearing caches, verify Nginx configuration:

### Check Nginx Status

```bash
# Validate configuration
sudo nginx -t

# Reload Nginx
sudo nginx -s reload

# Check logs
sudo tail -f /var/log/nginx/error.log
sudo tail -f /var/log/nginx/access.log
```

### Verify Server Block

Ensure correct configuration:
```nginx
server {
    listen 80;
    server_name example.com www.example.com;

    # For debugging, avoid long HSTS max-age
    # add_header Strict-Transport-Security "max-age=60" always;

    root /var/www/example.com/html;
    index index.html;
}
```

### Test Nginx Directly

```bash
# Test from localhost
curl -I http://localhost
curl -I -H "Host: example.com" http://localhost

# Check what's listening
sudo lsof -i :80
sudo lsof -i :443
```

## Preventing Cache Issues

### During Development

**1. Use Development Domains**
- Use `.test` or `.local` domains (not production domains)
- Avoid triggering HSTS on development domains

**2. Conditional HSTS Headers**
```nginx
map $host $sts_header {
    default "max-age=31536000";
    "~^(localhost|127\.0\.0\.1|.*\.test|.*\.local)$" "";
}
add_header Strict-Transport-Security $sts_header always;
```

**3. Short HSTS max-age During Testing**
```nginx
# Use 60 seconds instead of 31536000 (1 year)
add_header Strict-Transport-Security "max-age=60" always;
```

**4. Prefer Curl for Testing**
- Bypasses all caches
- Consistent behavior
- Shows exact server response

### After Deployment

**1. Verify from Multiple Locations**
- Test from server: `curl -I http://localhost`
- Test from external: `curl -I http://example.com`
- Test DNS propagation: `dig example.com @8.8.8.8`

**2. Monitor Nginx Logs**
```bash
sudo tail -f /var/log/nginx/error.log /var/log/nginx/access.log
```

**3. Document Expected Behavior**
- Record expected HTTP codes
- Document redirect chains
- Note HSTS configuration

## Troubleshooting Checklist

Work through this checklist systematically:

- [ ] DNS cache cleared (run `flush-dns.sh`)
- [ ] HSTS cache cleared (see `browser-hsts-guide.md`)
- [ ] Browser cache cleared (or using curl)
- [ ] Nginx configuration valid (`sudo nginx -t`)
- [ ] Nginx reloaded (`sudo nginx -s reload`)
- [ ] Domain resolves correctly (`dig example.com`)
- [ ] Curl test passes (`curl -I http://example.com`)
- [ ] Nginx logs show no errors (`tail /var/log/nginx/error.log`)
- [ ] Ports open and listening (`sudo lsof -i :80`)
- [ ] Behavior consistent across clients

## Scripts Reference

### `scripts/flush-dns.sh`
Automatically detects operating system and flushes DNS cache using appropriate commands.

**Usage:**
```bash
./scripts/flush-dns.sh
```

**Supports:**
- macOS (all versions)
- Linux with systemd (Ubuntu 18+, modern distros)
- Linux with nscd (older systems)
- Linux with dnsmasq

### `scripts/test-domain.sh`
Performs comprehensive domain testing with cache-bypassing headers and detailed diagnostics.

**Usage:**
```bash
./scripts/test-domain.sh example.com [/path]
```

**Features:**
- Tests both HTTP and HTTPS
- Detects HSTS headers
- Shows DNS resolution
- Provides cache-bypassing curl command
- Displays timing and status codes
- Gives actionable recommendations

## Additional Resources

### Reference Files

For detailed guidance on specific topics:

**`references/browser-hsts-guide.md`** - Comprehensive HSTS cache clearing guide
- Browser-specific instructions (Chrome, Firefox, Safari, Edge, Opera)
- File locations for manual HSTS cache deletion
- HSTS preload list information
- Alternative testing methods
- Prevention strategies

**`references/nginx-debug-checklist.md`** - Complete Nginx debugging workflow
- Systematic debugging process
- Configuration validation steps
- Common configuration mistakes
- Testing matrix for all scenarios
- Log analysis guidance
- Success criteria

### When to Consult References

**Use `browser-hsts-guide.md` when:**
- Need detailed browser-specific HSTS clearing steps
- Domain is in HSTS preload list
- Encountering HSTS-related redirect loops
- Want to prevent HSTS issues during development

**Use `nginx-debug-checklist.md` when:**
- Performing comprehensive Nginx debugging
- Setting up new domain on Nginx
- Troubleshooting complex access issues
- Need systematic verification process

## Summary

**Three-step process for clean domain testing:**

1. **Clear DNS**: `./scripts/flush-dns.sh`
2. **Clear HSTS**: See `references/browser-hsts-guide.md` or use curl
3. **Test**: `./scripts/test-domain.sh example.com`

**Golden rule**: Use curl for testing Nginx configurations to bypass all client-side caches.

**Best practice**: Clear all caches before declaring Nginx configuration working, ensuring consistent behavior across all clients.
