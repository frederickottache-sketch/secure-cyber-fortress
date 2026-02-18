#!/bin/bash
echo "=== Cleaning up SecureBank Environment ==="
echo ""

# Stop and remove containers
echo "[*] Stopping and removing containers..."
docker-compose down

# Remove volumes
echo "[*] Removing volumes..."
docker volume rm $(docker volume ls -q | grep securebank) 2>/dev/null || true

# Remove network
echo "[*] Removing network..."
docker network rm securebank-cyber-fortress_securebank-net 2>/dev/null || true

# Remove evidence (optional)
read -p "Remove evidence directory? (y/n): " -n 1 -r
echo ""
if [[ $REPLY =~ ^[Yy]$ ]]; then
    rm -rf evidence logs
    echo "[*] Evidence directory removed"
fi

echo ""
echo "=== Cleanup Complete ==="
