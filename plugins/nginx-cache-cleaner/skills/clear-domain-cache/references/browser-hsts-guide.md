# Browser HSTS Cache Clearing Guide

HSTS (HTTP Strict Transport Security) is a security mechanism that forces browsers to always use HTTPS for a domain. Once a browser receives an HSTS header, it caches this policy locally and enforces HTTPS even if the user types `http://`.

This creates challenges when debugging Nginx configurations, as browsers will bypass your HTTP configuration entirely.

## Understanding HSTS

### How HSTS Works

1. Server sends header: `Strict-Transport-Security: max-age=31536000; includeSubDomains`
2. Browser caches this policy locally
3. For the duration of `max-age`, browser forces HTTPS for this domain
4. Browser won't even attempt HTTP, redirecting immediately to HTTPS

### Why This Breaks Nginx Debugging

- You can't test HTTP configurations
- Browser ignores redirects from HTTP to HTTPS (does it client-side)
- Different clients may have different HSTS states
- HSTS cache persists across browser restarts

## Clearing HSTS Cache by Browser

### Google Chrome / Chromium / Edge / Brave

**Method 1: HSTS Settings Page**

1. Navigate to: `chrome://net-internals/#hsts` (or `edge://net-internals/#hsts`)
2. Scroll to "Delete domain security policies"
3. Enter the domain name (e.g., `example.com`)
4. Click "Delete"
5. Verify deletion by querying the domain in "Query HSTS/PKP domain" section

**Method 2: Clear All Browsing Data**

1. Open Settings → Privacy and Security → Clear browsing data
2. Select "Advanced" tab
3. Time range: "All time"
4. Check only: "Cookies and other site data"
5. Click "Clear data"

**Method 3: Edit HSTS File Directly (Advanced)**

1. Close browser completely
2. Locate HSTS file:
   - **macOS**: `~/Library/Application Support/Google/Chrome/Default/TransportSecurity`
   - **Linux**: `~/.config/google-chrome/Default/TransportSecurity`
   - **Windows**: `%LOCALAPPDATA%\Google\Chrome\User Data\Default\TransportSecurity`
3. Delete the file or edit JSON to remove specific domain
4. Restart browser

### Firefox

**Method 1: Certificate Manager**

1. Navigate to: `about:preferences#privacy`
2. Scroll to "Certificates"
3. Click "View Certificates" → "Servers" tab
4. Find and select the domain
5. Click "Delete"

**Method 2: Site Security Settings**

1. Type in address bar: `about:support`
2. Click "Clear startup cache" (under "Application Basics")
3. Restart Firefox
4. Navigate to `about:config`
5. Search for `security.cert_pinning`
6. Toggle `security.cert_pinning.enforcement_level` to 0

**Method 3: Edit File Directly**

1. Close Firefox completely
2. Locate profile folder:
   - **macOS**: `~/Library/Application Support/Firefox/Profiles/`
   - **Linux**: `~/.mozilla/firefox/`
   - **Windows**: `%APPDATA%\Mozilla\Firefox\Profiles\`
3. Find file: `SiteSecurityServiceState.txt`
4. Delete the file or remove lines containing your domain
5. Restart Firefox

### Safari (macOS)

**Method 1: Clear All Website Data**

1. Safari → Settings → Privacy
2. Click "Manage Website Data"
3. Search for the domain
4. Click "Remove" or "Remove All"

**Method 2: Reset Safari Completely**

1. Safari → Clear History
2. Select "all history"
3. Click "Clear History"

**Method 3: Edit HSTS File (Advanced)**

1. Close Safari completely
2. Delete file: `~/Library/Cookies/HSTS.plist`
3. Restart Safari

Note: Safari also respects system-wide HSTS preload list on macOS

### Opera

Similar to Chrome (uses same engine):

1. Navigate to: `opera://net-internals/#hsts`
2. Delete domain security policies
3. Or clear all cookies and site data

## Alternative Testing Methods

If clearing HSTS cache is impractical or temporary, use these methods:

### 1. Private/Incognito Mode

- HSTS cache is separate for private browsing
- Useful for quick tests
- **Limitation**: If domain is in browser's preload list, still won't work

### 2. Different Browser

- Test with a browser you haven't used for this domain
- Install a portable browser version
- Use curl (ignores HSTS completely)

### 3. Curl Testing (Recommended)

Curl doesn't maintain HSTS cache:

```bash
# Test HTTP
curl -I -L http://example.com

# Test HTTPS
curl -I -L https://example.com

# Full cache-bypassing test
curl -v -L \
  -H 'Cache-Control: no-cache' \
  -H 'Pragma: no-cache' \
  https://example.com
```

