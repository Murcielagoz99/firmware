# RAK4631 Ethernet Gateway Reliability Fix Report

## Scope

This report documents the investigation, root cause analysis, patch set, and build validation for long-run Ethernet and MQTT stability issues on the following hardware:

- RAK4631 (nRF52840)
- RAK13800 (W5100S Ethernet)
- RAK19018 (PoE)

Firmware baseline:

- Meshtastic tag: v2.7.15.567b8ea
- Base commit: d18f3f7a6
- Target environment: rak4631_eth_gw

## Observed Symptom

After several hours of operation (sometimes sooner), the gateway stopped publishing MQTT traffic and required a manual reboot to recover.

## Investigation Summary

The investigation focused on the Ethernet and MQTT code paths used by the RAK4631 Ethernet gateway variant.

Primary files reviewed:

- src/mesh/eth/ethClient.cpp
- src/mqtt/MQTT.cpp
- src/mesh/api/ServerAPI.cpp
- src/mesh/api/ethServerAPI.cpp
- src/DebugConfiguration.cpp

Additional validation:

- Compared behavior against newer upstream commits that specifically addressed RAK4631 + W5100S reliability.
- Backported only relevant fixes into the v2.7.15.567b8ea baseline.

## Root Causes Identified

### 1) W5100S brownout/reset not recovered in runtime

PoE or link/power instability can reset the W5100S while the MCU continues running.
In the baseline code, this can leave the network stack in a dead state without full interface re-initialization.

### 2) W5100S socket exhaustion

The W5100S has only 4 hardware sockets. In the baseline:

- NTP could keep a UDP socket open.
- Syslog could keep a UDP socket open.
- API listener and active API client consume TCP sockets.

Under those conditions, MQTT and DHCP renewal can be starved of sockets, causing apparent connectivity loss.

### 3) API dead/stale connections not aggressively reclaimed

Half-open or idle API sessions could continue consuming sockets longer than needed.

### 4) MQTT config validation test connection not explicitly disconnected

A successful validation connection path could leave an unnecessary MQTT socket occupied.

## Patch Set Applied

### Ethernet recovery and service restart hardening

- Added W5100S reset detection via MAC register verification.
- Added full Ethernet re-initialization path when mismatch is detected.
- Added Ethernet API de-initialization helper and cleanup call path.

Files:

- src/mesh/eth/ethClient.cpp
- src/mesh/api/ethServerAPI.cpp
- src/mesh/api/ethServerAPI.h

### Socket conservation improvements

- NTP socket is released after update attempts.
- Syslog socket is opened on-demand per message and immediately released.

Files:

- src/mesh/eth/ethClient.cpp
- src/DebugConfiguration.cpp

### API connection lifecycle improvements

- Added idle timeout handling for TCP API sessions.
- Added proactive cleanup of disconnected API clients.
- Improved client accept behavior and ownership handling.

Files:

- src/mesh/api/ServerAPI.cpp
- src/mesh/api/ServerAPI.h

### MQTT validation path cleanup

- Explicitly disconnect temporary validation PubSub connection after success.

File:

- src/mqtt/MQTT.cpp

## Branch Compatibility Note

One line from newer upstream logic required adaptation on this older tag:

- The local branch did not include UdpMulticastHandler.stop().
- The initial backport compile failed on that symbol.
- The incompatible stop() call was removed for v2.7.15 compatibility.

This preserves buildability on the target tag while keeping the core reliability fixes.

## Build Validation

Build command used:

- python -m platformio run -e rak4631_eth_gw

Result:

- SUCCESS (environment: rak4631_eth_gw)

Artifacts produced:

- .pio/build/rak4631_eth_gw/firmware.uf2
- .pio/build/rak4631_eth_gw/firmware.zip

## Operational Risk Assessment

This patch set is low risk relative to the baseline for the target hardware because it focuses on:

- Recovery from known hardware/network transient failures
- Reclaiming scarce sockets on W5100S
- Cleaning stale connection state

Residual risk remains as with any custom firmware build. Recommended rollout:

1. Flash one gateway first.
2. Run a 24-72 hour soak test.
3. Monitor MQTT publish continuity and API responsiveness.
4. Keep prior known-good firmware available for rollback.

## Recommended Publishing Model

- Publish source via a fork of meshtastic/firmware.
- Publish binaries as GitHub Release assets (do not commit binaries into source history).
- Include this FIX.md in the source branch/release notes.

## Files Modified in This Patch

- src/DebugConfiguration.cpp
- src/mesh/api/ServerAPI.cpp
- src/mesh/api/ServerAPI.h
- src/mesh/api/ethServerAPI.cpp
- src/mesh/api/ethServerAPI.h
- src/mesh/eth/ethClient.cpp
- src/mqtt/MQTT.cpp
- FIX.md
