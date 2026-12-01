# coder

Coder, self hosted development workspaces that run as Docker containers on asrc.

| Item        | Value                                              |
|-------------|----------------------------------------------------|
| Server      | asrc                                               |
| Image       | ghcr.io/coder/coder:latest                         |
| Container   | coder                                              |
| Source      | `servers/asrc/stacks/coder`                        |
| Secrets     | `/opt/stacks/coder/.env`                           |
| Database    | `coder` in the central [database](database.md) on ugreen, `DATABASE_HOST`:5432 over the VPN |
| Address     | `http://coder.robotics.lab`, VPN only               |

## Ports

| Host port                  | Container | Container port | Protocol | Service        | Exposure |
|----------------------------|-----------|----------------|----------|----------------|----------|
| `CODER_BIND_ADDRESS`:8005  | coder     | 3000           | tcp      | Web UI and API | VPN      |

## Volumes

| Host                 | Container            | Purpose                                  |
|----------------------|----------------------|------------------------------------------|
| /var/run/docker.sock | /var/run/docker.sock | Creates workspace containers on asrc     |

`group_add: 984` gives Coder access to the Docker socket. 984 is the `docker` group ID on asrc, check it with `getent group docker` if asrc is reinstalled.

## Environment

| Variable             | Description                                  |
|----------------------|----------------------------------------------|
| CODER_DB_PASSWORD    | Same value as `CODER_DB_PASSWORD` in `/volume1/docker/stacks/database/.env` on ugreen |
| GITHUB_CLIENT_ID, GITHUB_CLIENT_SECRET | GitHub OAuth app for external auth, not for logins |
| CODER_OIDC_CLIENT_ID, CODER_OIDC_CLIENT_SECRET | OAuth client of the `coder` application in Authentik |

Logins go through Authentik only. GitHub is set up as external auth: each user links a GitHub account to their Coder account under Account, External Authentication, and workspaces use it for git. The GitHub OAuth app needs the callback URL `http://coder.robotics.lab/external-auth/github/callback`.

## Login with Authentik

In Authentik create an application with slug `coder` and an OAuth2/OpenID provider:

| Field        | Value                                                     |
|--------------|-----------------------------------------------------------|
| Client type  | Confidential                                              |
| Redirect URI | Strict, `http://coder.robotics.lab/api/v2/users/oidc/callback` |
| Grant types  | Authorization Code, Refresh token                         |
| Signing key  | `authentik Self-signed Certificate`                       |
| Scopes       | `openid`, `profile` and a mapping that sends `email_verified: true` |

Put the client ID and secret in `CODER_OIDC_CLIENT_ID` and `CODER_OIDC_CLIENT_SECRET`. Coder rejects emails that are not marked as verified.

## Access

1. In the Netbird dashboard add an A record `coder` in the `robotics.lab` zone that points to the oracle Netbird IP
2. In NPM on oracle add a proxy host `coder.robotics.lab` to `100.82.81.157:8005`, scheme `http`, websockets on, access list `vpn-only`

Workspaces connect back to Coder through `CODER_ACCESS_URL`, so they need to resolve `coder.robotics.lab`.

## Notes

- The image uses the `latest` tag and updates on every `update.sh`
- The Docker socket gives Coder full control of Docker on asrc
