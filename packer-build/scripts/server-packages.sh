sudo apt install -y curl iproute2 prometheus ansible cri-tools chrony dnsmasq iptables containernetworking-plugins kubectl=1.35.4-1.1 containerd=1.7.24~ds1-6+deb13u1 nfs-common nfs-kernel-server
sudo apt-mark hold kubectl containerd
kubectl version && prometheus --version && containerd --version

sudo wget https://github.com/mikefarah/yq/releases/latest/download/yq_linux_amd64 -O /usr/bin/yq && sudo chmod +x /usr/bin/yq && yq --version

curl -fsSL -o helm-install.sh https://raw.githubusercontent.com/helm/helm/main/scripts/get-helm-4 && sudo chmod 700 helm-install.sh
sudo bash helm-install.sh

sudo mkdir -p /opt/nerdctl
sudo wget https://github.com/containerd/nerdctl/releases/download/v2.2.2/nerdctl-2.2.2-linux-amd64.tar.gz -O /opt/nerdctl/nerdctl.tar.gz
sudo tar xvf /opt/nerdctl/nerdctl.tar.gz
sudo mv nerdctl /usr/local/bin/

sudo mkdir -p /opt/grafana
sudo wget https://dl.grafana.com/grafana/release/13.0.1+security-01/grafana_13.0.1+security-01_25720641773_linux_amd64.deb -O /opt/grafana/grafana.deb
sudo dpkg -i /opt/grafana/grafana.deb

yq --version && helm version && nerdctl --version && grafana cli -v

sudo nerdctl --address /run/containerd/containerd.sock pull registry:2

cat <<'EOF' >> ~/.bashrc

alias nerdctl="sudo nerdctl --address /run/containerd/containerd.sock"
EOF