## RAK4631 Ethernet Gateway Reliability Patch

Patched build for RAK4631 + RAK13800 + RAK19018 targeting long-run Ethernet and MQTT stability.

### Base Firmware

- Upstream tag: v2.7.15.567b8ea
- Patch branch: rak4631-ethgw-reliability-fix
- Patch commit: 49b6e4dda
- Target env: rak4631_eth_gw

### Why This Patch Exists

Users reported that IP/MQTT connectivity could drop after hours of runtime and require a manual reboot.

### What Was Fixed

- Added W5100S reset detection and Ethernet re-initialization recovery logic.
- Reduced W5100S socket pressure by releasing NTP and Syslog sockets when idle.
- Added API stale TCP connection cleanup and idle timeout handling.
- Closed temporary MQTT validation test connections to avoid socket leakage.
- Added detailed investigation and remediation notes in this release report.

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

### Safety Notes

This is a targeted reliability backport for the specified hardware. Use staged rollout and soak-test before fleet deployment.

### License

Meshtastic firmware is GPL-3.0. This release includes corresponding modified source via this branch and commit.
