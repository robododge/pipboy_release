# Pip-Boy Touchscreen

A Fallout-style Pip-Boy that runs fullscreen on a 7 inch HDMI touchscreen with a
Raspberry Pi 3 bolted to its back. It boots straight into the Pip-Boy UI, is driven
entirely by touch, plays radio through the screen's speakers or a bluetooth speaker,
and runs for an evening on a USB power bank.

This is a fork of [jshart/pipboy_release](https://github.com/jshart/pipboy_release),
the UI code from the [Pipboy Built From Scrap](https://www.instructables.com/Pipboy-Built-From-Scrap/)
Instructable. It has grown in its own direction and is not meant to be merged back.

## Images to come

_Photos of the Pip-Boy running on the real hardware are coming in a separate update._

Until then, [RELEASE_NOTES.md](RELEASE_NOTES.md) has captures of every screen.

## What's new in this version

**Hardware and platform**

- Runs on a Raspberry Pi 3 Model B with an Eviciv 7 inch 1024x600 HDMI touchscreen
  with built-in speakers, under current 64-bit Raspberry Pi OS (Debian 13 trixie).
- The original 480x320 layout is scaled up to fill the screen, and the app starts on
  its own at boot.
- Fixed for newer Pi kernels, where the old `RPi.GPIO` crashed at startup.

**Touch and power**

- Tap a tab to jump to a screen, or tap empty space for the next one; keys 0 to 5 still work.
- Hold a finger on the screen for 3 seconds to shut down cleanly.
- Optional power button on GPIO pins 5 and 6 to turn it on and off.

**Screens**

| Screen | What it does now |
| --- | --- |
| STAT | The vault boy's six condition bars are live, tappable stats (MOOD, SARCASM, CAFFEINE, HEALTH, DRUNK, CHEMS) with quip popups |
| INV | System info plus a bike equipment list with a tap-to-pick wheelset |
| MAP | The location map, or a green CrankFeed cycling route map, swapped with a button |
| DATA | A giant clock with blinking colons, or a ride monitor: power, cadence, speed and a scrolling heart rate graph |
| RADIO | Real mp3 stations, a RADIO OFF button, and output to the screen speakers or a bluetooth speaker |
| SPIN | New tab for the Vault 4 spin room: three instructors, class bookings, their favourite phrases and an animated rider on a spin bike |

**Connectivity**

- Bluetooth speaker support: pair once with `pair-bluetooth-speaker.sh`, then switch
  between SPEAKER and BLUETOOTH on the RADIO screen. Audio falls back to the screen
  speakers if the bluetooth speaker drops out.
- Phone hotspot support: `setup-hotspot.sh` saves your phone's hotspot as backup
  Wi-Fi, so the clock syncs away from home (the Pi 3 has no clock battery).

The ride monitor's readings are simulated, and the CrankFeed route is a placeholder
image until you add your own. See [RELEASE_NOTES.md](RELEASE_NOTES.md) for the full
details, hardware notes and screenshots.

## Hardware

| Part | Notes |
| --- | --- |
| Raspberry Pi 3 Model B | 1 GB RAM, 2.4 GHz-only Wi-Fi, Bluetooth 4.1, 5 V micro-USB power |
| Eviciv 7 inch HDMI touchscreen | 1024x600, USB multi-touch, built-in speakers, mounts the Pi on its back |
| USB power bank | A 20 W bank runs it for an evening; use a short, thick micro-USB cable |
| Bluetooth speaker | Optional |
| Push button on GPIO pins 5 and 6 | Optional, for on/off |

## Quick start

1. Flash Raspberry Pi OS with desktop (64-bit) with Raspberry Pi Imager, setting the
   user, Wi-Fi and SSH.
2. Clone and set up:

   ```
   git clone https://github.com/robododge/pipboy_release ~/pipboy
   cd ~/pipboy
   python3 -m venv --system-site-packages .venv
   .venv/bin/pip install noise pyky040
   .venv/bin/pip uninstall -y RPi.GPIO
   ```

3. Copy your radio mp3s into `~/pipboy/radio/` (they are not in this repo).
4. Start it at login: create `~/.config/autostart/pipboy.desktop` with
   `Exec=/home/<user>/pipboy/run-pipboy.sh`.
5. Optional: `./pair-bluetooth-speaker.sh` and `./setup-hotspot.sh`.

The OS already provides pygame, rpi-lgpio, requests and the Liberation fonts the UI uses.
[RELEASE_NOTES.md](RELEASE_NOTES.md) has the step-by-step setup.

## Project structure

New in this version:

- `run-pipboy.sh` - launcher: refreshes the INV screen, then starts the UI
- `statBoxes.py` - STAT stats, quips and popups
- `gear.py` - INV bike equipment and wheelset picker
- `mapView.py` - MAP and CrankFeed route views
- `clock.py`, `bikeMonitor.py` - DATA clock and ride monitor
- `radio.py`, `audioOutput.py` - RADIO stations, and speaker or bluetooth output
- `spin.py` - SPIN tab, including the spin bike animation
- `setup-hotspot.sh`, `pair-bluetooth-speaker.sh` - one-time Wi-Fi hotspot and speaker setup
- `RELEASE_NOTES.md`, `docs/screenshots/` - full notes and screen captures

From the original project:

- `pipboyUI.py` - main entry point and update loop; every other module supports it
- `menuItem.py`, `pipboyScreen.py` - the menu and screen helpers
- `location.py`, `greenFilter.py` - look up a location from the IP address and turn a map tile green
- `gauge.py` - drives the 3-LED gauge on the original hardware
- `generateGraph.py`, `generateTestPattern.py` - build the radio graph axes and a layout test pattern
- `getInfo`, `updateScreens` - gather system info for the INV screen and refresh online screens
- `UIScreens/` - screen images and text
- `displayChanges/`, `notes/` - helpers and notes for the original 3.5 inch SPI screen
- `prototypeVersions/` - early experiments

## Credits

The original Pip-Boy UI is by [jshart](https://github.com/jshart), who built it for
the Instructable and shared it as-is: "The code is messy and very hacky - I threw it
together quickly with no real regard for reuse or future support." The rotary
encoder, buttons and gauge LEDs from their original build still work on the same
GPIO pins.

Fallout and the Pip-Boy belong to Bethesda Softworks. This is a fan project, not
affiliated with or endorsed by Bethesda, and no game audio is included.
