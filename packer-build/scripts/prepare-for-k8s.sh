sudo sed -i "/ swap /s/^/#/" /etc/fstab
echo 'overlay' | sudo tee -a /etc/modules-load.d/k8s.conf && echo 'br_netfilter' | sudo tee -a /etc/modules-load.d/k8s.conf
echo 'net.ipv4.ip_forward = 1' | sudo tee -a /etc/sysctl.d/k8s.conf 
echo 'net.bridge.bridge-nf-call-iptables = 1' | sudo tee -a /etc/sysctl.d/k8s.conf
echo 'net.ipv6.ip_forward = 1' | sudo tee -a /etc/sysctl.d/k8s.conf 
echo 'net.bridge.bridge-nf-call-ip6tables = 1' | sudo tee -a /etc/sysctl.d/k8s.conf
 
