#!/bin/bash
echo "=== SecureBank Cyber Fortress Setup ==="
echo ""

# Check Docker installation
echo "[*] Checking Docker installation..."
if ! command -v docker &> /dev/null; then
    echo "ERROR: Docker is not installed or not in PATH."
    echo ""
    echo "Please install Docker first:"
    echo "For Ubuntu/Debian: sudo apt install docker.io docker-compose"
    echo "For CentOS/RHEL: sudo yum install docker docker-compose"
    echo "Or visit: https://docs.docker.com/engine/install/"
    exit 1
fi

# Check Docker daemon
if ! docker info &> /dev/null; then
    echo "ERROR: Docker daemon is not running."
    echo ""
    echo "Start Docker with:"
    echo "  sudo systemctl start docker"
    echo "  sudo systemctl enable docker"
    exit 1
fi

# Check Docker Compose
if ! command -v docker-compose &> /dev/null; then
    echo "ERROR: Docker Compose is not installed."
    echo ""
    echo "Install Docker Compose:"
    echo "  sudo apt install docker-compose  # Ubuntu/Debian"
    echo "  sudo yum install docker-compose  # CentOS/RHEL"
    exit 1
fi

echo "[✓] Docker and Docker Compose are installed and running."

# Create necessary directories
echo "[*] Creating project directories..."
mkdir -p evidence logs

# Fix for Kali container Python issue
echo "[*] Creating updated Kali Dockerfile..."
cat > kali-tools/Dockerfile << 'EOF'
FROM kalilinux/kali-rolling

# Update and install tools
RUN apt-get update && DEBIAN_FRONTEND=noninteractive apt-get install -y \
    nmap \
    sqlmap \
    python3 \
    python3-pip \
    netcat-traditional \
    curl \
    wget \
    tshark \
    net-tools \
    iputils-ping \
    && rm -rf /var/lib/apt/lists/*

# Fix for Python externally-managed-environment error
RUN rm -f /usr/lib/python3.*/EXTERNALLY-MANAGED 2>/dev/null || true

# Install Python tools
RUN pip3 install requests beautifulsoup4

# Create working directory
WORKDIR /scripts

# Copy attack scripts
COPY scripts/ /scripts/

# Make scripts executable
RUN chmod +x /scripts/*.sh

# Keep container running
CMD ["tail", "-f", "/dev/null"]
EOF

# Build and start containers
echo "[*] Building and starting containers (this may take several minutes)..."
docker-compose build
docker-compose up -d

echo ""
echo "[*] Waiting for services to start (30 seconds)..."
sleep 30

# Test services
echo "[*] Testing services..."
echo ""
echo "=== SERVICE ENDPOINTS ==="
echo "1. Vulnerable Banking App: http://localhost:8080"
echo "2. Kibana Dashboard: http://localhost:5601"
echo "3. Elasticsearch API: http://localhost:9200"
echo ""

# Generate some initial logs
echo "[*] Generating initial logs..."
echo "Testing web app..."
curl -s http://localhost:8080 > /dev/null 2>&1 || echo "Web app not responding yet"
echo "Testing login endpoint..."
curl -s -X POST http://localhost:8080/login \
  -d "username=test&password=test" > /dev/null 2>&1 || echo "Login endpoint test skipped"

# Check container status
echo ""
echo "[*] Checking container status..."
docker-compose ps

# Copy logs to ELK (if available)
echo "[*] Setting up log collection..."
docker cp $(docker ps -qf "name=securebank-app"):/app/evidence/securebank.log ./logs/ 2>/dev/null || echo "Logs will be available after first interaction"

echo ""
echo "=== SETUP COMPLETE ==="
echo ""
echo "NEXT STEPS:"
echo "1. Wait 1-2 minutes for all services to fully initialize"
echo "2. Access the lab: http://localhost:8080"
echo "3. For Kibana, wait 1 minute then go to: http://localhost:5601"
echo ""
echo "To run red team exercises:"
echo "  docker exec -it kali-attacker bash"
echo "  cd /scripts"
echo "  ./attack.sh"
echo ""
echo "To clean up when done:"
echo "  ./cleanup.sh"
