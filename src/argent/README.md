
# Argent (argent)

Installs and initializes [Argent](https://github.com/software-mansion/argent) — an MCP server for iOS Simulator and Android Emulator control — in the dev container by running `npx @swmansion/argent init -y`.

## Example Usage

```json
"features": {
    "ghcr.io/devcontainers/feature-starter/argent:1": {
        "version": "latest",
        "telemetry": true
    }
}
```

## Options

| Options Id | Description | Type | Default Value |
|-----|-----|-----|-----|
| version | Version of `@swmansion/argent` to run via npx. Accepts an npm dist-tag or semver range (e.g. `latest`, `0.13.0`). | string | latest |
| telemetry | Allow Argent to collect anonymous usage telemetry. When `false`, runs init with `--no-telemetry`. | boolean | true |

## Notes

`argent init` runs non-interactively (`-y`). In this mode it configures the MCP server for any detected editors (or all supported editors if none are detected), installs locally to the project, and adds Argent to editor auto-approve allowlists. These defaults are not configurable via CLI flags.

This feature requires Node.js / npx to be available in the container.

## Connecting to a host-side emulator and Metro

You can't run an iOS Simulator or a hardware-accelerated Android emulator inside a Linux dev container, so the usual setup is: the **simulator/emulator and Metro run on your host**, and the dev container drives them across the container boundary. Argent supports this by running its **tool-server on the host** (next to the emulator) and **linking** the container's MCP client to it.

### 1. Let the container reach the host

Inside a container the host is reachable at `host.docker.internal`. Docker Desktop (macOS/Windows) provides this automatically; on plain Linux Docker, add a gateway mapping in `devcontainer.json`:

```json
"runArgs": ["--add-host=host.docker.internal:host-gateway"]
```

### 2. Start the argent tool-server on the host

On the host (where the emulator runs), start the tool-server bound to all interfaces — the default bind address is `127.0.0.1`, which is **not** reachable from the container:

```sh
npx @swmansion/argent server start --host 0.0.0.0
```

It mints a bearer token and prints a connection string like:

```
argent link argent://<token>@<host>:3001
```

Copy the `<token>`. Add `--detach` to run it in the background, or `--no-auth` for a tokenless server (trusted machines only — binding `0.0.0.0` exposes it to your LAN).

### 3. Link the container to the host tool-server

Inside the dev container, point argent at the host's tool-server:

```sh
argent link --host host.docker.internal --port 3001 --token <token> --yes
```

All argent tool calls in the container now drive the emulator on the host. **Restart your editor afterwards** — a running `argent mcp` session caches the target at startup and won't pick up the new link until relaunched. If the pre-flight health check fails but you know the server is up, add `--no-verify`.

As a declarative alternative to `argent link`, set the tool-server URL via `remoteEnv` (it takes precedence over a saved link):

```json
"remoteEnv": {
    "ARGENT_TOOLS_URL": "http://host.docker.internal:3001"
}
```

### 4. Reach the host's Metro bundler

Metro on the host listens on port `8081`. From inside the container it's reachable at `http://host.docker.internal:8081` (e.g. to check `…/status` or trigger a reload). No port forwarding is needed — `forwardPorts` exposes *container* ports to the host, which is the opposite direction; reaching a host service is what `host.docker.internal` is for. The emulator itself talks to Metro entirely on the host, so the app loads its bundle without any extra wiring.

---

_Note: This file was auto-generated from the [devcontainer-feature.json](https://github.com/devcontainers/feature-starter/blob/main/src/argent/devcontainer-feature.json).  Add additional notes to a `NOTES.md`._
