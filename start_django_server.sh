#!/bin/bash
# Script to start Django server for Android testing

echo "Starting Django server for Android backend testing..."
echo "Server will be accessible from:"
echo "  - Android Emulator: http://10.0.2.2:8000"
echo "  - Physical Device: http://YOUR_COMPUTER_IP:8000"
echo ""
echo "Your computer's IP addresses:"
ifconfig | grep "inet " | grep -v 127.0.0.1 | awk '{print "  - " $2}'
echo ""
echo "Starting server on 0.0.0.0:8000 (accessible from all network interfaces)..."
echo ""

cd /Users/abhijyot/projects/ecoteen_portal/ecoteen_backend
python manage.py runserver 0.0.0.0:8000