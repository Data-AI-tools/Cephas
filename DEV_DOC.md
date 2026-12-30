# Developer documentation

The technical details of Cephas. To install it and open a tool, see the [README](README.md).

## What it sets up

Cephas runs everything in containers, under Alpine: the tool you choose, its local model and the datasets, behind a single address. Maria, Joseph, Paul, John, Matthew and Judas do not need Cephas: `hsy run`, in their own repositories, still opens them directly.

The first `make maria`, `make joseph`, `make paul`, `make john`, `make matthew` or `make judas` downloads and builds Hesychia and the tool. Qwen3 4B is then downloaded too (2.5 GB). A download that stops goes on where it was.

## All the commands

| Command | What it does |
| --- | --- |
| `make` | Lists the commands |
| `make maria` | Opens Maria, in place of the tool that was running |
| `make joseph` | Opens Joseph, in place of the tool that was running |
| `make paul` | Opens Paul, in place of the tool that was running |
| `make john` | Opens John, in place of the tool that was running |
| `make matthew` | Opens Matthew, in place of the tool that was running |
| `make judas` | Opens Judas, in place of the tool that was running |
| `make stop` | Stops everything; your data and the model stay |
| `make update` | Downloads and builds the latest Hesychia, Maria, Joseph, Paul, John, Matthew and Judas |
| `make status` | Shows what is running, and whether the model is ready |
| `make logs` | Follows the messages, such as the download of the model |
| `make backup` | Saves the data of the six tools in one file, in `backups/` |
| `make restore FROM=backups/name.tar` | Puts a backup back |
| `make check` | Tests the program that holds the model, for people who change it |

One tool runs at a time. What each one saved stays when you change.

`make restore` first saves what is there. A dataset that has changed since the backup goes back to what it was; one added since stays. A backup also holds the keys you gave Joseph, not encrypted: keep it for yourself.

`make update` does not update Cephas itself: `git pull` does.

## Settings and special cases

- **Memory.** On a Mac, give Docker 4 GB (Settings, Resources).
- **Speed.** On a Mac, Docker cannot use the graphics chip. `hsy run`, without Docker, can.
- **Closing the page.** The tool stops a few seconds after its last tab closes, then its container starts again by itself. The model stays loaded until `make stop`.
- **The days in Matthew and Judas.** Containers count in universal time: near midnight, a note or a review can carry the day before or after yours.
- **Another port.** `make maria PORT=9000`, or `export PORT=9000` for all the commands of a terminal.
- **Another version.** `HESYCHIA_REF`, `MARIA_REF`, `JOSEPH_REF`, `PAUL_REF`, `JOHN_REF`, `MATTHEW_REF` and `JUDAS_REF` take a branch, a tag or a commit: `make update MARIA_REF=my-branch`.
- **Signing in to a service, in Joseph.** The return address to register is `http://127.0.0.1:8080/signed-in`: open Joseph with `127.0.0.1`, not `localhost`.
- **A service on your own computer, in Joseph.** From a container, `127.0.0.1` is the container itself: use `host.docker.internal`.
- **Data saved without Docker.** To bring what Maria saved in `~/.maria`, run this, then `make maria`. For Joseph, Paul, John, Matthew or Judas, replace `maria` with `joseph`, `paul`, `john`, `matthew` or `judas` in both places.

  ```sh
  COPYFILE_DISABLE=1 tar -C ~/.maria --exclude ./model -cf - . | docker compose run --rm --no-deps -T data tar -C /datasets/maria -xf -
  ```

- **Deleting everything.** `docker compose down -v` deletes the containers, **the datasets and the model**.

## How it is made

| Container | What it does |
| --- | --- |
| `maria`, `joseph`, `paul`, `john`, `matthew` or `judas` | The tool you chose, built from its sources with Hesychia |
| `ai` | Holds Qwen3 4B and answers the tool; it stays loaded when you change tool |
| `data` | Holds the data of the six tools; each tool only sees its own |
| `nginx` | The single door, on this computer only |

- `Makefile` gives the commands, and `compose.yaml` describes the containers.
- `Dockerfile` builds Hesychia from its sources on Alpine, then each program. What runs only holds Alpine, one program and, for Joseph, OpenSSL and zlib.
- `nginx/` holds the settings of the door, and the page shown while a tool starts.
- `ai/` is a small Hesychia program that holds the model. `ai/start.sh` runs it with mimalloc: with the memory allocator of Alpine, the same text took 19 seconds instead of 7. It is told what to sort and answers with one word among a few or, for Paul, John, Matthew and Judas, writes a short text. Each request starts afresh from the instructions of the tool that asks, kept apart for each, so nothing passes from one tool to another.

Two variables of each tool make this possible, and change nothing when they are absent: `MARIA_AI`, `JOSEPH_AI`, `PAUL_AI`, `JOHN_AI`, `MATTHEW_AI` or `JUDAS_AI`, the address of the model, and `MARIA_LISTEN`, `JOSEPH_LISTEN`, `PAUL_LISTEN`, `JOHN_LISTEN`, `MATTHEW_LISTEN` or `JUDAS_LISTEN`, the address to listen on. The tools still refuse any page that does not come from this computer.

`make check` has Maria, then Paul, use the `ai` program and checks them all for memory leaks. It needs `hsy`, a C compiler, valgrind, python3 and a copy of the repositories of Maria and Paul next to this one, or elsewhere with `MARIA=its-folder` and `PAUL=its-folder`. John, Matthew and Judas write through the same path as Paul. `ai/src/sorting/wording.hsy` and part of `sorting.hsy` also exist in the six tools, and `ai/src/writing/writing.hsy` in Paul, John, Matthew and Judas: change them together.
