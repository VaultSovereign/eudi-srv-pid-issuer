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

## Closure Conditions for `witnessops/arm64-runtime`

Concrete probes (not narrative). All five must hold before any "verified locally"
label may be applied:

1. **Container liveness**
   `docker compose ps pid-issuer` → STATUS contains `Up` (not `Exited`).
2. **Endpoint reachability — liveness**
   `curl -sk -o /dev/null -w '%{http_code}\n' https://localhost/pid-issuer/actuator/health`
   → `200`, body JSON contains `"status":"UP"`.
3. **Application execution — issuer-functional**
   `curl -sk https://localhost/pid-issuer/.well-known/openid-credential-issuer`
   → `200`, body JSON contains `"credential_issuer"` field.
   (Spring Boot startup banner + `Started PidIssuerApplication` in logs is a
   secondary indicator, not a substitute for this probe.)
4. **Functional path exercise**
   Wallet (Android emulator) issuance attempt reaches issuer endpoints; pid-issuer
   logs show inbound `/credential_offer`, `/par`, `/token`, `/credential` traffic.
5. **Ledgered proof update**
   `ops/fork-ledger.json` field `verification_state.verified_locally` set to `true`
   in the same commit that records the run evidence (curl outputs, log excerpts,
   wallet test result).

## Next Operator Artifacts To Record (open)

- [ ] env / cert deltas required for Android emulator reachability
- [ ] signed-tag key configuration (then enforce `required_signatures` on `main`)
- [ ] CODEOWNERS / push restrictions if operators > 1

## Divergence Ledger

| Date | Branch | Commit | Purpose | Reverts upstream? |
|---|---|---|---|---|
| _none yet_ | | | | |
