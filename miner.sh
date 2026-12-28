#!/bin/bash

sudo su

apt update && sudo apt upgrade -y

apt install -y git build-essential cmake libuv1-dev libssl-dev libhwloc-dev

git clone --depth 1 --branch v6.27.0 https://github.com/xmrig/xmrig.git

cd xmrig

mkdir build && cd build

cmake ..

make -j$(nproc)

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

sysctl -w vm.nr_hugepages=1280

./xmrig -c config.json
