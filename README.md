# VoLaRa: Off-Grid Voice over a LoRa Mesh

**Status: design proposal, hardware and firmware not built yet.**

VoLaRa is a feasibility study for a low-cost walkie-talkie that works with no cellular network. Each node
sends compressed speech over **sub-GHz LoRa (865–867 MHz, licence-free ISM band in India)** and also acts as
a repeater, so messages hop across a mesh of nodes. The aim is multi-kilometre range for under
₹2,000 per node.

The full proposal is in [main.pdf](main.pdf).

## The challenge

LoRa is built for slow sensor data (a few kbit/s at best), not live audio. VoLaRa makes voice fit by:

- **Codec 2 at 700 bit/s:** a vocoder that models the vocal tract, so 1 s of 8 kHz speech becomes 700 bits.
- **Time compression and channel hopping:** each second of speech is sent as one ~63 ms burst, and each
  burst goes out on a different sub-channel to stay within transmit duty-cycle limits. The receiver's
  jitter buffer plays the bursts back as continuous audio.
- **Flood mesh routing with a TTL:** every node rebroadcasts packets it hears, and a hop counter stops
  packets from echoing forever.

## Planned hardware

| Part | Role |
|---|---|
| ESP32-WROOM-32 (dual core, 240 MHz) | Core 0: Codec 2 encode/decode. Core 1: mesh routing and radio. |
| SX1262 LoRa transceiver at 865 MHz | Long range, good penetration through trees and walls |
| INMP441 I2S microphone | Digital audio at the source, so the radio can't couple noise into analog wires; read by DMA |
| MAX98357A I2S amplifier and speaker | Audio out |

## Data flow

```
TX: INMP441 --I2S/DMA--> Core 0 (Codec 2 encode) --queue--> Core 1 (packetise, mesh) --SPI--> SX1262
                                                                                                 :
                                                                                              865 MHz
                                                                                                 :
RX: speaker <--I2S-- MAX98357A <-- Core 0 (Codec 2 decode) <--queue-- Core 1 (jitter buffer) <-- SX1262
```

The two cores run as separate FreeRTOS tasks connected by thread-safe queues, so recording never stops
while the radio is transmitting.

## Planned deliverables

- At least two working ESP32 + SX1262 nodes with SMA dipole antennas
- Documented C++/FreeRTOS firmware: I2S audio pipeline, Codec 2, mesh routing
- A range test measuring packet delivery rate and speech intelligibility at 500 m, 1 km and 2+ km

## Building the proposal PDF

```bash
./latex.sh      # runs pdflatex main.tex and opens the PDF
```

*Josyula G S Avaneesh (EE25BTECH11030), IIT Hyderabad.*
