sudo sed -i 's/#NTP=/NTP=server/' /etc/systemd/timesyncd.conf
sudo sed -i '/RootDistanceMaxSec/s/.*/RootDistanceMaxSec=21600/' /etc/systemd/timesyncd.conf

sudo apt install -y cloud-init && cloud-init --version
sudo cloud-init clean --logs && sudo rm -rf /var/lib/cloud && sudo rm /etc/machine-id
 
