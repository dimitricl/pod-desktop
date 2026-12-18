#!/bin/sh
set -eu
mkdir -p "$HOME/.config/tigervnc"
# Anyone on the tailnet can reach the web address: the desktop always has a password.
pw=${VNC_PW:-$(head -c 12 /dev/urandom | base64 | tr -d '/+=')}
[ -n "${VNC_PW:-}" ] || echo "No VNC_PW given. Password for this run: $pw"
printf '%s\n' "$pw" | vncpasswd -f > "$HOME/.config/tigervnc/passwd"
chmod 600 "$HOME/.config/tigervnc/passwd"
printf '#!/bin/sh\nexec dbus-launch --exit-with-session startxfce4\n' > "$HOME/.config/tigervnc/xstartup"
chmod 755 "$HOME/.config/tigervnc/xstartup"
rm -f /tmp/.X1-lock /tmp/.X11-unix/X1
vncserver :1 -geometry "${GEOMETRY:-1280x720}" -localhost yes -SecurityTypes VncAuth
exec websockify --web /usr/share/novnc 6080 localhost:5901
