sudo sed -i "/cdrom/s/^/#/" /etc/apt/sources.list
echo 'deb https://deb.debian.org/debian trixie main contrib non-free' | sudo tee -a /etc/apt/sources.list
echo 'deb https://deb.debian.org/debian-security trixie-security main contrib non-free' | sudo tee -a /etc/apt/sources.list
echo 'deb [trusted=yes] https://pkgs.k8s.io/core:/stable:/v1.35/deb/ /' | sudo tee -a /etc/apt/sources.list
echo 'nameserver 1.1.1.1' | sudo tee /etc/resolv.conf
sudo apt update