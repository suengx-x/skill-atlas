#!/bin/bash
# Domain Testing Script
# Performs comprehensive curl tests bypassing all caches

set -e

# Color codes
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m' # No Color

# Function to print section headers
print_header() {
    echo -e "\n${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${BLUE}$1${NC}"
    echo -e "${BLUE}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"
}

# Check arguments
if [ $# -eq 0 ]; then
    echo "Usage: $0 <domain> [path]"
    echo ""
    echo "Examples:"
    echo "  $0 example.com"
    echo "  $0 example.com /api/health"
    echo "  $0 https://example.com"
    exit 1
fi

DOMAIN="$1"
PATH="${2:-/}"

# Normalize domain (remove protocol if present)
DOMAIN=$(echo "$DOMAIN" | sed 's|^https\?://||')

# Test both HTTP and HTTPS
print_header "Testing Domain: $DOMAIN$PATH"

echo -e "${YELLOW}Testing HTTP...${NC}"
echo "Command: curl -I -L --no-keepalive http://$DOMAIN$PATH"
echo ""

HTTP_RESPONSE=$(curl -I -L --no-keepalive -s -w "\nHTTP_CODE:%{http_code}\nREDIRECT_URL:%{redirect_url}\nTIME_TOTAL:%{time_total}s\n" "http://$DOMAIN$PATH" 2>&1 || true)

echo "$HTTP_RESPONSE"

print_header "Testing HTTPS"

echo -e "${YELLOW}Testing HTTPS...${NC}"
echo "Command: curl -I -L --no-keepalive https://$DOMAIN$PATH"
echo ""

HTTPS_RESPONSE=$(curl -I -L --no-keepalive -s -w "\nHTTP_CODE:%{http_code}\nREDIRECT_URL:%{redirect_url}\nTIME_TOTAL:%{time_total}s\n" "https://$DOMAIN$PATH" 2>&1 || true)

echo "$HTTPS_RESPONSE"

print_header "HSTS Check"

# Check for HSTS header
HSTS_HEADER=$(echo "$HTTPS_RESPONSE" | grep -i "strict-transport-security" || echo "")

if [ -n "$HSTS_HEADER" ]; then
    echo -e "${RED}⚠ HSTS Header Detected:${NC}"
    echo "$HSTS_HEADER"
    echo ""
    echo -e "${YELLOW}This domain will be cached in browser HSTS lists!${NC}"
    echo "Browsers will force HTTPS even if you type http://"
    echo "See references/browser-hsts-guide.md for clearing HSTS cache"
else
    echo -e "${GREEN}✓ No HSTS header found${NC}"
fi

print_header "DNS Resolution"

echo "Current DNS resolution for $DOMAIN:"
if command -v dig &> /dev/null; then
    dig "$DOMAIN" +short
else
    nslookup "$DOMAIN" | grep -A 2 "Name:" || host "$DOMAIN"
fi

print_header "Complete Cache-Bypassing Test"

echo -e "${YELLOW}Full request with all cache-bypassing headers:${NC}"
echo ""

FULL_COMMAND="curl -v -L \\
  -H 'Cache-Control: no-cache, no-store, must-revalidate' \\
  -H 'Pragma: no-cache' \\
  -H 'Expires: 0' \\
  --no-keepalive \\
  https://$DOMAIN$PATH"

echo "$FULL_COMMAND"
echo ""
echo "Response:"

eval "$FULL_COMMAND" 2>&1 | head -50

print_header "Summary"

echo "✓ Tests completed for $DOMAIN"
echo ""
echo "If you see unexpected behavior:"
echo "1. Run flush-dns.sh to clear DNS cache"
echo "2. Clear browser HSTS cache (see references/browser-hsts-guide.md)"
echo "3. Use curl commands above to verify server response"
echo "4. Check Nginx config and reload: sudo nginx -t && sudo nginx -s reload"
