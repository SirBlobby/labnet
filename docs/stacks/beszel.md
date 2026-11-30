# beszel

Lightweight server monitoring. The hub on ugreen collects CPU, memory, swap, disk, network, GPU and container stats from an agent on every server.

| Item        | Value                                              |
|-------------|----------------------------------------------------|
| Hub server  | ugreen                                             |
| Agent servers | oracle, arc, asrc, ugreen                        |
| Images      | henrygd/beszel, henrygd/beszel-agent, henrygd/beszel-agent-nvidia (arc, asrc) |
| Containers  | beszel, beszel-agent                               |
| Source      | `servers/ugreen/stacks/beszel`, `servers/<name>/stacks/beszel-agent` |
| Hub data    | `/volume1/docker/stacks/beszel/data`               |
| Agent key   | `STACKS_DIR/beszel-agent/.env`                     |

## Ports

| Server | Host port                  | Container    | Protocol | Service        | Exposure  |
|--------|----------------------------|--------------|----------|----------------|-----------|
| ugreen | `BESZEL_BIND_ADDRESS`:8090 | beszel       | tcp      | Hub web UI     | LAN, VPN  |
| all    | 45876                      | beszel-agent | tcp      | Agent, host network | VPN  |

The agent only accepts connections from the hub that holds the matching key.

## Volumes

| Stack        | Host                       | Container                  | Purpose                  |
|--------------|----------------------------|----------------------------|--------------------------|
| beszel       | ./data                     | /beszel_data               | Hub database and SSH key |
| beszel-agent | /var/run/docker.sock       | /var/run/docker.sock       | Container stats, read only |
| beszel-agent | ./data                     | /var/lib/beszel-agent      | Agent fingerprint        |
| beszel-agent | /volume1/.beszel (ugreen)  | /extra-filesystems/volume1 | Disk usage of the NAS pool |

## Environment

| Variable            | Stack        | Default  | Description                                   |
|---------------------|--------------|----------|-----------------------------------------------|
| BESZEL_BIND_ADDRESS | beszel       | `0.0.0.0` | Set in `servers/ugreen/server.env`           |
| BESZEL_AGENT_LISTEN | beszel-agent | `45876`  | Port or `address:port` the agent listens on   |
| BESZEL_AGENT_KEY    | beszel-agent | empty    | Public key of the hub, the agent does not start without it |

## Setup

1. Run `update.sh` on ugreen, then open `http://192.168.1.244:8090` and create the admin account
2. In the hub click Add System and copy the public key
3. On each server put the key in `STACKS_DIR/beszel-agent/.env` with quotes, then run `update.sh`:
   ```
   BESZEL_AGENT_KEY="ssh-ed25519 AAAA..."
   ```
4. In the hub add each system with its Netbird IP and port `45876`

| System | Host           |
|--------|----------------|
| oracle | Netbird IP of oracle |
| arc    | `100.82.10.108` |
| asrc   | `100.82.81.157` |
| ugreen | `100.82.4.126`  |

The key is the same for every agent. `update.sh` keeps it in `.env`.

## GPU

arc and asrc use the `beszel-agent-nvidia` image with the NVIDIA runtime, so GPU usage, memory and temperature show in the hub. It needs the NVIDIA Container Toolkit, see [GPU](../gpu.md).

## Notes

- Until the key is set the agent restarts in a loop, this is expected
- The Netbird access policies must let ugreen reach port 45876 on every server
- On oracle the host `iptables` rules may block the agent. Allow it on the VPN interface only: `sudo iptables -I INPUT -i wt0 -p tcp --dport 45876 -j ACCEPT`
- Keep 45876 closed in the Oracle security list
- The agent uses about 10 MB of memory, so it is safe on oracle
