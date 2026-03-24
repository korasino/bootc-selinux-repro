ARG BASE_IMAGE
FROM ${BASE_IMAGE}

RUN cat > /usr/lib/systemd/system/bootstrap-repro.service <<'EOF'
[Unit]
Description=Trigger repro image switch on installer boot
After=network-online.target
Wants=network-online.target

[Service]
Type=oneshot
ExecStart=/usr/bin/bootc switch --apply ghcr.io/korasino/bootc-selinux-repro/repro-bootc-bound-image-selinux:latest

[Install]
WantedBy=multi-user.target
EOF

RUN rm -rf /usr/lib/bootc/bound-images.d
RUN systemctl enable bootstrap-repro.service

RUN bootc container lint --no-truncate
