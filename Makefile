# HOME_DIR = '/path/to/home/dir'

VM_DIR = $(HOME_DIR)/VMware/vm-k8s
OVA='./artifacts/vm-k8s.ova'
SERVER_OVA='./artifacts/vm-k8s-server.ova'
NODES = $(shell yq e '.nodes | length' cluster-config.yaml)

# VMware preferences file
# windows location
vmware_prefs = $(HOME_DIR)/AppData/Roaming/VMware/preferences.ini
# Linux location
# vmware_prefs = $(HOME_DIR)/.vmware/preferences.ini

# Lan segments already present in VMware
lan_segments = 1

.PHONY: vmware-add-lansegment vmware-remove-lansegment
.PHONY: create-vms edit-vmx cleanup-vms

.ONESHELL:

create-vms:
	make vmware-add-lansegment NAME="vm-k8s" PVNID="11 11 11 11 11 11 11 11-11 11 11 11 11 11 11 11"
	for i in $$(seq 1 ${NODES}); do
	  ovftool --name="vm-k8s-node$${i}" ${OVA} ${VM_DIR}
	  cp ./cloudinit/cidata/node$${i}/cloud-init-cidata.iso "${VM_DIR}/vm-k8s-node$${i}/"
	  make edit-vmx VMX_FILE="${VM_DIR}/vm-k8s-node$${i}/vm-k8s-node$${i}.vmx" ETH_DEV=0 PVNID="11 11 11 11 11 11 11 11-11 11 11 11 11 11 11 11" CLOUDINIT=1
	done
	ovftool --name="vm-k8s-server" ${SERVER_OVA} ${VM_DIR}
	make edit-vmx VMX_FILE="${VM_DIR}/vm-k8s-server/vm-k8s-server.vmx" ETH_DEV=1 PVNID="11 11 11 11 11 11 11 11-11 11 11 11 11 11 11 11" CLOUDINIT=0

cleanup-vms:
	rm -rf ${VM_DIR}
	make vmware-remove-lansegment NAME="vm-k8s" PVNID="11 11 11 11 11 11 11 11-11 11 11 11 11 11 11 11"

edit-vmx:
	sed -i '/ethernet$(ETH_DEV)/d' $(VMX_FILE)
	cat <<EOF >> $(VMX_FILE)
	ethernet$(ETH_DEV).present = "TRUE"
	ethernet$(ETH_DEV).virtualDev = "e1000"
	ethernet$(ETH_DEV).connectionType = "pvn"
	ethernet$(ETH_DEV).pvnID = "$(PVNID)"
	ethernet$(ETH_DEV).addressType = "generated"
	ethernet$(ETH_DEV).pciSlotNumber = "34"
	ethernet$(ETH_DEV).wakeonpcktrcv = "false"
	ethernet$(ETH_DEV).allowguestconnectioncontrol = "false"
	EOF
	if [ $(CLOUDINIT) -eq 1 ]; then
	  cat <<EOF >> $(VMX_FILE)
	  ide1:0.clientDevice = "FALSE"
	  ide1:0.present = "TRUE"
	  ide1:0.fileName = "cloud-init-cidata.iso"
	  ide1:0.deviceType = "cdrom-image"
	  ide1:0.startConnected = "TRUE"
	  ide1:0.allowguestconnectioncontrol = "true"
	  EOF
	fi

vmware-add-lansegment:
	lan_segments=${lan_segments}
	replacement_string="pref.namedPVNs.count = \"$$(( lan_segments + 1 ))\""
	if grep 'pref\.namedPVNs\.count' ${vmware_prefs}; then
	  sed -i "s/^pref.namedPVNs.count.*/$$replacement_string/" ${vmware_prefs}
	else
	  echo $$replacement_string >> ${vmware_prefs}
	fi
	echo -e "pref.namedPVNs${lan_segments}.name = \"$(NAME)\"\npref.namedPVNs${lan_segments}.pvnID = \"$(PVNID)\"" >> ${vmware_prefs}

vmware-remove-lansegment:
	lan_segments=${lan_segments}
	replacement_string="pref.namedPVNs.count = \"$$(( lan_segments ))\""
	sed -i "s/^pref.namedPVNs.count.*/$$replacement_string/" ${vmware_prefs}
	if grep "pref\.namedPVNs.\.pvnID.*$(PVNID)" ${vmware_prefs}; then
	  sed -i "/^pref\.namedPVNs.\.name.*\"$(NAME)\"$$/d" ${vmware_prefs}
	  sed -i "/^pref\.namedPVNs.\.pvnID.*$(PVNID)/d" ${vmware_prefs}
	fi
