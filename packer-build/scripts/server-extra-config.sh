#!/bin/bash

CONFIG_PATH="/tmp/cluster-config.yaml"
CLUSTER_CONFIG=$(cat ${CONFIG_PATH})

GATEWAY_IP=$(yq e '.gateway.ip' ${CONFIG_PATH})
GATEWAY_INTERFACE=$(yq e '.gateway.interface' ${CONFIG_PATH})
NETWORK=$(yq e '.network' ${CONFIG_PATH})
NETMASK=$(yq e '.netmask' ${CONFIG_PATH})

#echo "============ debug ============"
#echo "GATEWAY_IP ${GATEWAY_IP}"
#echo "GATEWAY_INTERFACE ${GATEWAY_INTERFACE}"
#echo "NETWORK ${NETWORK}"
#echo "NETMASK ${NETMASK}"
#echo "============ debug ============"

cat <<EOF | sudo tee -a /etc/network/interfaces
auto ${GATEWAY_INTERFACE}
iface ${GATEWAY_INTERFACE} inet static
	address ${GATEWAY_IP}
	netmask ${NETMASK}
EOF
echo -e "\nallow ${NETWORK}" | sudo tee -a /etc/chrony/chrony.conf
echo -e "interface=${GATEWAY_INTERFACE}\nbind-interfaces\nserver=1.1.1.1\nno-hosts\naddn-hosts=/etc/dnsmasq.hosts" | sudo tee /etc/dnsmasq.conf
echo "${GATEWAY_IP} server" | sudo tee -a /etc/hosts /etc/dnsmasq.hosts
echo "${GATEWAY_IP} node" | sudo tee -a /etc/hosts /etc/dnsmasq.hosts

node_config=$(yq '.nodes' ${CONFIG_PATH})
nodes=$(echo "${node_config}" | yq 'length')

for (( i=0; i<$nodes; i++ )); do
  node_ip=$(echo "${node_config}" | yq .[$i].node_ip)
  nodename=$(echo "${node_config}" | yq .[$i].nodename)
  echo "${node_ip} ${nodename}" | sudo tee -a /etc/hosts /etc/dnsmasq.hosts
done

line='alias nodes-poweroff="'
for (( i=0; i<$nodes; i++ )); do
  nodename=$(echo "${node_config}" | yq .[$i].nodename)
  line="${line}ssh node@${nodename} 'sudo poweroff' & "
done
line="${line}sleep 1\""
echo ${line} | sudo tee -a ~/.bashrc

for (( i=0; i<$nodes; i++ )); do
  nodename=$(echo "${node_config}" | yq .[$i].nodename)
  echo "alias ${nodename}=\"ssh node@${nodename}\"" >> ~/.bashrc
done

#echo "============ debug ============"
#echo "node_config ${node_config}"
#echo "nodes ${nodes}"
#echo "/etc/hosts"
#cat /etc/hosts
#echo "/etc/dnsmasq.hosts"
#cat /etc/dnsmasq.hosts
#echo ".bashrc last 10 lines"
#tail -n 10 ~/.bashrc
#echo "============ debug ============"

sudo mkdir -p /srv/nfs/k8s && sudo chown -R nobody:nogroup /srv/nfs/k8s && sudo chmod 777 /srv/nfs/k8s
echo "/srv/nfs/k8s *(rw,sync,no_subtree_check,no_root_squash)" | sudo tee -a /etc/exports
sudo exportfs -rav


