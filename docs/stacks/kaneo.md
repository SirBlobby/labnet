# kaneo

Kaneo project and task board for the lab.

| Item        | Value                                              |
|-------------|----------------------------------------------------|
| Server      | asrc                                               |
| Image       | ghcr.io/usekaneo/kaneo:latest                      |
| Container   | kaneo                                              |
| Source      | `servers/asrc/stacks/kaneo`                        |
| Secrets     | `/opt/stacks/kaneo/.env`                           |
| Database    | `kaneo` in the central [database](database.md) on ugreen, `DATABASE_HOST`:5432 over the VPN |
| Files       | Bucket `kaneo-uploads` at `https://bucket.autonomousrobotics.club` |
| Address     | `https://tasks.autonomousrobotics.club`, through NPM on oracle |

## Ports

| Host port                    | Container | Container port | Protocol | Service | Exposure |
|------------------------------|-----------|----------------|----------|---------|----------|
| `KANEO_BIND_ADDRESS`:5173    | kaneo     | 5173           | tcp      | Web UI and API | VPN |

## NPM proxy host

1. Point a DNS A record for `tasks.autonomousrobotics.club` to the oracle public IP. Remove any old Cloudflare tunnel route for it
2. In NPM on oracle add a proxy host `tasks.autonomousrobotics.club` to `100.82.81.157:5173`, scheme `http`, with websockets, Block Common Exploits, SSL, Force SSL and HTTP/2

## Environment

| Variable                | Description                                          |
|-------------------------|------------------------------------------------------|
| KANEO_DB_PASSWORD       | Same value as `KANEO_DB_PASSWORD` in `/volume1/docker/stacks/database/.env` on ugreen |
| AUTH_SECRET             | Session secret, generated on the first deploy        |
| S3_ACCESS_KEY_ID, S3_SECRET_ACCESS_KEY | Keys for the `kaneo-uploads` bucket   |
| AUTHENTIK_CLIENT_ID, AUTHENTIK_CLIENT_SECRET | OAuth client of the `kaneo` application in Authentik |
| SMTP_USER, SMTP_PASSWORD, SMTP_FROM | Email through Gmail (`smtp.gmail.com:587`), a Gmail address and app password |

Optional settings with defaults in `compose.yaml`: `KANEO_CLIENT_URL`, `S3_ENDPOINT`, `S3_BUCKET`, `S3_REGION`, `AUTHENTIK_DISCOVERY_URL`, the `GITHUB_*` and `SMTP_*` keys and `DISABLE_EMAIL_OTP_SIGN_IN`. Add them to `/opt/stacks/kaneo/.env` to change them.

## Login with Authentik

In Authentik, create an application with slug `kaneo` and an OAuth2/OpenID provider:

| Field        | Value                                                     |
|--------------|-----------------------------------------------------------|
| Client type  | Confidential                                              |
| Redirect URI | Strict, as shown in the Kaneo docs for custom OAuth, under `https://tasks.autonomousrobotics.club` |
| Grant types  | Authorization Code, Refresh token                         |
| Scopes       | openid, email, profile                                    |

Put the client ID and secret in `AUTHENTIK_CLIENT_ID` and `AUTHENTIK_CLIENT_SECRET`.

## Notes

- The image uses the `latest` tag and updates on every `update.sh`
