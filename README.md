# SDN Network Project with OpenDaylight and Mininet

## Project Overview
This project demonstrates Software-Defined Networking (SDN) using OpenDaylight as a centralized controller and Mininet to emulate a network topology.

## Technologies Used
- OpenDaylight Controller
- Mininet
- Open vSwitch (OVS)
- OpenFlow 1.3
- RESTCONF API
- Python
- Bash

## Network Topology
The network contains:
- 2 Open vSwitch switches (s1 and s2)
- 5 hosts (h1, h2, h3, h4 and h5)
- OpenDaylight controller connected through OpenFlow 1.3

## Main Features
- Network topology creation with Mininet
- OpenFlow rule configuration using RESTCONF
- Connectivity testing with pingall
- Firewall implementation using flow rules
- Link failure testing
- Idle-timeout testing
- Network traffic monitoring and statistics
- Bandwidth testing using iperf

## Performance Test
- Measured bandwidth: 9.60 Mbits/sec
- Flow packet count: 554
- Flow byte count: 30,708,696

## Author
Network and Systems Student

## Project Status
Completed – Academic SDN Project
