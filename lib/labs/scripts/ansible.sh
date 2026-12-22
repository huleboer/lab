# ansible.sh - set up the Ansible lab. Idempotent (re-run safe). Roles:
#   ROLE=control    ansible-core + git, the operator user, an SSH keypair
#   ROLE=node       the operator user with passwordless sudo and the control node's key
#   ROLE=inventory  ~/inventory, ~/ansible.cfg and a connectivity check (on control)
# Variables: ANSIBLE_USER, VM_DOMAIN, NODES ("node1 node2 ..."), AUTHKEY (node role).
: "${ANSIBLE_USER:?}"
home="/home/$ANSIBLE_USER"

make_user() {
    id -u "$ANSIBLE_USER" &>/dev/null || useradd -m -s /bin/bash "$ANSIBLE_USER"
    install -d -m 700 -o "$ANSIBLE_USER" -g "$ANSIBLE_USER" "$home/.ssh"
    # The operator logs in as this user with the lab's key ('mklab ssh ansible
    # ansible@control'): give it root's authorized_keys (the lab key) too
    if [[ -s /root/.ssh/authorized_keys ]]; then
        local ak="$home/.ssh/authorized_keys" k
        touch "$ak"
        while read -r k; do
            [[ -z $k ]] && continue
            grep -qF "$k" "$ak" || echo "$k" >> "$ak"
        done < /root/.ssh/authorized_keys
        chmod 600 "$ak"; chown "$ANSIBLE_USER:$ANSIBLE_USER" "$ak"
    fi
}

sudoers() {
    printf '%s ALL=(ALL) NOPASSWD: ALL\n' "$ANSIBLE_USER" > "/etc/sudoers.d/$ANSIBLE_USER"
    chmod 440 "/etc/sudoers.d/$ANSIBLE_USER"
}

case "${ROLE:?}" in
control)
    log "installing ansible-core and git"
    retry 3 dnf -qy install ansible-core git python3 >/dev/null
    # rhel-system-roles and the bundled collections when the repo has them
    dnf -qy install rhel-system-roles ansible-collection-ansible-posix \
        ansible-collection-community-general >/dev/null 2>&1 || true
    make_user
    sudoers
    if [[ ! -f "$home/.ssh/id_ed25519" ]]; then
        log "generating the control node's SSH key"
        runuser -u "$ANSIBLE_USER" -- ssh-keygen -t ed25519 -N '' -q -f "$home/.ssh/id_ed25519"
    fi
    # The common collections (as the exam's execution environments bundle them). From
    # Ansible Galaxy (the DVD repos don't carry them); the control node has NAT internet.
    for coll in ansible.posix community.general; do
        runuser -l "$ANSIBLE_USER" -c "ansible-galaxy collection list $coll" &>/dev/null ||
            retry 3 runuser -l "$ANSIBLE_USER" -c "ansible-galaxy collection install $coll" >/dev/null
    done
    ;;

node)
    : "${AUTHKEY:?}"
    make_user
    sudoers
    ak="$home/.ssh/authorized_keys"
    touch "$ak"
    grep -qF "$AUTHKEY" "$ak" || echo "$AUTHKEY" >> "$ak"
    chmod 600 "$ak"; chown "$ANSIBLE_USER:$ANSIBLE_USER" "$ak"
    # Ansible modules need a Python on the managed node (RHEL 9 ships python3)
    command -v python3 >/dev/null || retry 3 dnf -qy install python3 >/dev/null
    ;;

inventory)
    : "${VM_DOMAIN:?}" "${NODES:?}"
    {
        echo "[webservers]"
        for n in $NODES; do echo "$n.$VM_DOMAIN"; done
        echo
        echo "[all:vars]"
        echo "ansible_user=$ANSIBLE_USER"
    } > "$home/inventory"
    cat > "$home/ansible.cfg" <<EOF
[defaults]
inventory = $home/inventory
remote_user = $ANSIBLE_USER
host_key_checking = False
retry_files_enabled = False

[privilege_escalation]
become = True
become_method = sudo
become_user = root
become_ask_pass = False
EOF
    chown "$ANSIBLE_USER:$ANSIBLE_USER" "$home/inventory" "$home/ansible.cfg"
    log "checking connectivity to the managed nodes"
    runuser -l "$ANSIBLE_USER" -c "cd ~ && ansible all -m ping -o" || fail "ansible ping failed"
    ;;
esac
