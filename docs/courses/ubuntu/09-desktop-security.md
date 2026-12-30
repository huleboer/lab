# 9. Securing the desktop: PKI, Active Directory, ACLs (Desktop, 22%)

> **Estimate:** Read: ~25 min | Exercises: ~4 h | Total: ~4.5 h

## What this means

### PKI: who vouches for whom

| Part | What it does |
|---|---|
| **Key pair** | the private key signs and opens; the public one checks and locks |
| **Certificate** (X.509) | "this public key belongs to this name", signed by somebody, with an end date |
| **CSR** | the request: name and public key, signed with your private key. The private key **never** leaves you |
| **CA** | signs. The *root* signs itself and lies in a safe; the *intermediate* does the daily work |
| **Chain** | server → intermediate → root. The server must send the intermediate too |
| **Trust store** | the roots your machine believes: `/etc/ssl/certs`. Your own: a `.crt` in `/usr/local/share/ca-certificates/`, then `sudo update-ca-certificates` |
| **CRL, OCSP** | lists of certificates that no longer count |

On a desktop you meet it in the browser (HTTPS), Wi-Fi and VPN with certificates (802.1X), signed mail (S/MIME), smart cards, packages (`gpg`) and Secure Boot. **Firefox has a trust store of its own**, so a company CA must be put there too, or through a policy.

