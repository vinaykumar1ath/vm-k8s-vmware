sudo apt install -y curl iproute2 socat ethtool nftables conntrack cri-tools kubernetes-cni containerd=1.7.24~ds1-6+deb13u1 kubeadm=1.35.4-1.1 kubectl=1.35.4-1.1 kubelet=1.35.4-1.1 nfs-common
sudo apt-mark hold kubeadm kubelet kubectl
kubeadm version && kubelet --version && kubectl version && containerd --version

sudo wget -O /etc/kube-flannel.yml https://raw.githubusercontent.com/coreos/flannel/master/Documentation/kube-flannel.yml

for img in $(kubeadm config images list); do sudo ctr -n k8s.io images pull "$img"; done

sudo ctr -n k8s.io images pull registry.k8s.io/kube-apiserver:v1.35.4
sudo ctr -n k8s.io images pull registry.k8s.io/kube-controller-manager:v1.35.4
sudo ctr -n k8s.io images pull registry.k8s.io/kube-scheduler:v1.35.4
sudo ctr -n k8s.io images pull registry.k8s.io/kube-proxy:v1.35.4
sudo ctr -n k8s.io images pull registry.k8s.io/pause:3.8
sudo ctr -n k8s.io images pull ghcr.io/flannel-io/flannel-cni-plugin:v1.9.1-flannel1
sudo ctr -n k8s.io images pull ghcr.io/flannel-io/flannel:v0.28.4
sudo ctr -n k8s.io images list