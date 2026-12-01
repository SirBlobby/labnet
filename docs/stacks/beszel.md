# beszel

Lightweight server monitoring. The hub on oracle collects CPU, memory, swap, disk, network, GPU and container stats from an agent on every server.

| Item        | Value                                              |
|-------------|----------------------------------------------------|
| Hub server  | oracle                                             |
| Agent servers | oracle, arc, asrc, ugreen                        |
| Images      | henrygd/beszel, henrygd/beszel-agent, henrygd/beszel-agent-nvidia (arc, asrc) |
| Containers  | beszel, beszel-agent                               |
| Source      | `servers/oracle/stacks/beszel`, `servers/<name>/stacks/beszel-agent` |
| Hub data    | `/opt/stacks/beszel/data`                          |
| Agent key   | `STACKS_DIR/beszel-agent/.env`                     |
| Address     | `http://up.robotics.lab`, VPN only             |

## Ports

| Server | Host port | Container    | Container port | Protocol | Service        | Exposure |
|--------|-----------|--------------|----------------|----------|----------------|----------|
| oracle | 8085      | beszel       | 8090           | tcp      | Hub web UI     | Local    |
| arc, asrc, ugreen | 45876 | beszel-agent | host network | tcp   | Agent          | VPN      |

The agent on oracle does not open a port. It talks to the hub through a socket in `/opt/stacks/beszel/socket`, so the Oracle firewall needs no change.

The agents only accept connections from the hub that holds the matching key.

## Volumes

| Stack        | Host                         | Container                  | Purpose                  |
|--------------|------------------------------|----------------------------|--------------------------|
| beszel       | ./data                       | /beszel_data               | Hub database and SSH key |
| beszel       | ./socket                     | /beszel_socket             | Socket of the oracle agent |
| beszel-agent | /var/run/docker.sock         | /var/run/docker.sock       | Container stats, read only |
| beszel-agent | ./data                       | /var/lib/beszel-agent      | Agent fingerprint        |
| beszel-agent | /opt/stacks/beszel/socket (oracle) | /beszel_socket       | Socket shared with the hub |
| beszel-agent | /volume1/.beszel (ugreen)    | /extra-filesystems/volume1 | Disk usage of the NAS pool |

## Environment

| Variable            | Stack        | Default                      | Description                                   |
|---------------------|--------------|------------------------------|-----------------------------------------------|
| BESZEL_AGENT_LISTEN | beszel-agent | `45876`, socket on oracle    | Port, `address:port` or socket path the agent listens on |
| BESZEL_AGENT_KEY    | beszel-agent | empty                        | Public key of the hub, the agent does not start without it |

## Setup

1. Run `update.sh` on oracle
2. In the Netbird dashboard add an A record `up` in the `robotics.lab` zone that points to the oracle Netbird IP
3. In NPM add a proxy host `up.robotics.lab` to `172.17.0.1:8085`, websockets on, access list `vpn-only`
4. Open `http://up.robotics.lab` and create the admin account
5. Click Add System and copy the public key
6. On each server put the key in `STACKS_DIR/beszel-agent/.env` with quotes, then run `update.sh`:
   ```
   BESZEL_AGENT_KEY="ssh-ed25519 AAAA..."
   ```
7. In the hub add each system:

| System | Host                         | Port  |
|--------|------------------------------|-------|
| oracle | `/beszel_socket/beszel.sock` | empty |
| arc    | `100.82.10.108`              | 45876 |
| asrc   | `100.82.81.157`              | 45876 |
| ugreen | `100.82.4.126`               | 45876 |

The key is the same for every agent. `update.sh` keeps it in `.env`.

## Login with Authentik

1. In Authentik create an application `Beszel` with an OAuth2/OpenID provider, client type confidential, redirect URI `http://up.robotics.lab/api/oauth2-redirect`, grant types Authorization Code and Refresh token
2. Open `http://up.robotics.lab/_/`, Collections, hover `users` and click the gear, Options, OAuth2, add provider OIDC:

| Field         | Value                                                           |
|---------------|-----------------------------------------------------------------|
| Display name  | `Authentik`                                                     |
| Client ID     | From the Authentik provider                                     |
| Client secret | From the Authentik provider                                     |
| Auth URL      | `https://auth.autonomousrobotics.club/application/o/authorize/` |
| Token URL     | `https://auth.autonomousrobotics.club/application/o/token/`     |
| User info URL | `https://auth.autonomousrobotics.club/application/o/userinfo/`  |
| Support PKCE  | On                                                              |

`USER_CREATION=true` in the hub compose file creates a Beszel user on the first Authentik login. New users are regular users, make them admins in the `users` collection. `SHARE_ALL_SYSTEMS=true` shows every system to every user, so new users do not need to be added to each system. A user whose email already exists in Beszel is linked to that account. Bind a group to the Beszel application in Authentik to choose who can log in.

## GPU

arc and asrc use the `beszel-agent-nvidia` image with the NVIDIA runtime, so GPU usage, memory and temperature show in the hub. It needs the NVIDIA Container Toolkit, see [GPU](../gpu.md).

## Notes

- Until the key is set the agent restarts in a loop, this is expected
- The hub reaches the other agents over Netbird, so oracle must be connected to the VPN and the Netbird access policies must let oracle reach port 45876
- Keep 8085 closed in the security list, the UI is reached through NPM
- The hub uses about 30 MB of memory and each agent about 10 MB
