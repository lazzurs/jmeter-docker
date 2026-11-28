# JMeter Docker

Docker images for running [Apache JMeter](https://jmeter.apache.org/) load tests from the command line.

Images are built and published automatically by [GitHub Actions](.github/workflows/docker.yml) — on pushes to `main`, on `v*.*.*` tags, manually via `workflow_dispatch`, and on a weekly schedule — to two registries:

| Registry | Image |
| --- | --- |
| GitHub Container Registry (GHCR) | `ghcr.io/lazzurs/jmeter` |
| Docker Hub | `docker.io/lazzurs/jmeter` (short form: `lazzurs/jmeter`) |

[![Docker Hub](https://img.shields.io/docker/v/lazzurs/jmeter?label=docker%20hub&logo=docker)](https://hub.docker.com/r/lazzurs/jmeter)
[![GHCR](https://img.shields.io/badge/ghcr.io-lazzurs%2Fjmeter-blue?logo=docker)](https://github.com/lazzurs/jmeter-docker/pkgs/container/jmeter)

## Supported JMeter versions

The build matrix covers the relevant current Apache JMeter releases:

| JMeter version | Why | Tags published |
| --- | --- | --- |
| **5.6.3** | Newest release of the current 5.6.x line (latest upstream release as of 2026) | `5.6.3`, `5.6`, `5`, `latest` |
| **5.5** | Latest release of the previous 5.5 minor line, still relevant for users not yet on 5.6.x | `5.5`, `5` |

For every version in the matrix the images are tagged `<full-version>`, `<major.minor>` and `<major>`; the `latest` tag is only applied to the newest version in the matrix (currently 5.6.3). Older minor lines (5.4.x and below) are end-of-life and are not built.

All images are based on `eclipse-temurin:21-jre` (JMeter 5.5/5.6.x run on Java 8+, with Java 17+ recommended), run as the non-root `jmeter` user, and have `JMETER_HOME` and `PATH` set so `jmeter` is directly invocable. They are built for `linux/amd64` and `linux/arm64`.

## Usage

Run a test plan from the current directory:

```sh
docker run --rm -v $PWD:/work -w /work lazzurs/jmeter:5.6.3 jmeter -t test.jmx
```

The same image from GHCR:

```sh
docker run --rm -v $PWD:/work -w /work ghcr.io/lazzurs/jmeter:5.6.3 jmeter -t test.jmx
```

Non-GUI run, writing results and generating the HTML dashboard report:

```sh
docker run --rm -v $PWD:/work -w /work lazzurs/jmeter:5.6.3 \
  jmeter -n -t test.jmx -l results.jtl -e -o report
```

Pass JMeter properties (`-J...`) or any other `jmeter` flags after the image name:

```sh
docker run --rm -v $PWD:/work -w /work lazzurs/jmeter:5.6 \
  jmeter -n -t test.jmx -Jusers=50 -Jhost=example.com -l results.jtl
```

Check the bundled JMeter version:

```sh
docker run --rm lazzurs/jmeter:5.6.3 jmeter --version
```

Open an interactive shell in the container:

```sh
docker run --rm -it -v $PWD:/work -w /work lazzurs/jmeter:latest bash
```

## Building locally

```sh
# Default (newest supported version)
docker build -t lazzurs/jmeter:5.6.3 .

# Any other version, e.g. 5.5
docker build --build-arg JMETER_VERSION=5.5 -t lazzurs/jmeter:5.5 .
```

The matching `apache-jmeter-$JMETER_VERSION.tgz` release archive is downloaded from
[archive.apache.org](https://archive.apache.org/dist/jmeter/binaries/), verified against the
published SHA-512 checksum, and unpacked into `/opt/apache-jmeter-$JMETER_VERSION`.

## Publishing

The [`docker` workflow](.github/workflows/docker.yml) builds each matrix version and pushes to both registries:

- `ghcr.io/lazzurs/jmeter` — authenticated with the built-in `GITHUB_TOKEN` (the workflow requests `packages: write`)
- `docker.io/lazzurs/jmeter` — authenticated with the repository secrets **`DOCKERHUB_USERNAME`** and **`DOCKERHUB_TOKEN`** (a Docker Hub personal access token), which must be added under *Settings → Secrets and variables → Actions* in this repository

[Dependabot](.github/dependabot.yml) opens weekly pull requests to keep the GitHub Actions and the Docker base image up to date.
