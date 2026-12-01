# authentik

Authentik identity provider for single sign-on across lab services.

| Item        | Value                                  |
|-------------|----------------------------------------|
| Server      | asrc                                   |
| Images      | ghcr.io/goauthentik/server:`AUTHENTIK_TAG`, postgres:16 |
| Containers  | authentik-server, authentik-worker, authentik-postgres |
| Source      | `servers/asrc/stacks/authentik`        |
| Data        | `/opt/stacks/authentik/data`           |
| Secrets     | `/opt/stacks/authentik/.env`           |
| Database    | Own Postgres inside the stack          |

## Ports

| Host port | Container        | Container port | Protocol | Service        | Exposure |
|-----------|------------------|----------------|----------|----------------|----------|
| `AUTHENTIK_BIND_ADDRESS`:8083 | authentik-server | 9000 | tcp | Web UI and API | VPN |

## Volumes

| Host               | Container                 | Purpose                    |
|--------------------|---------------------------|----------------------------|
| ./data/postgres    | /var/lib/postgresql/data  | Postgres data              |
| ./data/authentik   | /data                     | Media and uploaded files   |
| ./certs            | /certs                    | Certificates for the worker |
| ./custom-templates | /templates                | Custom templates           |
| ./blueprints       | /blueprints/custom        | Blueprints applied on start |

## Environment

| Variable                        | Description                                         |
|---------------------------------|-----------------------------------------------------|
| AUTHENTIK_TAG                   | Image version, `2026.8.7`                           |
| AUTHENTIK_SECRET_KEY            | Cookie signing key, never change it after install   |
| AUTHENTIK_POSTGRESQL__PASSWORD  | Password for the `authentik` Postgres role          |
| AUTHENTIK_BOOTSTRAP_PASSWORD    | Password for `akadmin`, only read on the first start |
| NETBIRD_OIDC_CLIENT_SECRET      | Client secret of the Netbird provider               |
| AUTHENTIK_EMAIL__*              | Email for password resets and invitations, Gmail on port 587 with TLS, set USERNAME, PASSWORD (app password) and FROM |

Secrets are generated on the first deploy and kept in `.env`.

## Blueprints

| File                      | Creates                                                       |
|---------------------------|---------------------------------------------------------------|
| `blueprints/netbird.yaml` | OAuth2 provider and application `netbird` for the Netbird login |

The Netbird provider uses client ID `netbird`, the secret from `NETBIRD_OIDC_CLIENT_SECRET` and the redirect URL `https://<NETBIRD_DOMAIN>/oauth2/callback`. See [netbird](netbird.md) for the Netbird side.

Blueprints are applied when the worker starts and again every hour. On the very first start the Netbird blueprint can fail because the default flows do not exist yet. Check it under Customization, Blueprints in the admin UI and apply it again there.

## NPM proxy host

Create a proxy host for `AUTHENTIK_DOMAIN` with SSL, HTTP/2 and websockets enabled. Paste `/opt/stacks/npm/proxy-hosts/authentik.conf` from oracle in the Advanced tab, see [npm](npm.md). It raises the proxy timeout to 180 seconds. Paste it again when the file changes.

| Location | Forward to        | Scheme |
|----------|-------------------|--------|
| `/`      | 100.82.81.157:8083 | http  |

## Setup

1. Point a DNS A record for `AUTHENTIK_DOMAIN` to the oracle public IP
2. Check `AUTHENTIK_DOMAIN` (`auth.autonomousrobotics.club`) and `AUTHENTIK_BIND_ADDRESS` (Netbird IP of asrc) in `servers/asrc/server.env`
3. Run `install.sh` or `update.sh` on asrc
4. Add the NPM proxy host on oracle
5. Read `AUTHENTIK_BOOTSTRAP_PASSWORD` from `/opt/stacks/authentik/.env`
6. Open `https://<AUTHENTIK_DOMAIN>` and log in as `akadmin`
7. Change the `akadmin` password and add your own admin user
8. Check that the Netbird blueprint is applied, then add Authentik in Netbird, see [netbird](netbird.md)

## Backups

```
docker exec authentik-postgres pg_dump -U authentik authentik > authentik.sql
```

Back up `/opt/stacks/authentik/.env` and `/opt/stacks/authentik/data/authentik` as well.

## Notes

- Authentik always uses its own Postgres in the stack, never the central database on ugreen
- Authentik runs on asrc and is reached through NPM on oracle over Netbird. If asrc or the VPN is down, SSO logins fail, the built-in Netbird admin login keeps working
- Port 8083 is bound to the Netbird IP of asrc, so it is not reachable from the university LAN. `WAIT_FOR_NETBIRD=true` makes Docker wait for Netbird at boot
- Changing `AUTHENTIK_POSTGRESQL__PASSWORD` in `.env` does not change the role password in an existing database
- Authentik is pinned to a version, the `latest` tag is frozen at 2025.2 and must not be used. To upgrade, read the release notes, change `AUTHENTIK_TAG` in `/opt/stacks/authentik/.env` and run `update.sh`

## Moving from oracle

Authentik ran on oracle until December 2026 and was moved because 951 MiB of memory was not enough. The move copies the whole stack folder, so the database, secrets and uploaded files stay the same.
