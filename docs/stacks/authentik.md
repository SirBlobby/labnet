# authentik

Authentik identity provider for single sign-on across lab services.

| Item        | Value                                  |
|-------------|----------------------------------------|
| Server      | oracle                                 |
| Images      | ghcr.io/goauthentik/server:`AUTHENTIK_TAG`, postgres:16 |
| Containers  | authentik-server, authentik-worker, authentik-postgres |
| Source      | `servers/oracle/stacks/authentik`      |
| Data        | `/opt/stacks/authentik/data`           |
| Secrets     | `/opt/stacks/authentik/.env`           |
| Database    | Own Postgres inside the stack          |

## Ports

| Host port | Container        | Container port | Protocol | Service        | Exposure |
|-----------|------------------|----------------|----------|----------------|----------|
| 8083      | authentik-server | 9000           | tcp      | Web UI and API | Local    |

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

Secrets are generated on the first deploy and kept in `.env`.

## Blueprints

| File                      | Creates                                                       |
|---------------------------|---------------------------------------------------------------|
| `blueprints/netbird.yaml` | OAuth2 provider and application `netbird` for the Netbird login |

The Netbird provider uses client ID `netbird`, the secret from `NETBIRD_OIDC_CLIENT_SECRET` and the redirect URL `https://<NETBIRD_DOMAIN>/oauth2/callback`. See [netbird](netbird.md) for the Netbird side.

Blueprints are applied when the worker starts and again every hour. On the very first start the Netbird blueprint can fail because the default flows do not exist yet. Check it under Customization, Blueprints in the admin UI and apply it again there.

## Memory

oracle has 951 MiB of memory and the OS uses about 350 MiB. The stack has no memory limits, with limits upgrade migrations were pushed into swap and took far too long. Instead it is tuned to use less memory:

| Setting | Container | Effect |
|---------|-----------|--------|
| `AUTHENTIK_WEB__WORKERS=1` | server | One web worker. With the default of two, both start from swap, take longer than the gunicorn timeout and are killed in a loop |
| `AUTHENTIK_WORKER__THREADS=1` | worker | One task thread |
| `AUTHENTIK_OUTPOSTS__DISABLE_EMBEDDED_OUTPOST=true` | server, worker | No embedded outpost. It is only needed for proxy, LDAP and RADIUS providers. Remove the setting to use them |
| `AUTHENTIK_EVENTS__CONTEXT_PROCESSORS__GEOIP` and `__ASN` set to a missing file | server, worker | GeoIP databases are not loaded, events have no location |
| `AUTHENTIK_LOG_LEVEL=warning` | server, worker | Less logging |
| `shared_buffers=32MB`, `max_connections=30`, `work_mem=2MB` | postgres | Caps the memory Postgres can use |

oracle also has `ZRAM_SIZE_MB=512`, compressed swap in memory that is used before the swap file, see [scripts](../scripts.md).

NPM and Netbird together use under 60 MB when idle. Dockge is only started when needed, see [dockge](dockge.md#dockge-on-oracle).

Authentik recommends 2 GB of memory. Here it runs partly from the 2 GB swap file, so the first start, upgrades and logins are slow. Check usage with `docker stats` and `free -m`. Without limits, a memory spike in Authentik can push NPM and Netbird into swap or trigger the kernel OOM killer.

## NPM proxy host

Create a proxy host for `AUTHENTIK_DOMAIN` with SSL, HTTP/2 and websockets enabled. Paste `/opt/stacks/npm/proxy-hosts/authentik.conf` in the Advanced tab, see [npm](npm.md). It raises the proxy timeout to 180 seconds, so slow pages load instead of returning 504. Paste it again when the file changes.

| Location | Forward to        | Scheme |
|----------|-------------------|--------|
| `/`      | 172.17.0.1:8083   | http   |

## Setup

1. Point a DNS A record for `AUTHENTIK_DOMAIN` to the oracle public IP
2. Check `AUTHENTIK_DOMAIN` in `servers/oracle/server.env` (`auth.autonomousrobotics.club`)
3. Run `install.sh` or `update.sh` on oracle
4. Add the NPM proxy host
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

- Authentik keeps its own Postgres on oracle, so logins do not depend on the VPN or the database on ugreen
- Changing `AUTHENTIK_POSTGRESQL__PASSWORD` in `.env` does not change the role password in an existing database
- Authentik is pinned to a version, the `latest` tag is frozen at 2025.2 and must not be used. To upgrade, read the release notes, change `AUTHENTIK_TAG` in `/opt/stacks/authentik/.env` and run `update.sh`
- Keep port 8083 closed in the security list, all traffic goes through NPM