### 4. Modify /etc/hosts

Map domain to different IP temporarily:

```bash
# Edit /etc/hosts
sudo nano /etc/hosts

# Add line:
127.0.0.1 test-example.com

# Flush DNS
sudo dscacheutil -flushcache (macOS)
```

Test using `test-example.com` which has no HSTS cache.

## HSTS Preload List

Some domains are in browsers' **preload lists** (hardcoded HSTS):

- Check if domain is preloaded: https://hstspreload.org/
- These domains **cannot** be removed from HSTS cache normally
- Must use alternative testing methods (curl, /etc/hosts)

### Checking Preload Status

```bash
# Check Chrome's source code for preload list
curl -s https://chromium.googlesource.com/chromium/src/net/+/master/http/transport_security_state_static.json | grep example.com
```

## Preventing HSTS Issues During Development

### 1. Use Development Domains

- Use `.test`, `.local`, or `.dev` (but `.dev` is preloaded!)
- Don't use production domains in local development

### 2. Conditional HSTS Headers in Nginx

```nginx
# Only send HSTS in production
map $host $sts_header {
    default "max-age=31536000; includeSubDomains; preload";
    "~^(localhost|127\.0\.0\.1|.*\.test|.*\.local)$" "";
}

add_header Strict-Transport-Security $sts_header always;
```

### 3. Short max-age During Testing

```nginx
# Use short max-age during testing
add_header Strict-Transport-Security "max-age=60" always;
```

After 60 seconds, HSTS policy expires.

### 4. Don't Include HSTS in Development

```nginx
# Only in production config
# add_header Strict-Transport-Security "max-age=31536000; includeSubDomains" always;
```

## Verification After Clearing

After clearing HSTS cache, verify:

### 1. Browser Behavior

- Type `http://example.com` in address bar
- Check if browser still auto-upgrades to HTTPS
- Check browser developer tools → Network tab

### 2. Query HSTS Status

**Chrome/Edge:**
- Visit: `chrome://net-internals/#hsts`
- Query domain in "Query HSTS/PKP domain"
- Should return: "Not found"

**Firefox:**
- Visit: `about:support`
- Check profile folder
- Verify domain not in `SiteSecurityServiceState.txt`

### 3. Curl Verification

```bash
# Should see HTTP response, not immediate redirect
curl -I http://example.com

# Check for HSTS header in response
curl -I https://example.com | grep -i strict-transport-security
```

## Troubleshooting

### Issue: Domain Still Forces HTTPS

**Possible causes:**
1. Domain in browser preload list → Use curl or different domain
2. HSTS cache not fully cleared → Try manual file deletion
3. Operating system cache → Reboot system
4. Nginx still sending HSTS header → Check response headers

### Issue: Multiple Subdomains Affected

HSTS with `includeSubDomains` affects all subdomains:
- Must clear HSTS for parent domain
- Or clear for each subdomain individually
- Or wait for max-age to expire

### Issue: Clearing Doesn't Work

1. Close browser completely (all windows and background processes)
2. Clear using file deletion method
3. Verify file is deleted/modified
4. Restart browser
5. Test in private/incognito first

## Summary Table

| Browser | Best Method | File Location |
|---------|------------|---------------|
| Chrome/Edge | `chrome://net-internals/#hsts` | `~/Library/Application Support/Google/Chrome/Default/TransportSecurity` (macOS) |
| Firefox | Delete `SiteSecurityServiceState.txt` | `~/Library/Application Support/Firefox/Profiles/` (macOS) |
| Safari | Clear website data or delete `HSTS.plist` | `~/Library/Cookies/HSTS.plist` (macOS) |
| Opera | `opera://net-internals/#hsts` | Similar to Chrome |

## Quick Reference Commands

```bash
# Flush DNS (macOS)
sudo dscacheutil -flushcache && sudo killall -HUP mDNSResponder

# Test HTTP with curl
curl -I -L http://example.com

# Test HTTPS and check for HSTS
curl -I -L https://example.com | grep -i strict-transport

# Query domain HSTS status (Chrome)
# Visit: chrome://net-internals/#hsts

# Clear Safari HSTS (macOS)
rm ~/Library/Cookies/HSTS.plist

# Clear Firefox HSTS (macOS)
rm ~/Library/Application\ Support/Firefox/Profiles/*.default*/SiteSecurityServiceState.txt
```

## Additional Resources

- HSTS Specification: https://tools.ietf.org/html/rfc6797
- HSTS Preload List: https://hstspreload.org/
- Chrome HSTS Internals: `chrome://net-internals/#hsts`
- Nginx HSTS Configuration: https://nginx.org/en/docs/http/ngx_http_headers_module.html
