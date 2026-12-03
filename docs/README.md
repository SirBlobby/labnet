# Lab Net Docs

## Overview

| Doc                                | Contents                                        |
|------------------------------------|-------------------------------------------------|
| [Ports](ports.md)                  | Port map for every server and stack             |
| [Network](network.md)              | How traffic flows between servers and the VPN   |
| [Scripts](scripts.md)              | install.sh, update.sh, server.env, templates    |
| [GPU](gpu.md)                      | NVIDIA setup on ARC and ASRC                    |
| [Extending](extending.md)          | Adding servers, stacks and databases            |
| [VPN access](vpn-access.md)        | Bind addresses, VPN only services, access control |
| [Minecraft](minecraft.md)          | Public Minecraft servers through the VPN        |

## Domains

| Domain                            | Service   | Server |
|-----------------------------------|-----------|--------|
| `netbird.autonomousrobotics.club` | Netbird   | oracle |
| `auth.autonomousrobotics.club`    | Authentik | asrc, through NPM on oracle |
| `tasks.autonomousrobotics.club`   | Kaneo     | asrc, through NPM on oracle |
| `typst.autonomousrobotics.club`   | TypstDrive | asrc, through NPM on oracle |
| `git.autonomousrobotics.club`     | Forgejo   | ugreen, through NPM on oracle |
| `bucket.autonomousrobotics.club`  | RustFS S3 API | ugreen, through NPM on oracle |

## Servers

| Server                          | Host                     | Stacks               |
|---------------------------------|--------------------------|----------------------|
| [oracle](servers/oracle.md)     | Oracle Cloud (Ubuntu 26) | npm, netbird, dockge, glance, beszel, beszel-agent |
| [arc](servers/arc.md)           | ARC Server (Ubuntu 26)   | dockge, beszel-agent |
| [asrc](servers/asrc.md)         | ASRC (Ubuntu 24)         | authentik, kaneo, coder, typstdrive, astroswarm-worker, beszel-agent, dockge |
| [ugreen](servers/ugreen.md)     | UGREEN NAS (UGOS)        | database, rustfs, immich, forgejo, beszel-agent, dockge |

## Stacks

| Stack                              | Servers                  | Purpose                              |
|------------------------------------|--------------------------|--------------------------------------|
| [dockge](stacks/dockge.md)         | all                      | Web UI for managing compose stacks   |
| [netbird](stacks/netbird.md)       | oracle                   | VPN management, signal, relay, STUN  |
| [npm](stacks/npm.md)               | oracle                   | Reverse proxy and SSL certificates   |
| [authentik](stacks/authentik.md)   | asrc                     | Identity provider and single sign-on |
| [glance](stacks/glance.md)         | oracle                   | Dashboard with service status and links |
| [database](stacks/database.md)     | ugreen                   | Central Postgres, Valkey and MongoDB |
| [rustfs](stacks/rustfs.md)         | ugreen                   | S3 compatible object storage         |
| [immich](stacks/immich.md)         | ugreen                   | Photo and video library              |
| [kaneo](stacks/kaneo.md)           | asrc                     | Project and task board               |
| [coder](stacks/coder.md)           | asrc                     | Development workspaces               |
| [typstdrive](stacks/typstdrive.md) | asrc                     | Shared Typst document editor         |
| [astroswarm-worker](stacks/astroswarm-worker.md) | asrc            | AstroSwarm evaluation worker         |
| [forgejo](stacks/forgejo.md)       | ugreen                   | Git hosting                          |
| [beszel](stacks/beszel.md)         | hub on oracle, agent on all | Server and container monitoring   |
