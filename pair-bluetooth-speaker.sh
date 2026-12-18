#!/bin/bash
# Pair a bluetooth speaker with the Pip-Boy once: scan, pick it, then pair,
# trust (so it reconnects on its own when switched on) and connect.
# Put the speaker in pairing mode first, and disconnect it from your phone.
set -e

sudo rfkill unblock bluetooth 2>/dev/null || true
bluetoothctl power on >/dev/null
echo "Scanning for 20 seconds..."
bluetoothctl --timeout 20 scan on >/dev/null 2>&1 || true

# keep only devices that can play audio
speakers=()
for mac in $(bluetoothctl devices | awk '{print $2}'); do
    info=$(bluetoothctl info "$mac")
    if grep -qE "Icon: audio|Audio Sink" <<<"$info"; then
        speakers+=("$mac $(grep -m1 'Name:' <<<"$info" | cut -d' ' -f2-)")
    fi
done
if [ ${#speakers[@]} -eq 0 ]; then
    echo "No speakers found. Is the speaker in pairing mode and close by?"
    exit 1
fi

for i in "${!speakers[@]}"; do
    echo "  $((i + 1))) ${speakers[$i]}"
done
read -rp "Speaker number: " pick
if ! [[ "$pick" =~ ^[0-9]+$ ]] || [ "$pick" -lt 1 ] || [ "$pick" -gt ${#speakers[@]} ]; then
    echo "No speaker $pick."
    exit 1
fi
mac=${speakers[$((pick - 1))]%% *}

bluetoothctl --timeout 25 pair "$mac"
bluetoothctl trust "$mac"
bluetoothctl --timeout 15 connect "$mac"

echo
echo "Paired $mac. To always use this speaker, set in audioOutput.py:"
echo "    btSpeaker=\"$mac\""
echo "Then tap BLUETOOTH under OUTPUT on the RADIO screen."
