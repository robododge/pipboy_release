# Pip-Boy Touchscreen Release Notes

The Pip-Boy now runs fullscreen on an Eviciv 7 inch HDMI touchscreen, powered by a 2016-era Raspberry Pi 3, and is driven entirely by touch, with six screens, radio over a bluetooth speaker and a phone hotspot for keeping time on the go.

## At a glance

Every screen gained something, and the whole device now works without a keyboard.

| Area | What's new | How you use it |
| --- | --- | --- |
| Display | Fullscreen on a 1024x600 HDMI touchscreen, original 480x320 layout scaled up | Starts automatically at boot |
| Touch | Tap tabs, tap to page through screens, tap buttons on each screen | Finger or mouse |
| Power | Clean shutdown by holding the screen; optional on/off button | Hold 3 seconds; GPIO pins 5 and 6 |
| STAT | Six condition bars on the vault boy are live stats with popups | Tap a bar or its label |
| INV | Bike equipment list with a wheelset picker | Tap a wheelset |
| MAP | Second map: a CrankFeed cycling route | MAP / CRANKFEED buttons |
| DATA | Giant clock, or a ride monitor with a scrolling heart rate graph | CLOCK / RIDE buttons |
| RADIO | Real mp3 stations, RADIO OFF, speaker or bluetooth output | Tap a station or button |
| SPIN | New tab: book spin classes with three instructors | Tap an instructor, then a class |
| Network | Joins your phone's hotspot away from home so the clock stays right | `./setup-hotspot.sh` once |
| Audio | Pairs with a bluetooth speaker | `./pair-bluetooth-speaker.sh` once, then the RADIO screen |

## Hardware

