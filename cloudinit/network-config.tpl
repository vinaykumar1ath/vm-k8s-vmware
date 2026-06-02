version: 1
config:
  - type: physical
    name: <INTERFACE_NAME>
    subnets:
      - type: static
        address: <NODE_IP>
        netmask: <NETMASK>
        gateway: <GATEWAY_IP>
        dns_nameservers:
          - <GATEWAY_IP>
