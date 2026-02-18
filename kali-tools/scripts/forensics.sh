#!/bin/bash
echo "=== Digital Forensics Exercise ==="
echo ""

# Collect network information
echo "[*] Collecting network information..."
netstat -tuln > /evidence/network_connections.txt
ip a > /evidence/network_interfaces.txt

# Analyze running processes
echo "[*] Analyzing running processes..."
ps aux > /evidence/running_processes.txt

# Check for suspicious files
echo "[*] Searching for sensitive files..."
find / -name "*.log" -type f 2>/dev/null | head -20 > /evidence/log_files.txt

# Create disk usage report
echo "[*] Creating disk usage report..."
df -h > /evidence/disk_usage.txt

# Check for SUID binaries
echo "[*] Checking for SUID binaries..."
find / -perm -4000 -type f 2>/dev/null > /evidence/suid_binaries.txt

echo ""
echo "[*] Calculating hashes of evidence files..."
md5sum /evidence/*.txt > /evidence/hashes.txt

echo ""
echo "=== Forensic analysis complete ==="
echo "Evidence collected in /evidence directory"
