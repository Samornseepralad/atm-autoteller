#!/bin/bash
# Prints VPN_ON (with detail) or VPN_OFF. Taskfolio must be used with VPN off.
on=$(scutil --nc list | grep -E '^\* \(Connected\)')
if [ -n "$on" ] || ifconfig 2>/dev/null | grep -A3 '^utun' | grep -q 'inet 10\.'; then echo "VPN_ON"; echo "${on:-utun interface with a 10.x address}"; else echo "VPN_OFF"; fi
