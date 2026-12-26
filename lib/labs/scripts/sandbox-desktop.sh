# sandbox-desktop.sh - a desktop on the agent's VM, for the tools with a window: VS Code (Microsoft's
# apt repo) with the Claude and Codex extensions, and Chrome (Google's). You see it over VNC, which listens
# on the VM itself only: come in through SSH. An agent can use the same screen (xdotool, import).
#   LAB_USER   whose desktop it is
export DEBIAN_FRONTEND=noninteractive
if [[ ! -f /etc/apt/sources.list.d/vscode.list ]]; then
    retry 3 curl -fsSL https://packages.microsoft.com/keys/microsoft.asc | gpg --batch --yes --dearmor -o /usr/share/keyrings/microsoft.gpg
    echo "deb [arch=amd64 signed-by=/usr/share/keyrings/microsoft.gpg] https://packages.microsoft.com/repos/code stable main" \
        > /etc/apt/sources.list.d/vscode.list
fi
if [[ ! -f /usr/share/keyrings/google-linux.gpg ]]; then
    retry 3 curl -fsSL https://dl.google.com/linux/linux_signing_key.pub | gpg --batch --yes --dearmor -o /usr/share/keyrings/google-linux.gpg
    echo "deb [arch=amd64 signed-by=/usr/share/keyrings/google-linux.gpg] https://dl.google.com/linux/chrome/deb/ stable main" \
        > /etc/apt/sources.list.d/google-chrome.list
fi
echo "code code/add-microsoft-repo boolean false" | debconf-set-selections     # we have added it
retry 3 apt-get -qq update
retry 3 apt-get -qq install -y code google-chrome-stable xvfb x11vnc openbox xterm xdotool xclip imagemagick dbus-x11 fonts-noto-core

cat > /etc/systemd/system/sandbox-desktop.service <<X
[Unit]
Description=mklab: the sandbox desktop (display :1, VNC on 127.0.0.1:5901)
After=network.target
[Service]
User=$LAB_USER
Environment=DISPLAY=:1
WorkingDirectory=~
ExecStart=/usr/local/bin/sandbox-desktop
Restart=on-failure
[Install]
WantedBy=multi-user.target
X
cat > /usr/local/bin/sandbox-desktop <<'X'
#!/bin/bash
# mklab: a screen without a monitor, a window manager, and VNC for this machine only
Xvfb :1 -screen 0 1600x1000x24 -nolisten tcp &
for _ in {1..50}; do xdotool getdisplaygeometry &>/dev/null && break; sleep 0.2; done
dbus-run-session -- openbox &
exec x11vnc -display :1 -localhost -rfbport 5901 -forever -shared -nopw -quiet
X
chmod 755 /usr/local/bin/sandbox-desktop
systemctl daemon-reload
systemctl -q enable sandbox-desktop
systemctl restart sandbox-desktop
for e in anthropic.claude-code openai.chatgpt; do
    sudo -iu "$LAB_USER" code --list-extensions 2>/dev/null | grep -qx "$e" || retry 3 sudo -iu "$LAB_USER" code --install-extension "$e" >/dev/null 2>&1
done
wait_for 30 "VNC" bash -c 'exec 3<>/dev/tcp/127.0.0.1/5901'
log "desktop on 127.0.0.1:5901; VS Code $(dpkg-query -W -f '${Version}' code), Chrome $(dpkg-query -W -f '${Version}' google-chrome-stable)"
