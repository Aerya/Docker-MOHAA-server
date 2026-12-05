"""Verify the local server answers a real UDP status query."""
import socket
import sys

with socket.socket(socket.AF_INET, socket.SOCK_DGRAM) as sock:
    sock.settimeout(3)
    sock.sendto(b"\xff\xff\xff\xff\x02getstatus\n", ("127.0.0.1", 12203))
    try:
        data, _ = sock.recvfrom(65535)
    except (TimeoutError, OSError):
        sys.exit(1)
    sys.exit(0 if b"statusResponse" in data else 1)
