#!/bin/bash

# PURPOSE:  If you have a desktop env, notify me when someone logs into my host.
# IMPORTANT:  To customize, change 'jfuller' for `systemd-run` to YOUR username.

################################################################################

self=$(realpath -e "${BASH_SOURCE[0]}")
selfdir=$(dirname "$self")
# shellcheck source=./__common.sh
source "${selfdir}/__common.sh"
init

################################################################################

cat > ssh-login-notify.sh <<- 'EOF'
#!/bin/bash
if [[ "$PAM_TYPE" != "close_session" ]]; then
  msg="SSH Login: $PAM_USER from $PAM_RHOST ($PAM_TYPE)"
  systemd-run --user --machine jfuller@.host /usr/bin/notify-send "$msg"
fi
EOF

cat > pam-sshd-patch <<- 'EOF'
# jfuller 2026-11-23
session    optional     pam_exec.so seteuid /usr/local/bin/ssh-login-notify.sh
EOF

if [[ ! -f /usr/local/bin/ssh-login-notify.sh ]]; then
  sudo install -m 0755 ssh-login-notify.sh /usr/local/bin/ssh-login-notify.sh
fi

if ! grep -qF ssh-login-notify.sh /etc/pam.d/sshd; then
  sudo tee -a /etc/pam.d/sshd < pam-sshd-patch > /dev/null
fi
