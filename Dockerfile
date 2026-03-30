FROM debian:12.12-slim

ARG DEV_USER
ARG REPO_APP
ARG REPO_LIB
ARG REGEX_APP
ARG REGEX_LIB


RUN apt-get update && apt-get install -y openssh-server python3-full python3-all python3-pip curl unzip git strace file gdb sudo bash && \
    apt-get clean all && \
    systemctl disable sshd && \
    mkdir -p /var/run/sshd && \
    sed -i 's/PasswordAuthentication yes/PasswordAuthentication no/' /etc/ssh/sshd_config && \
    sed -i 's/PermitRootLogin prohibit-password/PermitRootLogin no/' /etc/ssh/sshd_config && \
    useradd -m -U -s /bin/bash "${DEV_USER}" && \
    mkdir -vp "/home/${DEV_USER}/.ssh" && \
    chmod -v 700 "/home/${DEV_USER}/.ssh" && \
    touch "/home/${DEV_USER}/.ssh/authorized_keys" && \
    chmod -v 600 "/home/${DEV_USER}/.ssh/authorized_keys" && \
    chown -vR "${DEV_USER}:${DEV_USER}" "/home/${DEV_USER}" && \
    sed -i '/export LS_OPTIONS/s/^\s*#\s*//' "/home/${DEV_USER}/.bashrc" && \
    sed -i '/eval "$(dircolors)"/s/^\s*#\s*//' "/home/${DEV_USER}/.bashrc" && \
    sed -i '/alias ls=/s/^\s*#\s*//' "/home/${DEV_USER}/.bashrc" && \
    echo 'export PS1="\[\e[34m\]\u\[\e[97m\]@\[\e[32m\]broker-dev\[\e[97m\]:\[\e[93m\]\w\[\e[97m\]# "' >> "/home/${DEV_USER}/.bashrc" && \
    echo 'for ln in $( cat /var/.env ); do export "${ln}"; done' >> "/home/${DEV_USER}/.bashrc" && \
    echo "export RUST_LOG=trace\nexport SWC_DEBUG=1\nexport RUST_BACKTRACE=1" >> "/home/${DEV_USER}/.bashrc" && \
    echo "cd /home/${DEV_USER}/app" >> "/home/${DEV_USER}/.bashrc" && \
    echo "${DEV_USER} ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/${DEV_USER} && chmod -v 0440 /etc/sudoers.d/${DEV_USER}


COPY entrypoint.sh /entrypoint.sh

EXPOSE 22

ENTRYPOINT ["/bin/bash", "-c", "chmod -v 777 /entrypoint.sh && /entrypoint.sh"]
