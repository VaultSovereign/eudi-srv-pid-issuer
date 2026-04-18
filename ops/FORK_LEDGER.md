# Fork Custody Ledger — VaultSovereign/eudi-srv-pid-issuer

> Operator-controlled execution lane. Custody, not divergence.

## Trust Model

| Layer | Source |
|---|---|
| Canonical spec | ARF / EUDI upstream docs |
| Canonical implementation | `eu-digital-identity-wallet/eudi-srv-pid-issuer` |
| Controlled derivative | `VaultSovereign/eudi-srv-pid-issuer` (this fork) |
| Local runtime proof | docker-compose state, logs, reachable endpoint, wallet issuance test |

## Remotes

| Name | URL |
|---|---|
| `origin` | https://github.com/VaultSovereign/eudi-srv-pid-issuer.git |
| `upstream` | https://github.com/eu-digital-identity-wallet/eudi-srv-pid-issuer.git |

## Fork Point (verified 2026-04-18)

- `HEAD` = `028821e4919a0552b744ca7e4711737760689a58`
- `upstream/main` = `028821e4919a0552b744ca7e4711737760689a58`
- Status: **fully synchronized** (zero divergence)
- Last upstream tag: `v0.8.0`

## Branches

- `main` — mirror of upstream/main (no operator commits)
- `witnessops/local-bootstrap` — operator/dev-cert/config patches only

## Local Runtime Result (2026-04-18, first attempt)

Host: macOS arm64 / colima (vz, no Rosetta) / Docker 29.2.1

| Container | Status |
|---|---|
| `keycloak` | Up (healthy) — 8080/8443/9000 internal |
| `haproxy`  | Up — exposes 80/443 |
| `pid-issuer` | **Exited (82)** at boot — issuer code not executed |

### Verification state (bounded language)

| State | Value |
|---|---|
| forked | true |
| synchronized (zero divergence) | true |
| boot attempted | true |
| issuer executed | **false** (runtime died before JVM app start) |
| verified locally | false |

> Failure is attributed to the emulation/platform path, not to issuer code.

### Root cause

```
ERROR: failed to launch: exec.d: failed to execute exec.d file at path
'/layers/paketo-buildpacks_bellsoft-liberica/helper/exec.d/memory-calculator':
exit status 2
```

The published image `ghcr.io/eu-digital-identity-wallet/eudi-srv-pid-issuer:edge`
is `linux/amd64` only. Under QEMU user-mode emulation on the aarch64 colima VM,
the Paketo memory-calculator helper (a Go binary) SIGSEGVs during GC mark
(`runtime: marked free object in span ...`). This is an emulator/runtime
incompatibility, not an issuer-code defect.

### Remediation options (no semantic changes to issuance flow)

1. **Recommended**: re-create colima with Rosetta-backed amd64 emulation:
   ```
   colima stop
   colima start --vm-type=vz --vz-rosetta --arch aarch64 --cpu 4 --memory 8
   ```
   Impact: restarts all currently-running containers (9). Coordinate first.

2. **Alternative**: build the issuer locally for arm64 from source on this
   `witnessops/local-bootstrap` branch:
   ```
   ./gradlew bootBuildImage --imageName=local/pid-issuer:arm64
   ```
   Then override the image in a `docker-compose.override.yaml` on this branch
   (override only — do NOT mutate upstream `docker-compose.yaml`).

3. **Workaround**: pin `JAVA_TOOL_OPTIONS=-Xmx512m -Xss512k` and supply
   `BPL_JVM_THREAD_COUNT=50` to bypass memory-calculator detection. Does NOT
   fix the SIGSEGV (helper still runs); included only for completeness.

## Next Operator Artifacts To Record

- [ ] reachable endpoint (`https://localhost/pid-issuer/.well-known/openid-credential-issuer`)
- [ ] wallet issuance test result (Android emulator)
- [ ] env / cert deltas required for emulator reachability
- [ ] signed tag policy on `origin/main` mirror commits
- [ ] protected branch rule on `origin/main`

## Divergence Ledger

| Date | Branch | Commit | Purpose | Reverts upstream? |
|---|---|---|---|---|
| _none yet_ | | | | |
