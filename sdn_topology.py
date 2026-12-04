#!/usr/bin/env python3
"""
Simple SDN topology for Mininet, controlled by OpenDaylight.

s1: port1=h1, port2=h2, port3=s2
s2: port1=h3, port2=h4, port3=s1
"""

import argparse
from functools import partial

from mininet.cli import CLI
from mininet.link import TCLink
from mininet.log import info, setLogLevel
from mininet.net import Mininet
from mininet.node import OVSSwitch, RemoteController
from mininet.topo import Topo


class TwoSwitchTopo(Topo):
    def build(self):
        s1 = self.addSwitch("s1", dpid="0000000000000001")
        s2 = self.addSwitch("s2", dpid="0000000000000002")

        hosts = {}
        for n in range(1, 6):
            hosts[n] = self.addHost(
                f"h{n}",
                ip=f"10.0.0.{n}/24",
                mac=f"00:00:00:00:00:0{n}"
            )

        self.addLink(hosts[1], s1, bw=10)
        self.addLink(hosts[2], s1, bw=10)
        self.addLink(hosts[3], s2, bw=10)
        self.addLink(hosts[4], s2, bw=10)
        self.addLink(hosts[5], s2, bw=10)

        self.addLink(s1, s2, bw=100)


def main():
    parser = argparse.ArgumentParser(
        description="Mininet + OpenDaylight demo"
    )
    parser.add_argument("--ip", default="127.0.0.1",
                        help="OpenDaylight IP")
    parser.add_argument("--port", type=int, default=6653,
                        help="OpenFlow port")
    args = parser.parse_args()

    setLogLevel("info")

    net = Mininet(
        topo=TwoSwitchTopo(),
        switch=partial(OVSSwitch, protocols="OpenFlow13"),
        link=TCLink,
        controller=None,
        autoSetMacs=False,
    )

    net.addController(
        "c0",
        controller=RemoteController,
        ip=args.ip,
        port=args.port
    )

    net.start()
    info(
        f"*** Switches connecting to OpenDaylight "
        f"at {args.ip}:{args.port}\n"
    )
    info(
        "*** Run ./push_flows.sh in another terminal, "
        "then try: pingall\n"
    )

    CLI(net)
    net.stop()


if __name__ == "__main__":
    main()
