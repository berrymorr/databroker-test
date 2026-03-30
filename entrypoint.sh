#!/bin/bash

restart_server() {
    pushd /home/developer/app
#    killall -v -9 -w DataBroker
    killall -v -s SIGTERM -w DataBroker
    rm -vf ./app.log
    nohup ./DataBroker &>./app.log &
    popd
}

refresh_cron() {
while :; do
cd "/home/${DEV_USER}/app"

APP_RELEASE_URL=$( curl -H "Authorization: Bearer `cat /.githubtoken`" -sSL https://api.github.com/repos/dennie-seth/Rust-Data-Broker/releases/latest | grep browser_download_url | grep -P "$REGEX_APP" | grep -oP 'http[^"]+' )
echo "APP_RELEASE_URL=$APP_RELEASE_URL"
if [ "$APP_RELEASE_URL" != "$( cat /APP_RELEASE_URL )" ]; then
    curl -H "Authorization: Bearer `cat /.githubtoken`" -sSL -o ./app.zip "$APP_RELEASE_URL" && unzip -o ./app.zip && chmod -v 755 ./DataBroker && file ./DataBroker && rm -vf ./app.zip && \
	restart_server
    echo "$APP_RELEASE_URL" > /APP_RELEASE_URL
fi

LIB_RELEASE_URL=$( curl -H "Authorization: Bearer `cat /.githubtoken`" -sSL https://api.github.com/repos/dennie-seth/Rust-Data-Broker-Client/releases/latest | grep browser_download_url | grep -iP "$REGEX_LIB" | grep -oP 'http[^"]+' )
echo "LIB_RELEASE_URL=$LIB_RELEASE_URL"
if [ "$LIB_RELEASE_URL" != "$( cat /LIB_RELEASE_URL )" ]; then
    pip3 install --break-system-packages --root-user-action ignore --progress-bar on --upgrade "$LIB_RELEASE_URL"
    echo "$LIB_RELEASE_URL" > /LIB_RELEASE_URL
fi

chown -vR "${DEV_USER}:${DEV_USER}" "/home/${DEV_USER}/app"
sleep 600
done
}



##################################################
#####################MAIN#########################
if [ "$1" == "restart_server" ]; then
    echo "Restarting server"
    restart_server
    exit 0
fi


chown -v root:root /var/.env /var/authorized_keys
chmod -v 644 /var/.env /var/authorized_keys
for ln in $( cat /var/.env ); do export "${ln}"; done
cat /var/authorized_keys > "/home/${DEV_USER}/.ssh/authorized_keys"

mkdir -p "/home/${DEV_USER}/app"
#pip install --root-user-action ignore --progress-bar on --upgrade pip
echo 'RESTARTED' > /APP_RELEASE_URL
echo 'RESTARTED' > /LIB_RELEASE_URL

#client.py
cat <<- EOF > "/home/${DEV_USER}/app/client.py"
import asyncio
from data_broker_client import connect

async def main():
    server_url = "localhost:4000"

    try:
        print(f"Попытка подключения к {server_url}...")
        await connect(server_url)
        print("Подключение успешно установлено!")
    except RuntimeError as e:
        print(f"Ошибка подключения: {e}")

if __name__ == "__main__":
    asyncio.run(main())

EOF

#.settings
cat <<- EOF > "/home/${DEV_USER}/app/.settings"
THREADS_LIMIT=5
PROC_LIMIT=10
WAIT_LIMIT=100
SERVER_ADDR=0.0.0.0
SERVER_PORT=4000
QUEUE_NAMES=default
EOF

refresh_cron &

/usr/sbin/sshd -D
