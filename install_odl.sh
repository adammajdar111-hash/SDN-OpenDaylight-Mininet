#!/usr/bin/env bash
set -euo pipefail

ODL_VERSION="${ODL_VERSION:-0.23.1}"
ODL_DIR="/opt/karaf-${ODL_VERSION}"
ODL_URL="https://nexus.opendaylight.org/content/repositories/opendaylight.release/org/opendaylight/integration/karaf/${ODL_VERSION}/karaf-${ODL_VERSION}.tar.gz"

echo "==> Installing packages"
apt-get update
apt-get install -y openjdk-21-jre-headless mininet openvswitch-switch curl wget jq

systemctl enable --now openvswitch-switch || service openvswitch-switch start

if [ ! -d "$ODL_DIR" ]; then
    echo "==> Downloading OpenDaylight ${ODL_VERSION}"
    wget -q --show-progress -O /tmp/karaf.tar.gz "$ODL_URL"
    tar -xzf /tmp/karaf.tar.gz -C /opt
fi

export JAVA_HOME="$(dirname "$(dirname "$(readlink -f "$(which java)")")")"

echo "==> Starting OpenDaylight"
"$ODL_DIR/bin/start"

for i in $(seq 1 60); do
    if "$ODL_DIR/bin/client" "version" >/dev/null 2>&1; then
        break
    fi
    sleep 5
done

FEATURES=(
    odl-openflowplugin-flow-services-rest
    odl-openflowplugin-app-table-miss-enforcer
    odl-openflowplugin-app-lldp-speaker
    odl-openflowplugin-app-topology-lldp-discovery
)

for f in "${FEATURES[@]}"; do
    echo "==> Installing $f"
    "$ODL_DIR/bin/client" "feature:install $f" || echo "Skipped: $f"
done

echo "OpenDaylight setup finished."
