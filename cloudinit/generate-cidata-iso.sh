#!/bin/bash

cluster_config=$(cat ../cluster-config.yaml)

node_config=$(echo "$cluster_config" | yq e ".nodes" )
nodes=$(echo "$node_config" | yq e 'length')
mkdir -p cidata

for (( i=0; i<$nodes; i++ )); do

  node=$(echo "$node_config" | yq e .[$i])
  nodename=$(echo "$node" | yq e .nodename)
  mkdir -p "./cidata/$nodename"
  cp ./user-data.tpl "./cidata/$nodename/user-data"
  cp ./meta-data.tpl "./cidata/$nodename/meta-data"
  cp ./network-config.tpl "./cidata/$nodename/network-config"

  sed -i "s/<HOSTNAME>/$nodename/" "./cidata/$nodename/meta-data"
  sed -i "s/<HOSTNAME>/$nodename/" "./cidata/$nodename/user-data"
  sed -i "s|<SSH_KEY>|$(echo "$cluster_config" | yq ".ssh_key")|" "./cidata/$nodename/user-data"
  sed -i "s|<PASSWD>|$(openssl passwd -6 -salt "node" $nodename)|" "./cidata/$nodename/user-data"
  sed -i "s/<NODE_IP>/$(echo "$node" | yq e .node_ip)/" ./cidata/$nodename/user-data
  sed -i "s/<GATEWAY_IP>/$(echo "$cluster_config" | yq e .gateway.ip)/" ./cidata/$nodename/user-data

  sed -i "s/<INTERFACE_NAME>/$(echo "$node" | yq e .interface_name)/" ./cidata/$nodename/network-config
  sed -i "s/<GATEWAY_IP>/$(echo "$cluster_config" | yq e .gateway.ip)/" ./cidata/$nodename/network-config
  sed -i "s/<NODE_IP>/$(echo "$node" | yq e .node_ip)/" ./cidata/$nodename/network-config
  sed -i "s/<NETMASK>/$(echo "$cluster_config" | yq e .netmask)/" ./cidata/$nodename/network-config

  echo "Generating cidata ISO ..."
  xorriso -as mkisofs -output ./cidata/$nodename/cloud-init-cidata.iso \
    -volid cidata -joliet -rock \
    ./cidata/$nodename/user-data ./cidata/$nodename/meta-data ./cidata/$nodename/network-config

done
