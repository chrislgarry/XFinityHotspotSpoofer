#!/usr/bin/env bash

# Disconnect from current network
sudo airport -z

# Find WiFi interface dynamically
device=$(networksetup -listallhardwareports | awk -F': ' '/Wi-Fi|AirPort/{getline; print $2}')

if [ -z "$device" ]; then
    echo "Could not find WiFi interface"
    exit 1
fi

# Generate new MAC address
newmac=$(openssl rand -hex 6 | sed 's/\(..\)/\1:/g; s/.$//')

# Turn interface off, change MAC, turn back on
sudo ifconfig $device down
sudo ifconfig $device ether $newmac
sudo ifconfig $device up

# Verify the change
actualmac=$(ifconfig $device | awk '/ether/{print $2}')

if [ "$newmac" = "$actualmac" ]; then
    echo "IT WORKED! New MAC: $actualmac"
else
    echo "Failed to change MAC address"
    echo "Expected: $newmac"
    echo "Actual: $actualmac"
fi
