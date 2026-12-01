# npm

Nginx Proxy Manager, the public reverse proxy for all services.

| Item        | Value                                  |
|-------------|----------------------------------------|
| Server      | oracle                                 |
| Image       | jc21/nginx-proxy-manager:latest        |
| Container   | nginx-proxy-manager                    |
| Source      | `servers/oracle/stacks/npm`            |
| Data        | `/opt/stacks/npm/data`, `/opt/stacks/npm/letsencrypt` |
| Database    | Built-in SQLite                        |

## Ports

| Host port | Container port | Protocol | Service    | Exposure |
|-----------|----------------|----------|------------|----------|
| 80        | 80             | tcp      | HTTP       | Public   |
| 443       | 443            | tcp      | HTTPS      | Public   |
| 81        | 81             | tcp      | Admin UI   | VPN      |

## Volumes

| Host           | Container        | Purpose                 |
|----------------|------------------|-------------------------|
| ./data         | /data            | Settings and proxy hosts |
| ./letsencrypt  | /etc/letsencrypt | SSL certificates        |

## Setup

1. Open `http://<oracle netbird ip>:81`
2. Log in with the default account and change it right away
3. Add proxy hosts, see [netbird](netbird.md) for the Netbird domain

## Proxy hosts

| Domain               | Forward to                 | Notes                     |
|----------------------|----------------------------|---------------------------|
| `NETBIRD_DOMAIN`     | 172.17.0.1:8082            | Advanced config from `proxy-hosts/netbird.conf` |
| `AUTHENTIK_DOMAIN`   | 100.82.81.157:8083         | Advanced config from `proxy-hosts/authentik.conf` |
| `npm.robotics.lab`   | 127.0.0.1:81               | VPN only, access list `vpn-only` |
| `docker.robotics.lab` | 172.17.0.1:5001           | VPN only, websockets on   |
| `glance.robotics.lab` | 172.17.0.1:8084           | VPN only, see [glance](glance.md) |
| `up.robotics.lab` | 172.17.0.1:8085           | VPN only, websockets on, see [beszel](beszel.md) |
| `tasks.autonomousrobotics.club` | 100.82.81.157:5173 | Kaneo on asrc, websockets on, see [kaneo](kaneo.md) |
| `typst.autonomousrobotics.club` | 100.82.81.157:3000 | TypstDrive on asrc, websockets on, Advanced config from `proxy-hosts/typstdrive.conf` |
| `git.autonomousrobotics.club` | 100.82.4.126:3001 | Forgejo on ugreen, websockets on, Advanced config from `proxy-hosts/forgejo.conf` |
| `bucket.autonomousrobotics.club` | 100.82.4.126:9000 | RustFS S3 API on ugreen, Advanced config from `proxy-hosts/rustfs.conf`, see [rustfs](rustfs.md) |
| `coder.robotics.lab` | 100.82.81.157:8005        | Coder on asrc, VPN only, websockets on, see [coder](coder.md) |
| `d1.robotics.lab`     | 100.82.10.108:5001        | Dockge on arc, VPN only, websockets on |
| Lab services         | `<server netbird ip>:<port>` | Requires Netbird client on oracle |

Add every new public domain to this table.

## Proxy host config

NPM keeps proxy hosts in its own database, so they are added in the admin UI. The config for the Advanced tab is kept in `servers/oracle/stacks/npm/proxy-hosts` and copied to `/opt/stacks/npm/proxy-hosts` on every update.

For each host:

1. Add a proxy host with the domain and forward target from the table above, scheme `http`
2. Turn on Websockets Support and Block Common Exploits
3. On the SSL tab request a certificate and turn on Force SSL and HTTP/2 Support
4. On the Advanced tab paste the content of the matching file in `proxy-hosts`

`172.17.0.1` is the Docker host address, NPM reaches the other stacks through their published ports.

## Notes

- Back up `data` and `letsencrypt`
- Let's Encrypt needs port 80 open
