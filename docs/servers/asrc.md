# asrc

| Item        | Value                         |
|-------------|-------------------------------|
| Host        | ASRC                          |
| OS          | Ubuntu 24.04                  |
| Role        | GPU compute                   |
| GPU         | NVIDIA                        |
| Stacks      | authentik, kaneo, coder, typstdrive, astroswarm-worker, beszel-agent, dockge |
| STACKS_DIR  | /opt/stacks                   |
| Updates     | 05:00 daily, packages and stacks |

## Ports

| Port | Protocol | Service  | Exposure                            |
|------|----------|----------|-------------------------------------|
| 22   | tcp      | SSH      | LAN, VPN                            |
| 5001 | tcp      | Dockge   | LAN, VPN                            |
| 8083 | tcp      | Authentik | VPN, Netbird IP only               |
| 5173 | tcp      | Kaneo    | VPN, Netbird IP only                |
| 8005 | tcp      | Coder    | VPN, Netbird IP only                |
| 3000 | tcp      | TypstDrive | VPN, Netbird IP only              |
| 45876 | tcp     | Beszel agent | LAN, VPN                        |

## Setup

1. Install the NVIDIA driver and reboot, see [GPU](../gpu.md)
2. `git clone <repo-url> ~/labnet`
3. `sudo bash ~/labnet/install.sh asrc`
4. Join the VPN: `sudo netbird up --management-url https://netbird.autonomousrobotics.club --setup-key <key>`

The install script sets up Docker, the NVIDIA Container Toolkit, the Netbird client, all stacks and the update timer.

## Notes

- Kaneo and Coder use the central database on ugreen over the VPN (`DATABASE_HOST`), see [database](../stacks/database.md). Authentik keeps its own Postgres
- Coder runs here and uses the `coder` database on ugreen, see [coder](../stacks/coder.md)
- Kaneo runs here and uses the `kaneo` database on ugreen, see [kaneo](../stacks/kaneo.md)
- Authentik runs here with its own Postgres, see [authentik](../stacks/authentik.md). Docker waits for Netbird at boot (`WAIT_FOR_NETBIRD=true`) because Authentik is bound to the Netbird IP
- The central database moved to ugreen, connect to it over the VPN, see [database](../stacks/database.md)
- The AstroSwarm worker runs here and connects to a server hosted elsewhere, see [astroswarm-worker](../stacks/astroswarm-worker.md)
