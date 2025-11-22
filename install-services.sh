#!/bin/bash
set -e

# Pi Monitor Services Installation Script
# This script installs systemd service files for the Pi Monitor application

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DOCKER_SERVICE="pimon-docker.service"
TEMP_SERVICE="pimon-heartbeat.service"

echo "=== Pi Monitor Services Installation ==="
echo ""

# Check if running as root
if [ "$EUID" -ne 0 ]; then 
    echo "Error: This script must be run as root (use sudo)"
    exit 1
fi

# Check if service files exist
if [ ! -f "$SCRIPT_DIR/$DOCKER_SERVICE" ]; then
    echo "Error: $DOCKER_SERVICE not found in $SCRIPT_DIR"
    exit 1
fi

if [ ! -f "$SCRIPT_DIR/$TEMP_SERVICE" ]; then
    echo "Error: $TEMP_SERVICE not found in $SCRIPT_DIR"
    exit 1
fi

# Update WorkingDirectory in service files to match current directory
echo "Updating service files with correct paths..."
sed -i "s|WorkingDirectory=.*|WorkingDirectory=$SCRIPT_DIR|g" "$SCRIPT_DIR/$DOCKER_SERVICE"
sed -i "s|WorkingDirectory=.*|WorkingDirectory=$SCRIPT_DIR|g" "$SCRIPT_DIR/$TEMP_SERVICE"
sed -i "s|ExecStart=/usr/bin/python3.*|ExecStart=/usr/bin/python3 $SCRIPT_DIR/temperature_control.py|g" "$SCRIPT_DIR/$TEMP_SERVICE"

# Copy service files to systemd directory
echo "Installing service files..."
cp "$SCRIPT_DIR/$DOCKER_SERVICE" /etc/systemd/system/
cp "$SCRIPT_DIR/$TEMP_SERVICE" /etc/systemd/system/

# Set proper permissions
chmod 644 /etc/systemd/system/$DOCKER_SERVICE
chmod 644 /etc/systemd/system/$TEMP_SERVICE

# Reload systemd daemon
echo "Reloading systemd daemon..."
systemctl daemon-reload

# Enable services
echo "Enabling services..."
systemctl enable $DOCKER_SERVICE
systemctl enable $TEMP_SERVICE

echo ""
echo "=== Installation Complete ==="
echo ""
echo "Services have been installed and enabled."
echo ""
echo "To start the services now, run:"
echo "  sudo systemctl start $DOCKER_SERVICE"
echo "  sudo systemctl start $TEMP_SERVICE"
echo ""
echo "To check service status:"
echo "  sudo systemctl status $DOCKER_SERVICE"
echo "  sudo systemctl status $TEMP_SERVICE"
echo ""
echo "To view logs:"
echo "  sudo journalctl -u $DOCKER_SERVICE -f"
echo "  sudo journalctl -u $TEMP_SERVICE -f"
echo ""
