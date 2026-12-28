# Odoo 19 Docker Installer

Minimal automated Docker deployment for Odoo 19 Community and PostgreSQL on Ubuntu.

## Install

```bash
git clone https://github.com/binesheb/odoo19-installer.git
cd odoo19-installer
sudo ./install.sh
```

The installer:

- Detects the Ubuntu version.
- Warns when the server is not Ubuntu 24.04 LTS, but continues.
- Installs Docker Engine and Docker Compose if needed.
- Creates an isolated PostgreSQL container.
- Creates an Odoo 19 container.
- Creates persistent Docker volumes for PostgreSQL and Odoo data.
- Generates secure PostgreSQL and Odoo master passwords.
- Starts the stack automatically and waits for Compose services to report readiness.
- Saves installation credentials securely in `/root/odoo19-install.txt`.

## Architecture

```text
Ubuntu Server
│
└── Docker
    ├── Odoo 19
    │   └── Port 8069
    │
    └── PostgreSQL 15
```

Odoo and PostgreSQL are isolated from the host operating system. Data is stored in Docker-managed persistent volumes.

## Configuration

Edit `config.env` before installation to change the Odoo version, port, PostgreSQL version, database name, or database user.

The installer creates a local `.env` containing generated credentials. It is excluded from Git. Configuration files are parsed as simple `KEY=value` data; they are not executed as shell scripts. Set `ODOO_PORT` to a canonical decimal port (1–65535, without leading zeroes). Existing `.env` settings and nonempty PostgreSQL password are checked before any Docker installation or service start; invalid configuration is rejected without printing secret values.

## Updating an installed deployment

Use the guarded update script from the cloned repository:

```bash
sudo ./scripts/update.sh
```

The updater is deliberately conservative. It:

- refuses to run when tracked or untracked local changes exist;
- fetches `origin/main` and requires the local history to be fast-forwardable;
- validates the Compose configuration before deployment;
- pulls the configured container images;
- waits for the database and Odoo health checks after the update;
- records the previous Git revision in `.last-update-revision` for operational traceability;
- restores the previous Git revision and attempts to restart the stack if deployment fails.

Do not edit the deployment repository in place before running the updater. Keep configuration and credentials in the generated `.env` and `config/odoo.conf` files, and back up PostgreSQL data before significant Odoo upgrades.

If an update needs to be investigated manually, stop before making further changes and preserve `.last-update-revision` and the Docker/Compose logs for diagnosis.

## Useful commands

Run these from the repository directory:

```bash
docker compose ps
docker compose logs -f odoo
docker compose logs -f db
docker compose restart
docker compose stop
docker compose start
docker compose down
```

To start the stack and wait until Compose reports the services as ready:

```bash
docker compose up -d --wait --wait-timeout 120
```

To remove containers without deleting persistent data:

```bash
docker compose down
```

Do **not** use `docker compose down -v` unless you intentionally want to delete the PostgreSQL and Odoo data volumes.

## Custom addons

Place custom Odoo addons in:

```text
addons/
```

They are mounted into the Odoo container at `/mnt/extra-addons`.

## Installation credentials

After installation:

```text
/root/odoo19-install.txt
```

The file contains the Odoo master password and PostgreSQL credentials and is restricted to root.

## Compatibility

The Docker deployment is not blocked by the Ubuntu version. Ubuntu 24.04 LTS is the recommended production host. Other Ubuntu releases receive a warning and installation continues.

## Official documentation

[Odoo 19 Documentation](https://www.odoo.com/documentation/19.0/)

[Docker Documentation](https://docs.docker.com/)
