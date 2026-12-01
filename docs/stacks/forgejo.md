# forgejo

Forgejo, Git hosting with issues, pull requests and Git LFS.

| Item         | Value                                              |
|--------------|----------------------------------------------------|
| Server       | ugreen                                             |
| Image        | codeberg.org/forgejo/forgejo:15 (long term support) |
| Container    | forgejo                                            |
| Source       | `servers/ugreen/stacks/forgejo`                    |
| Repositories | `/volume1/docker/stacks/forgejo/data`              |
| Database     | `forgejo` in the central [database](database.md), over `core-data` |
| Files        | Bucket `forgejo` in [RustFS](rustfs.md): LFS objects, attachments, avatars, packages |
| Secrets      | `/volume1/docker/stacks/forgejo/.env`              |
| Address      | `https://git.autonomousrobotics.club`, through NPM on oracle |
| Git SSH      | `ssh://git@100.82.4.126:2222/<owner>/<repo>.git`, VPN only |

## Ports

| Host port                     | Container | Container port | Protocol | Service | Exposure |
|-------------------------------|-----------|----------------|----------|---------|----------|
| `FORGEJO_BIND_ADDRESS`:3001   | forgejo   | 3000           | tcp      | Web UI  | VPN      |
| `FORGEJO_BIND_ADDRESS`:2222   | forgejo   | 22             | tcp      | Git SSH | VPN      |

## Environment

| Variable               | Where                       | Description                                  |
|------------------------|-----------------------------|----------------------------------------------|
| FORGEJO_DOMAIN         | `servers/ugreen/server.env` | Public domain, used for `ROOT_URL`           |
| FORGEJO_BIND_ADDRESS   | `servers/ugreen/server.env` | Netbird IP of ugreen, also the SSH address shown in clone URLs and the RustFS address |
| FORGEJO_SECRET_KEY, FORGEJO_INTERNAL_TOKEN | `.env` | Generated on the first deploy, never change them |
| FORGEJO_DB_PASSWORD    | `.env`                      | Same value as `FORGEJO_DB_PASSWORD` in `/volume1/docker/stacks/database/.env` |
| S3_ACCESS_KEY_ID, S3_SECRET_ACCESS_KEY | `.env`      | RustFS access key for the `forgejo` bucket   |
| AUTHENTIK_CLIENT_ID, AUTHENTIK_CLIENT_SECRET | `.env` | OAuth client of the `forgejo` application in Authentik |
| SMTP_ENABLED, SMTP_USERNAME, SMTP_PASSWORD, SMTP_FROM | `.env` | Email through Gmail, set `SMTP_ENABLED=true` with a Gmail address and app password |

Registration is only possible through Authentik, accounts are created on the first sign-in. Forgejo Actions is off until runners are added.

## Setup

1. Add `forgejo` to `RUSTFS_BUCKETS` in `/volume1/docker/stacks/rustfs/.env` and create a RustFS access key for the bucket
2. Run `update.sh` on ugreen, it adds `FORGEJO_DB_PASSWORD` to the database `.env` and creates the database
3. Copy `FORGEJO_DB_PASSWORD` and the RustFS key into `/volume1/docker/stacks/forgejo/.env`, then run `update.sh` again
4. Create the administrator account: `sudo docker exec -u git forgejo forgejo admin user create --admin --username <name> --email <email> --random-password`
5. Point a DNS A record for `git.autonomousrobotics.club` to the oracle public IP
6. In NPM on oracle add a proxy host `git.autonomousrobotics.club` to `100.82.4.126:3001`, scheme `http`, with websockets, Block Common Exploits, SSL, Force SSL and HTTP/2. Paste `/opt/stacks/npm/proxy-hosts/forgejo.conf` in the Advanced tab, it removes the upload limit for large pushes

## Login with Authentik

In Authentik create an application with slug `forgejo` and an OAuth2/OpenID provider:

| Field        | Value                                                                    |
|--------------|--------------------------------------------------------------------------|
| Client type  | Confidential                                                             |
| Redirect URI | Strict, `https://git.autonomousrobotics.club/user/oauth2/authentik/callback` |
| Grant types  | Authorization Code, Refresh token                                        |
| Signing key  | `authentik Self-signed Certificate`                                      |
| Scopes       | `openid`, `email`, `profile`                                             |

Put the client ID and secret in `/volume1/docker/stacks/forgejo/.env` and run `update.sh`. `hooks/after-deploy.sh` adds the `authentik` login source, or updates it when the keys change. The Forgejo username is the Authentik username, existing accounts with the same email are linked.

## Backups

Repositories live in `/volume1/docker/stacks/forgejo/data`, the rest is in the `forgejo` database and bucket. Keep `.env`, the secret key encrypts stored tokens and 2FA secrets.
