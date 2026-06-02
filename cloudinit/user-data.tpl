#cloud-config
users:
  - name: node
    shell: /bin/bash
    lock_passwd: false
    ssh_authorized_keys:
      - <SSH_KEY>

# Set root password
chpasswd:
  list: |
    node:<PASSWD>
  expire: False

# Disable SSH password login
ssh_pwauth: false

runcmd:
  - usermod -aG root,sudo node && echo 'node ALL=(ALL) NOPASSWD:ALL' > /etc/sudoers.d/node && chmod 440 /etc/sudoers.d/node
  - sed -i '/debian/d' /etc/hosts && sed -i "1i <NODE_IP>\t<HOSTNAME>" /etc/hosts
  - echo "nameserver <GATEWAY_IP>" | tee /etc/resolv.conf
