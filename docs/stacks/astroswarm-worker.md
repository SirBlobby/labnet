# astroswarm-worker

AstroSwarm evaluation worker. Polls an AstroSwarm server hosted elsewhere for jobs and runs them on asrc.

| Item        | Value                                              |
|-------------|----------------------------------------------------|
| Server      | asrc                                               |
| Image       | ghcr.io/sirblobby/astro-swarm-web-worker:latest    |
| Container   | astroswarm-worker                                  |
| Source      | `servers/asrc/stacks/astroswarm-worker`            |
| Data        | `/opt/stacks/astroswarm-worker/data` (worker id)   |
| Secrets     | `/opt/stacks/astroswarm-worker/.env`               |

No ports are published, the worker only makes outgoing connections to the server.

## Environment

| Variable           | Description                                          |
|--------------------|------------------------------------------------------|
| WORKER_SERVER_URL  | Public URL of the AstroSwarm server, required        |
| API_SECRET_KEY     | `API_SECRET_KEY` of the AstroSwarm server, required  |
| WORKER_NAME        | Name shown on the server, defaults to `asrc`         |
| JOB_SLOTS          | Evaluations run at once, defaults to 4, or usable cores / `CORES_PER_JOB` when set |
| CORES_PER_JOB      | Cores given to each evaluation                       |
| WORKER_CORES       | Cores shared by all running evaluations, defaults to the container limit |
| SIM_WORKERS        | Parallel matches inside one evaluation, defaults to `WORKER_CORES` |
| UPLOAD_CHUNK_KB    | Replay upload chunk size, keep it under the proxy body limit of the server |
| EVAL_SWEEP_SPAWN   | Must match the server, `fixed` or `varied`           |
| EVAL_TIMEOUT_SECONDS | Time limit of one evaluation                       |

All variables are in `.env`.

## Setup

1. Run `update.sh` on asrc, it creates `/opt/stacks/astroswarm-worker/.env`
2. Set `WORKER_SERVER_URL` and `API_SECRET_KEY` in that file
3. Run `update.sh` on asrc again

The image is pulled on every start, so `update.sh` always runs the latest worker. The worker id is kept in `data`, delete the folder to register as a new worker.
