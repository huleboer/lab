# Practical trial exam: 2 hours

On `vault1`, as root, in this folder. `./make.sh` sets the scene, `./check.sh` says how it went. You may use Vault's documentation, nothing else. `vault` is `bao` on the OpenBao lab.

**A. A server that doesn't start (25 min).** `a-server/server.hcl` is somebody's work. Make it start, on port 8400 on this machine only. Initialize it with three keys of which two are needed, keep the answer in `a-server/init.json` (`-format=json`), unseal it, and turn on a file audit device.

**B. Too many rights (25 min).** The secrets are in `shop/`. The user `nina` (password `trial`) shall read everything under `shop/app/`, except `payroll`. The policy is called `shop-read`. Give it to the *group* `shop`, and nothing to the user directly.

**C. The agent (30 min).** An AppRole `robot` with the policy `shop-read`, *batch* tokens, valid for 10 minutes. `c-agent/agent.hcl` has two faults. Get it to write `c-agent/out.env`, readable by you only, and to follow when the colour changes: try with `vault kv put shop/app/web color=green`.

**D. The cluster (20 min).** Take a snapshot to `d.snap`. Make a new root token with the recovery keys and put it, alone, in `d-root.token`. Let autopilot remove dead servers, but never go below three.

**E. A key that must be changed (20 min).** `e-old.txt` is encrypted with `trial-transit/keys/orders`. Change the key, move the text to the new version without seeing it in clear, into `e-new.txt`, and make sure that the old version can't be opened any more.

Clean up afterwards: `vault secrets disable shop`, `vault secrets disable trial-transit`, `vault token revoke "$(cat d-root.token)"`, stop the server on port 8400 and the agent.
