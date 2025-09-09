ASTRACAT Resolver - Notes
------------------------

1) Dependencies
   - libkres (Knot Resolver library)
   - libknot (Knot DNS library)
   - pkg-config

2) Installation tips (Debian/Ubuntu)
   sudo apt install knot-resolver-dev libknot-dev pkg-config build-essential

3) Performance hints
   - Build with -O3 -march=native and use non-blocking sockets
   - Use multiple worker processes/threads and share cache if supported
   - Use aggressive caching for validated data (RFC8198)
   - Pin CPU affinity for worker threads if running on high core count machines

4) DNSSEC
   - Ensure trust anchors (root.key) are present
   - Validator module must be enabled (kres validator)
