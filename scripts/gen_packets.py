from scapy.all import Ether, IP, UDP, Raw

# Build UDP Packet
pkt = Ether(dst="ff:ff:ff:ff:ff:ff", src="11:22:33:44:55:66") / \
    IP(src="192.168.0.1", dst="192.168.0.2") / \
    UDP(sport=1234, dport=12345) / \
    Raw(load="Hello")

# Dump Hex
with open("tb/packets.hex", "w") as f:
    for b in bytes(pkt):
        f.write(f"{b:02x}\n")
print("Packet hex dump written to tb/packets.hex")
