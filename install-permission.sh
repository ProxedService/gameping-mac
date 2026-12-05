#!/bin/sh
# Разрешает пользователю, запустившему sudo, выключать и включать AWDL без пароля.
# Разрешены ровно две команды: ifconfig awdl0 down и ifconfig awdl0 up.
# Lets the user who runs sudo turn AWDL off and on without a password.
# Exactly two commands are allowed: ifconfig awdl0 down and ifconfig awdl0 up.
set -e
[ "$(id -u)" = "0" ] || { echo "Запустите через sudo / Run with sudo"; exit 1; }
U="${SUDO_USER:?Запустите через sudo от своего пользователя / Run with sudo from your own user}"
TMP=$(mktemp)
printf '%s ALL=(root) NOPASSWD: /sbin/ifconfig awdl0 down, /sbin/ifconfig awdl0 up\n' "$U" > "$TMP"
visudo -cf "$TMP" >/dev/null
install -m 440 -o root -g wheel "$TMP" /etc/sudoers.d/gameping-awdl
rm -f "$TMP"
echo "Готово: $U может выключать и включать AWDL без пароля."
echo "Done: $U can now turn AWDL off and on without a password."
