#!/bin/bash
# DNS Cache Flush Script
# Automatically detects the operating system and flushes DNS cache

set -e

echo "Flushing DNS cache..."

# Detect OS
OS_TYPE=$(uname -s)

case "$OS_TYPE" in
    Darwin*)
        # macOS
        echo "Detected macOS"

        # Flush DNS cache (works for macOS 10.10+)
        sudo dscacheutil -flushcache

        # Restart mDNSResponder
        sudo killall -HUP mDNSResponder

        echo "✓ DNS cache flushed successfully on macOS"
        echo "  Commands executed:"
        echo "  - dscacheutil -flushcache"
        echo "  - killall -HUP mDNSResponder"
        ;;

    Linux*)
        # Linux
        echo "Detected Linux"

        # Check which DNS resolver is used
        if command -v systemd-resolve &> /dev/null || command -v resolvectl &> /dev/null; then
            # systemd-resolved (Ubuntu 18+, modern distros)
            if command -v resolvectl &> /dev/null; then
                sudo resolvectl flush-caches
                echo "✓ DNS cache flushed using resolvectl"
            else
                sudo systemd-resolve --flush-caches
                echo "✓ DNS cache flushed using systemd-resolve"
            fi

        elif systemctl is-active --quiet nscd 2>/dev/null; then
            # nscd (older systems)
            sudo systemctl restart nscd
            echo "✓ DNS cache flushed by restarting nscd"

        elif systemctl is-active --quiet dnsmasq 2>/dev/null; then
            # dnsmasq
            sudo systemctl restart dnsmasq
            echo "✓ DNS cache flushed by restarting dnsmasq"

        else
            echo "⚠ No DNS cache service detected"
            echo "  Most Linux systems don't cache DNS by default"
            echo "  If you're using a custom DNS caching service, restart it manually"
        fi
        ;;

    *)
        echo "⚠ Unsupported OS: $OS_TYPE"
        echo "  Please flush DNS cache manually for your system"
        exit 1
        ;;
esac

echo ""
echo "Next steps:"
echo "1. Verify DNS resolution: dig <domain> +short"
echo "2. Check with test-domain.sh for complete verification"
