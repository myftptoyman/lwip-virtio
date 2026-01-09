# lwIP Web Server on RISC-V Spike

A bare-metal web server running on the Spike RISC-V simulator using lwIP TCP/IP stack and VirtIO FIFO for networking.

## Architecture

```
+---------------------------+     Unix Socket      +------------------+
|  Guest (Spike)            | <=================> |  Host            |
|  - lwIP TCP/IP stack      |                      |  - slirp_bridge  |
|  - VirtIO FIFO driver     |                      |  - SLIRP NAT     |
|  - HTTP server (port 80)  |                      |  - Port forward  |
+---------------------------+                      +------------------+
                                                          |
                                                          v
                                                   http://localhost:8080
```

## Building

### Prerequisites

```bash
# RISC-V toolchain (for guest firmware)
# Already available: riscv64-linux-gnu-gcc

# Host bridge dependencies (for full networking)
sudo apt install libslirp-dev libglib2.0-dev
```

### Build

```bash
cd lwip-virtio

# Build guest firmware
make

# Build host bridge
cd host && make
```

## Running

### Quick Test

```bash
./run_test.sh
```

### Manual Start

Terminal 1 - Start bridge:
```bash
# For debugging/packet inspection only:
./host/debug_bridge --socket=/tmp/spike_fifo.sock

# For full networking (requires libslirp):
./host/slirp_bridge --socket=/tmp/spike_fifo.sock --port=8080
```

Terminal 2 - Start Spike:
```bash
/path/to/spike --virtio-fifo=/tmp/spike_fifo.sock firmware.elf
```

Terminal 3 - Test (with slirp_bridge):
```bash
curl http://localhost:8080
```

## Network Configuration

| Setting | Value |
|---------|-------|
| Guest IP | 10.0.2.15 (static) |
| Gateway | 10.0.2.2 |
| DNS | 10.0.2.3 |
| MAC | 52:54:00:12:34:56 |
| Host Port | 8080 |
| Guest Port | 80 |

## Frame Protocol

VirtIO FIFO uses length-prefixed framing:
```
+--------+--------+------------------+
| Len Hi | Len Lo | Ethernet Frame   |
+--------+--------+------------------+
   1B       1B       up to 1518B
```

## Project Structure

```
lwip-virtio/
├── src/
│   ├── start.S           # Assembly startup code
│   ├── main.c            # HTTP server
│   ├── virtio_net.c      # VirtIO FIFO network driver
│   ├── sys_arch.c        # lwIP system abstraction
│   ├── timer.c           # CLINT timer
│   ├── heap.c            # Memory allocator
│   ├── plic.c            # Interrupt controller
│   ├── trap.c            # Trap handler
│   ├── console.c         # HTIF console output
│   ├── string.c          # String functions
│   ├── stdlib.c          # Standard library
│   └── printf.c          # Printf implementation
├── include/
│   ├── arch/cc.h         # lwIP compiler config
│   ├── lwipopts.h        # lwIP options
│   ├── platform.h        # Platform constants
│   └── *.h               # System headers
├── lwip/                 # lwIP source (git submodule)
├── host/
│   ├── slirp_bridge.c    # SLIRP network bridge
│   ├── debug_bridge.c    # Debug/packet monitor
│   └── Makefile
├── link.ld               # Linker script
├── Makefile
├── run_test.sh           # Test script
└── README.md
```

## Dependencies

- **lwIP**: https://github.com/lwip-tcpip/lwip (MIT)
- **libslirp**: https://gitlab.freedesktop.org/slirp/libslirp (BSD)
- **Spike**: https://github.com/riscv-software-src/riscv-isa-sim

## License

MIT
