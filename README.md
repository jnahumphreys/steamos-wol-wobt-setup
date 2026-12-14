# SteamOS wake setup

Sets up two ways to wake a SteamOS desktop PC:

- **Wake-on-LAN** over wired ethernet (from Sleep or Shut Down)
- **Bluetooth wake** from Sleep, by pressing the home button on a paired controller (DualSense, Xbox, Switch Pro, etc.)

Both settings survive restarts and SteamOS updates. Run the script again after reinstalling SteamOS.

## Compatibility

The script isn't tied to any motherboard. It should work on any SteamOS PC with:

- A wired ethernet port that supports Wake-on-LAN
- A USB-based Bluetooth adapter (most onboard Wi-Fi/Bluetooth cards and USB dongles)

Your motherboard must also support waking from these devices. The BIOS setting names below are for ASRock boards and vary by brand.

### Tested on

| Component | Model |
|---|---|
| Motherboard | ASRock B650I Lightning WiFi |
| CPU | AMD Ryzen 5 7600 |
| GPU | PowerColor Fighter RX 6700 XT |
| Controller | Sony DualSense (Bluetooth) |

## Usage

1. Switch to **Desktop Mode** and open **Konsole**.
2. Set a sudo password (fresh installs have none):
   ```
   passwd
   ```
3. Run the script:
   ```
   bash steamos-wake-setup.sh
   ```
4. Pair your controller again if this is a fresh install.

The script prints your MAC address and IP/mask for setting up your WoL app.

## What it does

**Wake-on-LAN**
- Finds the wired ethernet connection in NetworkManager
- Sets `802-3-ethernet.wake-on-lan` to `magic`
- Saved in NetworkManager's config, which persists across restarts and updates

**Bluetooth wake**
- Finds the Bluetooth adapter (`hci0`) and its USB vendor/product ID
- Writes a udev rule to `/etc/udev/rules.d/90-bt-wake.rules` that allows the adapter to wake the PC at every boot
- Turns wake on immediately, so no restart is needed

## BIOS settings

These aren't changed by the script or a reinstall, but must be set. The names below are from ASRock boards (under **Advanced → ACPI Configuration**). Other brands use similar names, often under power management or APM settings:

| Setting | Value |
|---|---|
| ErP/EuP Ready | Disabled |
| PCIE Devices Power On | Enabled |
| USB Keyboard/Remote Power On | Enabled |
| Deep Sleep (if present) | Disabled |

## Using Wake-on-LAN

- Use the **ethernet cable**. WoL doesn't work over Wi-Fi.
- In your WoL app, enter the MAC, IP and subnet mask and use **LAN broadcast**. Sending to the PC's IP alone often fails while it's asleep.
- To find the subnet mask, run `ip -4 addr show <interface>`. `/24` means `255.255.255.0`.
- Shut down with Power → Shut Down. Cutting power at the wall stops WoL from working.

## Using Bluetooth wake

- Only works from **Sleep**, not Shut Down.
- The controller must be paired and connected before the PC sleeps.
- Wait about 10 seconds after sleeping, then press the controller's home button (PS, Xbox, etc.).
- Some controllers don't try to reconnect when you press the button, so they can't wake the PC.

## Checking it's working

```
# Wake-on-LAN (should say "magic", then "enabled")
nmcli -g 802-3-ethernet.wake-on-lan connection show "Wired connection 1"
cat /sys/class/net/<interface>/device/power/wakeup

# Bluetooth wake (should say "enabled")
cat /sys/class/bluetooth/hci0/device/../power/wakeup
```

## Undo

```
sudo nmcli connection modify "Wired connection 1" 802-3-ethernet.wake-on-lan default
sudo rm /etc/udev/rules.d/90-bt-wake.rules
```

## Disclaimer

This script changes system settings (NetworkManager and udev rules) and needs `sudo` to run. Read it before running it, and use it at your own risk.

It is provided "as is", without warranty of any kind. The author accepts no liability for any damage, data loss, hardware issues or other problems from using it.

## Licence

Released under the [MIT License](LICENSE.md). You're free to use, copy, modify and share it, as long as you keep the copyright and licence notice.
