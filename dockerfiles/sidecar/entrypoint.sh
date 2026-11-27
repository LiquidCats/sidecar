#!/bin/sh
set -e

# Host keys persist in the ssh_host_keys volume, so rebuilding doesn't change the fingerprint.
mkdir -p /var/lib/sidecar-ssh/etc/ssh /run/sshd
ssh-keygen -A -f /var/lib/sidecar-ssh >/dev/null

# Public keys are copied into ./.ssh-keys by `bin/sidecar up`. We copy them because sshd
# rejects bind-mounted files with host ownership/permissions.
mkdir -p /root/.ssh && chmod 700 /root/.ssh
cat /run/sidecar/keys/*.pub > /root/.ssh/authorized_keys 2>/dev/null || true
chmod 600 /root/.ssh/authorized_keys

/usr/sbin/sshd

exec "$@"
