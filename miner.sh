#!/bin/bash
set -euo pipefail

# Must run as root (apt, sysctl and hugepage configuration require it)
if [[ $EUID -ne 0 ]]; then
    echo "This script must be run as root. Try: sudo bash $0" >&2
    exit 1
fi

export DEBIAN_FRONTEND=noninteractive

# Update system and install dependencies
apt-get update
apt-get upgrade -y
apt-get install -y git build-essential cmake libuv1-dev libssl-dev libhwloc-dev

# Clone XMRig (fail early if the directory already exists)
if [[ -e xmrig ]]; then
    echo "Directory 'xmrig' already exists. Remove or rename it and run again." >&2
    exit 1
fi
git clone --depth 1 --branch v6.27.0 https://github.com/xmrig/xmrig.git

cd xmrig

# Build
mkdir -p build
cd build
cmake ..
make -j"$(nproc)"

# Write configuration
cat > config.json <<'EOF'
{
    "autosave": true,
    "cpu": true,
    "opencl": true,
    "cuda": true,
    "background": true,
    "pools": [
        {
            "url": "pool.supportxmr.com:443",
            "user": "4Ad3MNBXZtdZ3YTiKHnVeYTRh9vzDkDCaEdWXaHSvMAvY3vSy78iNwEbPdfvEVhSQbGXBRPD99tWwZ6whbQFcA7K1MsTtav",
            "pass": "Azure VPS",
            "keepalive": true,
            "tls": true
        }
    ]
}
EOF

# Allocate huge pages (1280 x 2 MB = 2.5 GB of RAM)
sysctl -w vm.nr_hugepages=1280

# Start XMRig
./xmrig -c config.json
