## RAK4631 Ethernet Gateway Reliability Patch

Patched build for RAK4631 + RAK13800 + RAK19018 targeting long-run Ethernet and MQTT stability.

### Base Firmware

- Upstream tag: v2.7.15.567b8ea
- Patch branch: rak4631-ethgw-reliability-fix
- First attempt commit: 49b6e4dda
- Second attempt commit: pending (this release)
- Target env: rak4631_eth_gw

### Why This Patch Exists

IP/MQTT connectivity drops and requires a manual reboot.

### Discussion
- https://forum.rakwireless.com/t/mqtt-connection-drops-after-hours-on-rak4631-rak13800-ethernet-gateway/16570

### What Was Fixed

#### Attempt 1 (did not fully solve field issue)

- Added W5100S reset detection and Ethernet re-initialization recovery logic.
- Reduced W5100S socket pressure by releasing NTP and Syslog sockets when idle.
- Added API stale TCP connection cleanup and idle timeout handling.
- Closed temporary MQTT validation test connections to avoid socket leakage.

#### Attempt 2 (current release)

- Added explicit DHCP lease failure handling (`Ethernet.maintain()` status checks).
- Added automatic Ethernet stack restart if DHCP renew/rebind fails.
- Added automatic Ethernet stack restart if link is up but local IP becomes `0.0.0.0`.
- Added link-down service teardown so API/Syslog/NTP are cleanly reset before recovery.
- Added stronger MQTT transport reset (`pubSub.disconnect()` + client `stop()`) before each direct reconnect attempt.
- Added network-loss guard in MQTT loop to force immediate disconnect/reconnect if physical connectivity drops while MQTT still appears connected.

### What We Learned From Attempt 1

- Socket lifecycle fixes were necessary but not sufficient.
- The remaining failure mode appears tied to long-run DHCP/IP state drift and stale TCP transport state after network interruptions.
- Attempt 2 targets those specific recovery paths.

### Source Changes Included

- src/DebugConfiguration.cpp
- src/mesh/api/ServerAPI.cpp
- src/mesh/api/ServerAPI.h
- src/mesh/api/ethServerAPI.cpp
- src/mesh/api/ethServerAPI.h
- src/mesh/eth/ethClient.cpp
- src/mqtt/MQTT.cpp

### Assets

- firmware-rak4631_eth_gw-v2.7.15.567b8ea-patched.uf2
- firmware-rak4631_eth_gw-v2.7.15.567b8ea-patched.zip
- CHECKSUMS_RAK4631_ETHGW.txt

### Validation

Built successfully with PlatformIO:

- python -m platformio run -e rak4631_eth_gw

Recommended field validation:

- 24-72 hour soak test with DHCP enabled.
- At least one controlled Ethernet interruption (cable pull or upstream reboot) during soak.
- Confirm MQTT reconnect and API reachability recover without manual reboot.

### Safety Notes

This is a targeted reliability backport for the specified hardware. Use staged rollout and soak-test before fleet deployment.

### License

Meshtastic firmware is GPL-3.0. This release includes corresponding modified source via this branch and commit.