Everything runs on two parts: an [Eviciv](https://www.amazon.com/stores/Eviciv/page/9EB3E75B-16FB-48B7-91BA-06C4C181E17A) 7 inch HDMI touchscreen with built-in speakers, and a Raspberry Pi 3 Model B from 2016 bolted to its back.

| Part | Specifics | Notes |
| --- | --- | --- |
| Display | Eviciv 7 inch HDMI touchscreen, 1024x600 native | Also accepts 1920x1080 and 1680x1050; the UI scales its 480x320 layout to 900x600 with black side bars |
| Touch | USB multi-touch controller (reports as TSTP MTouch, USB ID 0416:c168) | Connects through a white 4-pin lead ending in USB-A, plugged into the Pi; works with no driver |
| Audio | Built-in speakers, fed over HDMI | Accepts LPCM audio, up to 8 channels; shows up as the Pi's HDMI audio output |
| Controls | MENU, UP, DOWN and EXIT buttons on the board | The screen's own menu, for brightness and volume |
| Mounting | Pi mounts on the back of the display board | Linked by a short flat ribbon HDMI cable |
| Computer | Raspberry Pi 3 Model B, Rev 1.2 | Broadcom BCM2837, four 1.2 GHz cores, 1 GB RAM |
| Wireless | Onboard Wi-Fi and Bluetooth 4.1 | Wi-Fi is 2.4 GHz only |
| Power | 5 V micro-USB, 2.5 A recommended | No clock battery on the board |
| Storage and OS | microSD card | Raspberry Pi OS with desktop, 64-bit, Debian 13 trixie |

**What an old Pi 3 means in practice**

- Speed is not a problem: the busiest screens draw a frame in 2.4 ms (SPIN bike) to 6.4 ms (RIDE monitor), well inside the app's 10 ms loop.
- Its Wi-Fi only sees 2.4 GHz networks, which is why an iPhone hotspot needs Maximize Compatibility turned on.
- It has no clock battery, so the time comes from the network; away from home that means the phone hotspot.
- Micro-USB power is easily starved by thin cables. Powering the screen through the Pi's USB ports while the speakers play can brown the screen out (see Power and battery).
- The old Raspbian 9 the board shipped with can no longer update, since its package servers are gone, so the card was reflashed with current 64-bit Raspberry Pi OS.
- A button on GPIO3 can still wake it from off, which newer touch features cannot.

**How the parts connect**

One power bank runs the Pi, and the Pi runs everything else. Solid lines are cables; dashed lines are wireless links.

```mermaid
flowchart TB
    screen["Eviciv 7 inch touchscreen<br/>1024x600 HDMI, USB multi-touch<br/>built-in speakers, MENU buttons"]
    pi["Raspberry Pi 3 Model B<br/>1 GB RAM, 4 cores at 1.2 GHz<br/>runs the Pip-Boy app"]
    bank["Power bank<br/>20 W USB"]
    button["Power button<br/>optional, on GPIO3"]
    speaker["Bluetooth speaker<br/>optional, paired once"]
    hotspot["Phone hotspot<br/>away from home Wi-Fi"]
    pi -- "HDMI ribbon: picture + sound" --> screen
    screen -- "USB lead: touch + screen power" --> pi
    bank -- "5 V micro-USB" --> pi
    button -- "pins 5, 6" --> pi
    pi -. "Bluetooth audio" .-> speaker
    hotspot -. "2.4 GHz Wi-Fi: clock sync" .-> pi
```

## Touch and power

Touch replaces the keyboard for everything, and the Pip-Boy shuts down cleanly without pulling the plug.

**Getting around**

- Tap a tab in the top menu (STAT, INV, MAP, DATA, RADIO, SPIN) to jump to it.
- Tap any empty part of a screen to step to the next screen. SPIN wraps around to STAT.
- A keyboard still works: keys 0 to 5 pick a screen, Esc or Space quits the app.
- Taps register when you lift your finger, so a long hold never changes screens by accident.

**Turning it off**

1. Hold a finger anywhere on the screen for 3 seconds. It shows SHUTTING DOWN... and powers off the Pi.
2. Wait until the green activity light stops flickering (about 10 seconds) before unplugging.

The red power light stays on while power is connected, and the screen may stay lit showing no signal. Both are normal.

**Turning it on**

Touch cannot wake a Pi that is off. Either unplug and replug the micro-USB power, or fit a power button:

- Wire a small momentary push button between pin 5 (GPIO3) and pin 6 (ground) on the 40 pin header.
- Press it while the Pip-Boy is off to boot it. Press it while it is on to shut down cleanly.
- It is enabled by `dtoverlay=gpio-shutdown` in `/boot/firmware/config.txt`.

After power on, the Pip-Boy boots, logs in and opens the UI on its own in about a minute.

## STAT

The six condition bars on the vault boy are now live stat meters you can tap.

| Bar | Stat | Behaviour |
| --- | --- | --- |
| Head | MOOD | Drifts slowly |
| Left arm | SARCASM | Drifts slowly |
| Right arm | CAFFEINE | Drifts slowly |
| Torso | HEALTH | Drifts slowly |
| Left leg | DRUNK | Drifts slowly |
| Right leg | CHEMS | Fixed at 40/100 mg |

- Each bar fills to the stat's value, with the name and value in the margin beside it.
- Tap a bar or its label to open a large readout: the value, a big bar and a quip that changes with low, mid or high values.
- Tap anywhere to close the readout.
- Names, starting values and quips live in the `stats` list at the top of `statBoxes.py`. A stat can show units (40/100mg) instead of a percentage and can be pinned so it never drifts.

![STAT screen with the six stat bars](docs/screenshots/01-stat.png)

*STAT: each condition bar is a live stat.*

![STAT with the CHEMS readout open](docs/screenshots/02-stat-chems-popup.png)

*Tap a bar for its readout.*

## INV

INV now lists your bike gear under the system info, and you pick which wheels are fitted.

- The top half still shows system info: OS and kernel, memory, IP address and the Wi-Fi network in use, refreshed each time the app starts.
- BIKE EQUIPMENT lists the bike: ROAD: ENVE MELEE.
- WHEELS offers ENVE 65MM CARBON and CADEX 36MM CARBON SPOKES. Tap one to fit it; it is boxed and marked with >.
- The choice is saved in `gear_selection.json` and survives reboots.
- Edit the bike and wheel list in `gear.py`.

![INV screen with system info and bike equipment](docs/screenshots/03-inv-bike-equipment.png)

*INV: system info, the bike and the fitted wheelset.*

## MAP

MAP gained a second view: a green CrankFeed cycling route, swapped in with one tap.

- A button column on the right holds MAP and CRANKFEED. The view in use is boxed.
- MAP shows the location map tile, now aligned left to make room for the buttons.
- CRANKFEED shows a route map in Pip-Boy green with its route name beside it. CrankFeed is a made-up cycling workout feed; its button carries a green wheel icon.
- To show your own ride, replace `UIScreens/CRANKFEED_MAP.png` (340x276) with a green rendition of your route and edit `routeCaption` in `mapView.py`.

![MAP screen showing the location map](docs/screenshots/04-map-location.png)

*MAP: the location map with the view buttons.*

![MAP screen showing the CrankFeed route](docs/screenshots/05-map-crankfeed-route.png)

*CRANKFEED: a route in Pip-Boy green (sample route shown).*

## DATA

DATA swaps between a giant clock and a cycling ride monitor with the CLOCK and RIDE buttons at the top right.

**CLOCK**

- A huge 12 hour time across the screen with blinking colons, and the AM/PM, day and date underneath.
- Local time, redrawn once a second. It replaces the original layout test pattern.
- The time is only as good as the Pi's last sync; see Phone hotspot and Known limitations.

**RIDE**

- Four big readouts: POWER (W), CADENCE (RPM), SPEED (MPH) and HR (BPM).
- A scrolling heart rate graph along the bottom, with guide lines at 35 and 45 bpm and the newest reading on the right.
- Readings are simulated, not from sensors: power about 190 to 260 W, cadence 85 to 95 RPM, speed 18 to 22 MPH, and a famously calm heart rate that rolls between 35 and 45 bpm.
- Logic lives in `bikeMonitor.py`; the clock is `clock.py`.

![DATA screen showing the big clock](docs/screenshots/06-data-clock.png)

*CLOCK: captured mid-blink, so the colons are off.*

![DATA screen showing the ride monitor](docs/screenshots/07-data-ride-monitor.png)

*RIDE: power, cadence, speed and a scrolling heart rate graph.*

## RADIO

RADIO now plays real mp3 stations, with a RADIO OFF button and a choice of the screen's speakers or a bluetooth speaker.

| Station | Shown as |
| --- | --- |
| Enclave Radio | 88.1 FM |
| Vault 101 | 101.0 FM |
| P.R. America | 77.7 FM |

- Tap a station to tune in. It loops, is boxed and marked with >, and the waveform comes alive. Tap another to switch.
- Tap [ RADIO OFF ] to stop. Tapping the playing station again also stops it.
- Music keeps playing when you move to other screens, like a real radio.
- OUTPUT: SPEAKER plays through the screen's built-in speakers over HDMI. BLUETOOTH plays through a paired speaker (see Bluetooth speaker).
- Stations live in the `stations` list in `radio.py`. The mp3 files are not in this repo (they are game audio, and large): copy your own into `radio/` on the Pi with the file names `radio.py` lists. A station whose file is missing shows a ?.

![RADIO screen with Enclave Radio playing](docs/screenshots/08-radio-playing.png)

*RADIO: Enclave Radio playing through the screen speakers.*

## SPIN

SPIN is a new sixth tab for the Vault 4 spin room: pick an instructor, book a class and see what they shout.

| Instructor | Format | Weekly classes | Rides like |
| --- | --- | --- | --- |
| COACH STEEL | PWR (Power) | Mon 6:00 AM, Thu 5:30 PM | Fast cadence, leaning hard |
| SAGE | PWR (Power) | Tue 7:00 AM, Sat 9:00 AM | Slow, calm, upright |
| DJ VEGA | AMP | Wed 6:30 PM, Fri 6:00 PM | Bouncing, one arm pumping |

1. Tap SPIN in the menu (or press 5) to open CHOOSE INSTRUCTOR & CLASS FORMAT.
2. Tap an instructor to open their page.
3. Tap a class time to book it; it shows [BOOKED] and is boxed. Tap again to cancel.
4. Tap < BACK to return to the chooser.

- Each page lists COMMON PHRASES with an AVG. SPOKEN/CLASS count, from COACH STEEL's "No recovery" to SAGE's "Namaste on the downstroke" and DJ VEGA's "I love you so much".
- A vault boy pedals a spin bike in the top corner: legs turn the cranks and the flywheel spokes spin, with a different riding style for each instructor. It is drawn in code each frame by `drawBike()` in `spin.py`, so there are no image files.
- Bookings are saved in `spin_bookings.json`. Instructors, times, phrases, counts and riding styles live in the `instructors` list in `spin.py`.

![SPIN instructor chooser](docs/screenshots/09-spin-chooser.png)

*SPIN: choose an instructor and class format.*

![SPIN page for COACH STEEL with a class booked](docs/screenshots/10-spin-coach-steel.png)

*COACH STEEL: Monday class booked, phrases and the bike animation.*

![SPIN page for SAGE](docs/screenshots/11-spin-sage.png)

*SAGE: a calmer ride.*

![SPIN page for DJ VEGA](docs/screenshots/12-spin-dj-vega.png)

*DJ VEGA: AMP format, one arm pumping.*

## Phone hotspot

Save your phone's hotspot once and the Pip-Boy joins it whenever home Wi-Fi is out of range, so its clock corrects itself within seconds of booting.

The Pi 3 has no clock battery. When it is off, nothing keeps time, and at boot it starts from the moment it last shut down until it reaches an internet time server. Raspberry Pi OS syncs the time on its own as soon as there is a network; the hotspot just gives it one.

**One time setup (iPhone)**

1. On the iPhone, open Settings > Personal Hotspot and turn on Allow Others to Join.
2. Turn on Maximize Compatibility. This moves the hotspot to 2.4 GHz; a Pi 3 Model B cannot see 5 GHz networks.
3. Stay on that screen, then on the Pi run `./setup-hotspot.sh` from the pipboy folder. It asks for the hotspot name and password (the password is not shown or stored in the repo), warns if it cannot see the hotspot, and saves it.

The hotspot is saved at priority -10, so home Wi-Fi always wins when it is in range, and saving it does not switch networks, so an SSH session stays up. Re-run the script to change the password.

**Every outing**

- Open Settings > Personal Hotspot on the phone for a minute when you power on the Pip-Boy, so the phone advertises the hotspot.
- The Pip-Boy joins it and syncs the clock. At home it stays on home Wi-Fi.

**Troubleshooting**

- Not visible or no network found: Maximize Compatibility is off, or the hotspot screen was closed. Run `sudo nmcli dev wifi rescan` and look for it with `nmcli dev wifi list`.
- Without the script, the same profile is one line: `sudo nmcli con add type wifi con-name phone-hotspot ifname wlan0 ssid "YOUR-HOTSPOT" wifi-sec.key-mgmt wpa-psk wifi-sec.psk "YOUR-PASSWORD" connection.autoconnect yes connection.autoconnect-priority -10`. Paste it as one line.

## Bluetooth speaker

Pair a bluetooth speaker once, then switch the radio between it and the screen's speakers from the RADIO screen.

**One time pairing**

1. Put the speaker in pairing mode (usually hold its power or bluetooth button until the light flashes quickly). Disconnect it from your phone first.
2. On the Pi run `./pair-bluetooth-speaker.sh` from the pipboy folder. It turns bluetooth on, scans for 20 seconds, lists the audio devices it found, and pairs, trusts and connects the one you pick.
3. Optional: set `btSpeaker` in `audioOutput.py` to the address the script prints, so BLUETOOTH always picks this speaker. Left as None, it uses the first paired device.

Trusting it lets it reconnect on its own whenever it is switched on near the Pip-Boy.

**Switching output**

- On RADIO, OUTPUT: shows SPEAKER and BLUETOOTH; the one in use is boxed.
- Tap BLUETOOTH: it shows CONNECTING... for a few seconds, connects the speaker and moves the audio there, including a station already playing.
- Tap SPEAKER to go straight back to the screen's speakers.
- If the bluetooth speaker turns off or drops out, audio falls back to the screen's speakers and the selector follows within about 3 seconds.
- Messages such as NO BT SPEAKER PAIRED or BT SPEAKER NOT FOUND mean nothing is paired or the speaker is off or out of range.

Under the hood, `audioOutput.py` connects the speaker with `bluetoothctl` and changes PipeWire's default output with `wpctl`, and playing audio follows it.

## Setup

The build targets Raspberry Pi OS with desktop (64-bit, Debian 13 trixie) on a Raspberry Pi 3 Model B with the Eviciv 7 inch 1024x600 HDMI touchscreen (see Hardware).

1. Flash Raspberry Pi OS with desktop using Raspberry Pi Imager. In its settings, set the hostname, user, Wi-Fi and SSH with public key login.
2. Get the code: `git clone https://github.com/robododge/pipboy_release ~/pipboy`
3. Create the Python environment, reusing the OS packages: `python3 -m venv --system-site-packages .venv`, then `.venv/bin/pip install noise pyky040`.
4. Remove the `RPi.GPIO` that `pyky040` pulls in so the system `rpi-lgpio` is used: `.venv/bin/pip uninstall -y RPi.GPIO`. The old one fails with Failed to add edge detection on newer kernels.
5. Copy your radio mp3s into `~/pipboy/radio/`.
6. Autostart: create `~/.config/autostart/pipboy.desktop` with `Exec=/home/<user>/pipboy/run-pipboy.sh`. The desktop runs it at login.
7. Optional: the power button overlay (Touch and power), `./setup-hotspot.sh` (Phone hotspot) and `./pair-bluetooth-speaker.sh` (Bluetooth speaker).

The OS image already includes pygame, rpi-lgpio, requests, build tools and the Liberation fonts the UI uses. This fork is built on [jshart/pipboy_release](https://github.com/jshart/pipboy_release).

## Power and battery

A 20 W USB power bank ran the Pip-Boy for a whole evening; the Pi 3 and the Eviciv screen together draw about 5 to 8 W, 10 W at peak.

- Plug the power bank into the Pi's micro-USB port with a short, thick cable, from a port rated 5 V and 2.4 A or more.
- Plug the screen's USB lead into one of the Pi's USB ports for touch.
- If the screen glitches or resets when music plays, it is browning out: give the screen its own power lead from the power bank, and keep the volume moderate.
- Check for trouble with `vcgencmd get_throttled`: 0x0 is healthy; 0x50005 means undervoltage now and since boot.
- A 10,000 mAh bank gives roughly 4 to 5 hours; turning the screen brightness down helps most.
- Always shut down (hold the screen 3 seconds) before unplugging, to protect the SD card.

## Known limitations

- Ride monitor readings (power, cadence, speed, heart rate) are simulated; nothing reads real sensors yet.
- No clock battery: away from home without the phone hotspot, the clock starts from the last shutdown time. A DS3231 clock module would fix this; its usual pins clash with the power button, so it would go on two spare GPIO pins.
- The MAP location tile is the original project's cached map, and the CrankFeed route is a placeholder until you add your own image.
- Touch cannot wake the Pi from off; use the power button pins or replug the power.
- The original rotary encoder, buttons and gauge LEDs are still supported on their GPIO pins but are optional.
- Radio mp3s are not included; add your own to `radio/`.
