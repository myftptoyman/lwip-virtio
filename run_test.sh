#!/bin/bash
#
# Test script for lwip-virtio web server
#

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
SPIKE="/home/toyman/riscv-isa-sim/build/spike"
SOCKET_PATH="/tmp/spike_fifo.sock"

# Clean up any existing socket
rm -f "$SOCKET_PATH"

echo "================================================"
echo "  lwIP VirtIO Web Server Test"
echo "================================================"
echo ""
echo "This will start:"
echo "  1. debug_bridge - to monitor network traffic"
echo "  2. spike - running the bare-metal web server"
echo ""

# Check if slirp_bridge exists
if [ -f "$SCRIPT_DIR/host/slirp_bridge" ]; then
    echo "Full networking available with slirp_bridge!"
    echo "Access web server at: http://localhost:8080"
    BRIDGE="$SCRIPT_DIR/host/slirp_bridge"
else
    echo "Using debug_bridge (packet monitoring only)"
    echo "For full networking: sudo apt install libslirp-dev libglib2.0-dev"
    BRIDGE="$SCRIPT_DIR/host/debug_bridge"
fi

echo ""
echo "Press Ctrl+C to stop"
echo ""

# Start bridge in background
echo "Starting bridge..."
"$BRIDGE" --socket="$SOCKET_PATH" &
BRIDGE_PID=$!

# Give bridge a moment to start
sleep 1

# Start Spike
echo "Starting Spike..."
"$SPIKE" --virtio-fifo="$SOCKET_PATH" "$SCRIPT_DIR/firmware.elf"

# Clean up
kill $BRIDGE_PID 2>/dev/null
rm -f "$SOCKET_PATH"

echo "Done!"
