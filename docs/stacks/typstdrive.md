# typstdrive

TypstDrive, a shared editor for Typst documents.

| Item        | Value                                              |
|-------------|----------------------------------------------------|
| Server      | asrc                                               |
| Image       | ghcr.io/sirblobby/typstdrive:latest                |
| Container   | typstdrive                                         |
| Source      | `servers/asrc/stacks/typstdrive`                   |
| Database    | `typstdrive` in the central [database](database.md) on ugreen |
| Files       | Bucket `typstdrive` in [RustFS](rustfs.md) on ugreen |
| Cache       | `/opt/stacks/typstdrive/data` (git, preview and LaTeX caches) |
| Secrets     | `/opt/stacks/typstdrive/.env`                      |
| Address     | `https://typst.autonomousrobotics.club`, through NPM on oracle |

## Ports

| Host port                       | Container  | Container port | Protocol | Service | Exposure |
|---------------------------------|------------|----------------|----------|---------|----------|
| `TYPSTDRIVE_BIND_ADDRESS`:3000  | typstdrive | 3000           | tcp      | Web UI  | VPN      |

## Environment

| Variable           | Where                     | Description                                          |
|--------------------|---------------------------|------------------------------------------------------|
| TYPSTDRIVE_DOMAIN  | `servers/asrc/server.env` | Public domain, used for `PUBLIC_URL`                 |
| COOKIE_SECRET      | `.env`                    | 128 hex characters, keeps sign-ins across restarts and encrypts saved Zotero keys, Git tokens and 2FA secrets. Generated on the first deploy, never change it |
| OIDC_AUTHENTIK_CLIENT_ID, OIDC_AUTHENTIK_CLIENT_SECRET | `.env` | OAuth client of the `typstdrive` application in Authentik |
| TYPSTDRIVE_DB_PASSWORD | `.env` | Same value as `TYPSTDRIVE_DB_PASSWORD` in `/volume1/docker/stacks/database/.env` on ugreen |
| S3_ACCESS_KEY_ID, S3_SECRET_ACCESS_KEY | `.env` | RustFS access key for the `typstdrive` bucket, created in the RustFS console |
| SMTP_PROVIDER, SMTP_USERNAME, SMTP_PASSWORD, SMTP_FROM | `.env` | Email, `google` with a Gmail address and app password |

`compose.yaml` also sets `TRUST_PROXY_HEADERS=true`, so TypstDrive sees visitor addresses from NPM, and the Authentik provider (`OIDC_PROVIDERS=authentik`, issuer, `OIDC_AUTHENTIK_TRUST_EMAIL=true`).

The whole `.env` is passed to the container, so email and sign-in provider secrets from the TypstDrive `example.env` can be added to `/opt/stacks/typstdrive/.env`. They are kept on update.

## Setup

1. Point a DNS A record for `typst.autonomousrobotics.club` to the oracle public IP
2. In NPM on oracle add a proxy host `typst.autonomousrobotics.club` to `100.82.81.157:3000`, scheme `http`, with websockets, Block Common Exploits, SSL, Force SSL and HTTP/2. Paste `/opt/stacks/npm/proxy-hosts/typstdrive.conf` in the Advanced tab, it allows 100 MB uploads and keeps live editing connections open for an hour
3. Run `update.sh` on asrc
4. Open `https://typst.autonomousrobotics.club` and create the administrator account on the setup page right away

## Login with Authentik

In Authentik create an application with slug `typstdrive` and an OAuth2/OpenID provider:

| Field        | Value                                                                    |
|--------------|--------------------------------------------------------------------------|
| Client type  | Confidential                                                             |
| Redirect URI | Strict, `https://typst.autonomousrobotics.club/api/auth/sso/authentik/callback` |
| Grant types  | Authorization Code, Refresh token                                        |
| Signing key  | `authentik Self-signed Certificate`                                      |
| Scopes       | `openid`, `email`, `profile`                                             |

Put the client ID and secret in `/opt/stacks/typstdrive/.env`. In TypstDrive, Site Settings, Security, Authentication shows the exact callback URL and has the "Create accounts on first sign-in" switch.

## Backups

Documents and accounts live in the `typstdrive` database and bucket on ugreen, back them up with the rest of ugreen. On asrc only `.env` matters, keep `COOKIE_SECRET`. The database is upgraded automatically when the image updates.
