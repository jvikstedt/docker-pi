# Docker Pi Agent

A sandboxed Docker environment for running the [`pi`](https://pi.dev) coding agent, network-locked to talk only to a local LLM server on your LAN.

On start, the container drops all outbound traffic by default (`iptables -P OUTPUT DROP`) and only allows loopback, one allowed LAN IP — your local model server — and replies on a port you [choose to expose](#exposing-a-port). DNS is blocked too, since lookups could carry data out, so use IP addresses rather than hostnames. This keeps the agent from reaching the wider internet while it works inside `/workspace`.

## Build

```bash
./build.sh
```

Builds the `ubuntu-pi` image: installs Node.js and the `pi` CLI, and bakes in your local `pi-agent/` config and `certs/` (see below).

## Run

```bash
LLM_HOST=<LLM_SERVER_IP> ./run.sh [args...]
```

Runs the image with `NET_ADMIN`/`NET_RAW` capabilities (required for the iptables lockdown), mounting the current directory as `/workspace`. With no arguments it launches `pi`; any arguments are passed through as the container command instead.

`LLM_HOST` sets the one LAN IP the container is allowed to reach (your local model server); it defaults to `192.168.1.100` if unset.

### Exposing a port

No port is published by default. Set `EXPOSE_PORT` to reach a service running inside the container from the host:

```bash
EXPOSE_PORT=4747 ./run.sh
```

A service listening on `127.0.0.1:4747` inside the container is then reachable at <http://127.0.0.1:4747> on the host (loopback only, not the LAN). Set `HOST_PORT` as well to use a different port on the host, e.g. when running several containers at once.

**Warning:** the agent controls what this port serves. A page opened in your normal browser runs outside the container's firewall and can send data to the internet. Use `curl` or a browser profile without internet access.

## Configuration

Two directories hold machine-specific setup and are git-ignored (only their `.gitkeep` is tracked) so your local network details never leave your machine:

### `pi-agent/`

Copied into the image at `/home/ubuntu/.pi/agent/` during build. Populate it yourself before building:

**`pi-agent/models.json`** — points `pi` at your local LLM server (e.g. llama.cpp serving an OpenAI-compatible API):

```json
{
  "providers": {
    "llama-cpp": {
      "baseUrl": "https://<LLM_SERVER_IP>:443/v1",
      "api": "openai-completions",
      "apiKey": "local",
      "models": [
        {
          "id": "local-model",
          "name": "local-model",
          "reasoning": true,
          "contextWindow": 62000,
          "maxTokens": 32000,
          "cost": { "input": 0, "output": 0, "cacheRead": 0, "cacheWrite": 0 },
          "input": ["text"]
        }
      ]
    }
  }
}
```

**`pi-agent/skills/<name>/SKILL.md`** — custom skills for `pi`

### `certs/`

Place your LLM server's certificate here (e.g. `certs/llama.crt`) if it uses a self-signed cert — it's installed via `update-ca-certificates` during build and trusted by Node through `NODE_EXTRA_CA_CERTS`.

### `LLM_HOST`

Set this env var (see [Run](#run)) to your LLM server's LAN IP so the container's outbound firewall rule allows it.
