mkdir -p ~/.ssh && chmod 755 .ssh
cp /tmp/.ssh-private-key ~/.ssh/id_ed25519
sudo chown server:server .ssh/id_ed25519 && chmod 400 .ssh/id_ed25519

sudo sed -i '/PubkeyAuthentication/s/^#//' /etc/ssh/sshd_config
sudo sed -i '/AuthorizedKeysFile/s/^#//' /etc/ssh/sshd_config
