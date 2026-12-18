#!/bin/bash
# Save a phone hotspot as a backup Wi-Fi network. The Pi stays on home Wi-Fi
# when it can see it and joins the hotspot when it can't, so the clock can
# sync away from home (a Pi 3 has no clock battery).
# On an iPhone, turn on Settings > Personal Hotspot > Maximize Compatibility
# first: it moves the hotspot to 2.4 GHz, and a Pi 3 cannot see 5 GHz networks.
set -e
name="phone-hotspot"

read -rp "Hotspot name (SSID): " ssid
read -rsp "Hotspot password: " psk
echo
if [ -z "$ssid" ] || [ ${#psk} -lt 8 ]; then
    echo "Need a hotspot name and a password of at least 8 characters."
    exit 1
fi

sudo nmcli dev wifi rescan 2>/dev/null || true
sleep 5
if ! nmcli -t -f SSID dev wifi list | grep -Fxq "$ssid"; then
    echo "Note: '$ssid' is not visible right now - saving it anyway."
    echo "      Open the phone's hotspot settings and check Maximize Compatibility is on."
fi

# replace an earlier copy, so the script can be re-run with a new password
sudo nmcli con delete "$name" >/dev/null 2>&1 || true
# adding the profile does not switch networks; priority -10 keeps home Wi-Fi first
sudo nmcli con add type wifi con-name "$name" ifname wlan0 ssid "$ssid" \
    wifi-sec.key-mgmt wpa-psk wifi-sec.psk "$psk" \
    connection.autoconnect yes connection.autoconnect-priority -10 >/dev/null

echo "Saved '$ssid'. The Pip-Boy joins it whenever home Wi-Fi is out of range,"
echo "and the clock syncs within seconds of connecting."
