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
