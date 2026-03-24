FROM quay.io/fedora/fedora-bootc:43

RUN dnf -y install openssh-server && \
    dnf clean all && \
    rm -rf /var/cache/dnf /var/lib/dnf /var/log/dnf* /run/dnf

COPY repro-mosquitto.container /usr/share/containers/systemd/repro-mosquitto.container

RUN printf '%s\n' \
      'PasswordAuthentication yes' \
      'KbdInteractiveAuthentication no' \
      'PubkeyAuthentication no' \
      'PermitRootLogin no' \
      > /etc/ssh/sshd_config.d/10-password-only.conf

RUN install -d /usr/lib/bootc/bound-images.d && \
    install -d /var/lib && \
    ln -sf \
      /usr/share/containers/systemd/repro-mosquitto.container \
      /usr/lib/bootc/bound-images.d/repro-mosquitto.container && \
    systemctl enable podman.socket sshd.service

RUN bootc container lint --no-truncate
