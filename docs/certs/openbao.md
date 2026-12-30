# OpenBao

**Lab:** `openbao` (`mklab up openbao`) — the **same lab as [vault](vault.md)**, but
running **OpenBao**, the open-source (Linux Foundation) fork of HashiCorp Vault. It is a
3-node Integrated-Storage (Raft) cluster; the CLI is `bao` instead of `vault`, and the API
and command set are compatible. The node names are the same as the vault lab (`vault1`–`vault3`, plus `dr1`):

```
mklab ssh openbao root@vault1
export BAO_ADDR=https://127.0.0.1:8200 BAO_SKIP_VERIFY=1
bao status
```

**Certification:** there is **no separate OpenBao certification exam**. Because OpenBao is
API-compatible with Vault, the **[Vault study guide](vault.md)** — secrets engines (KV v2,
Transit, database, PKI), auth methods (AppRole, userpass, token), policies, leases and
renewal, and the Raft/operations topics — applies directly here; just read `bao` for
`vault` and `BAO_ADDR`/`BAO_TOKEN` for `VAULT_ADDR`/`VAULT_TOKEN`. Use it to prepare for
the **HashiCorp Vault Operations Advanced** exam on a fully open-source stack, or
simply to learn OpenBao.

**How to use this file:** follow the exercises in [vault.md](vault.md); the verification
script already supports OpenBao (it detects the `bao` binary and the `/root/bao-init.json`
init file):

```
mklab ssh openbao root@vault1 'bash -s' < docs/certs/verify/vault.sh
```

The course [Vault and OpenBao](../courses/vault/README.md) says where the two differ (audit devices, `rotate-keys`, namespaces). See [vault.md](vault.md) for the full set of exercises, worked solutions and the objective
mapping.
