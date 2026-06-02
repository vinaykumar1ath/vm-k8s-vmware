sudo mkdir -p /etc/containerd/certs.d/server:5000/
cat <<EOF | sudo tee /etc/containerd/certs.d/server:5000/hosts.toml
server = "http://server:5000"

[host."http://server:5000"]
  capabilities = ["resolve", "pull", "push"]
  skip_verify = true
  plain-http = true
EOF

containerd config default | sed '/SystemdCgroup/s/false/true/' | sudo tee /etc/containerd/config.toml > /dev/null
sudo sed -i '/bin_dir/ s|/usr/lib/cni|/opt/cni/bin|' /etc/containerd/config.toml

if ! sudo grep -qF "server:5000" /etc/containerd/config.toml; then
  sudo sed -i '/\[plugins\."io\.containerd\.grpc\.v1\.cri"\.registry\.mirrors\]/a \
 \
        [plugins."io.containerd.grpc.v1.cri".registry.mirrors."server:5000"] \
          endpoint = ["http://server:5000"] \
 \
' /etc/containerd/config.toml

  sudo sed -i '/\[plugins\."io\.containerd\.grpc\.v1\.cri"\.registry\.configs\]/a \
  \
        [plugins."io.containerd.grpc.v1.cri".registry.configs."server:5000".tls] \
          insecure_skip_verify = true \
 \
' /etc/containerd/config.toml
fi

cat /etc/containerd/config.toml
 