SSH keys and GPG are *not* PKI in this sense: no CA stands behind them (SSH can have one, but usually doesn't). You trust the key itself.

### Active Directory

A **domain** (realm) has users, groups, machines and policies in a directory (LDAP), logins with tickets (**Kerberos**) and finds everything through **DNS**. Three things that must be right first:

1. **DNS** points at the domain controller: `resolvectl query -t SRV _ldap._tcp.example.internal`
2. **The clock** is within five minutes, or Kerberos says no
3. **The machine's name** is right, and at most 15 characters

Then `realm discover`, `realm join`, and **SSSD** does the rest: finds users, checks passwords, remembers them when you are offline. Ubuntu has [ADSys](https://documentation.ubuntu.com/adsys/) as well, which applies Group Policy to Ubuntu (parts of it need Ubuntu Pro). The installer on the desktop can join the domain too.

### ACLs: more than owner, group and others

```bash
setfacl -m u:ola:rx,g:team:rwx DIR      # give
setfacl -d -m g:team:rwx DIR            # default for what is made in it from now on
setfacl -x u:ola DIR; setfacl -b DIR    # take one, take all
getfacl DIR
```

A `+` at the end of `ls -l` says that there is one. **The mask** is the ceiling for everybody but the owner and others: `#effective:r--` means that the mask cuts. `chmod g=…` changes *the mask* when there is an ACL, and that is the usual reason that it "stops working".

## Exercises

1. **A CA of your own** with `openssl`: a root, a request for `shop.example.internal`, and a certificate with the name in *subjectAltName*.
2. **Trust it.** Serve a page with it, and make `curl` accept it without `-k`. Then Firefox.
3. **Read others'.** Who has signed `canonical.com`, until when, and what does the chain look like?
4. **What is wrong?** What do you do about: *certificate has expired*; *self-signed certificate in certificate chain*; *no alternative certificate subject name matches*; *unable to get local issuer certificate*?
5. **ACL.** `/srv/projects`: `team` reads and writes, `mari` only reads, new files get the same, `ola` nothing, though `ola` is in `team`.
6. **The mask.** `chmod 750` on it. What happened to `team`? Put it right.
7. **A domain** in LXD: a Samba domain controller for `example.internal`.
8. **Join it** with `desk1` (or another container), and log in as a user from the domain. A home is to be made at the first login.
9. **Who gets in?** Only members of the domain group `linux-users` may log in.
10. **On paper:** `realm join` says *No such realm found*. And *Clock skew too great*. And the login works, but `sudo` doesn't. What do you do?

## How to solve

1. ```bash
   mkdir -p ~/ca && cd ~/ca
   openssl req -x509 -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes -days 3650 -keyout ca.key -out ca.crt -subj '/CN=My lab CA' -addext 'keyUsage=critical,keyCertSign,cRLSign'
   openssl req -new -newkey ec -pkeyopt ec_paramgen_curve:P-256 -nodes -keyout shop.key -out shop.csr -subj '/CN=shop.example.internal'
   printf 'subjectAltName=DNS:shop.example.internal\nextendedKeyUsage=serverAuth\n' > shop.ext
   openssl x509 -req -in shop.csr -CA ca.crt -CAkey ca.key -CAcreateserial -days 90 -extfile shop.ext -out shop.crt
   openssl verify -CAfile ca.crt shop.crt
   ```
   Without `-extfile` the certificate has no *subjectAltName*, and no browser accepts it: the CN hasn't counted for years.
2. ```bash
   echo '127.0.0.1 shop.example.internal' | sudo tee -a /etc/hosts
   openssl s_server -accept 8443 -cert shop.crt -key shop.key -www &
   curl https://shop.example.internal:8443/ | head -n 3     # no
   sudo cp ca.crt /usr/local/share/ca-certificates/my-lab-ca.crt && sudo update-ca-certificates
   curl https://shop.example.internal:8443/ | head -n 3     # yes (openssl only answers GET, not curl -I)
   ```
   Firefox: *Settings → Privacy & Security → Certificates → View Certificates → Authorities → Import*.
3. `openssl s_client -connect canonical.com:443 -servername canonical.com -showcerts </dev/null | openssl x509 -noout -subject -issuer -enddate`.
4. Renew it (and check the clock of the *client*); put the company's CA in the trust store, if it really is theirs; a certificate with the right name; the server doesn't send the intermediate: put it in the server's file, after its own.
5. ```bash
   sudo install -d -m 2770 -g team /srv/projects
   sudo setfacl -m g:team:rwx,u:mari:rx,u:ola:--- /srv/projects
   sudo setfacl -d -m g:team:rwx,u:mari:rx,u:ola:--- /srv/projects
   ```
   A line for a *user* wins over the lines for groups, so mari only reads and ola is shut out, though both are in `team`.
6. `getfacl` shows `group:team:rwx #effective:r-x`: `chmod` set the mask to `r-x`. `sudo setfacl -m m::rwx /srv/projects`.
7. In a container called `dc1`:

   ```bash
   lxc launch ubuntu:26.04 dc1 && lxc exec dc1 -- cloud-init status --wait
   lxc shell dc1
   export DEBIAN_FRONTEND=noninteractive
   apt-get update && apt-get install -y samba-ad-dc krb5-user winbind
   systemctl disable --now smbd nmbd winbind systemd-resolved
   rm -f /etc/samba/smb.conf /etc/resolv.conf; echo 'nameserver 127.0.0.1' > /etc/resolv.conf
   read -rs PW                                      # a password for Administrator, with three kinds of characters
   samba-tool domain provision --realm=EXAMPLE.INTERNAL --domain=EXAMPLE --server-role=dc --dns-backend=SAMBA_INTERNAL --option='dns forwarder = 9.9.9.9' --option='posix:eadb = /var/lib/samba/private/eadb.tdb' --adminpass="$PW"
   cp /var/lib/samba/private/krb5.conf /etc/krb5.conf
   systemctl unmask samba-ad-dc; systemctl enable --now samba-ad-dc
   samba-tool user create kari; samba-tool group add linux-users; samba-tool group addmembers linux-users kari
   ```
   `posix:eadb` is for the container: the domain controller keeps Windows' rights in special attributes on the files, which an ordinary container may not write, so they go in a small database instead. On a real server, leave it out.
8. On `desk1`, with the container's address from `lxc list`:

   ```bash
   sudo apt install realmd sssd-ad sssd-tools adcli libnss-sss libpam-sss
   sudo resolvectl dns lxdbr0 DC-ADDRESS && sudo resolvectl domain lxdbr0 '~example.internal'
   resolvectl query -t SRV _ldap._tcp.example.internal
   realm discover example.internal
   sudo realm join -U Administrator example.internal
   sudo pam-auth-update --enable mkhomedir
   id kari@example.internal && su - kari@example.internal
   ```
   In `/etc/sssd/sssd.conf`, `use_fully_qualified_names = False` lets you write only `kari`. `sudo systemctl restart sssd` afterwards. `systemctl --failed` may show three sockets, `sssd-nss`, `sssd-pac` and `sssd-pam`: sssd starts those parts itself, so `sudo systemctl disable` the sockets, and `sudo systemctl reset-failed`.
9. `sudo realm deny --all && sudo realm permit -g linux-users@example.internal`. `realm list` shows it under *permitted-groups*.
10. *No such realm*: DNS doesn't point at the domain controller; ask for the SRV record. *Clock skew*: `timedatectl`, and the same time source as the domain. *sudo*: logging in and becoming root are two things; a file in `/etc/sudoers.d` with `%linux-users@example.internal ALL=(ALL) ALL` (a space in the group name is written `\ `).
