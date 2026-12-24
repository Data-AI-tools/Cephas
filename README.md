# Cephas

The entry door for [Maria](https://github.com/My-sidequests/Maria), [Joseph](https://github.com/My-sidequests/Joseph) and the whole suite.

Cephas sets up everything they need in containers, under Alpine: the tool you choose, its local model and the datasets, behind a single address. Maria and Joseph do not need Cephas: `hsy run`, in their own repositories, still opens them directly.

## Start

You need [Docker](https://www.docker.com/products/docker-desktop/), open, and `make`. On a Mac, `xcode-select --install` gives `make` if you do not have it.

```sh
make maria       # or: make joseph
```

The page opens at http://127.0.0.1:8080/. The first time, Hesychia and the tool are downloaded and built, which takes a few minutes. Qwen3 4B is then downloaded too (2.5 GB): the page works meanwhile, and its question field opens when the model is ready. A download that stops goes on where it was.

The repositories of Maria and Joseph are private. Cephas reads them with the GitHub account already set up on your computer, from `gh` or from git, and tells you what to do if it finds none. The token is only used to download, and is not kept in the images.

## Commands

| Command | What it does |
| --- | --- |
| `make` | Lists the commands |
| `make maria` | Opens Maria, in place of Joseph if he was running |
| `make joseph` | Opens Joseph, in place of Maria if she was running |
| `make stop` | Stops everything; your data and the model stay |
| `make update` | Downloads and builds the latest Hesychia, Maria and Joseph |
| `make status` | Shows what is running, and whether the model is ready |
| `make logs` | Follows the messages, such as the download of the model |
| `make backup` | Saves the datasets of both tools in one file, in `backups/` |
| `make restore FROM=backups/name.tar` | Puts a backup back |
| `make check` | Tests the program that holds the model, for people who change it |

One tool runs at a time. What each one saved stays when you change.

`make restore` first saves what is there. A dataset that has changed since the backup goes back to what it was; one added since stays. A backup also holds the keys you gave Joseph, not encrypted: keep it for yourself.

`make update` does not update Cephas itself: `git pull` does.

## Good to know

- **Memory.** On a Mac, give Docker 4 GB (Settings, Resources).
- **Speed.** On a Mac, Docker cannot use the graphics chip. `hsy run`, without Docker, can.
- **Closing the page.** The tool stops a few seconds after its last tab closes, then its container starts again by itself. The model stays loaded until `make stop`.
- **Another port.** `make maria PORT=9000`, or `export PORT=9000` for all the commands of a terminal.
- **Another version.** `HESYCHIA_REF`, `MARIA_REF` and `JOSEPH_REF` take a branch, a tag or a commit: `make update MARIA_REF=my-branch`.
- **Signing in to a service, in Joseph.** The return address to register is `http://127.0.0.1:8080/signed-in`: open Joseph with `127.0.0.1`, not `localhost`.
- **A service on your own computer, in Joseph.** From a container, `127.0.0.1` is the container itself: use `host.docker.internal`.
- **Data saved without Docker.** To bring what Maria saved in `~/.maria`, run this, then `make maria`. For Joseph, replace `maria` with `joseph` in both places.

  ```sh
  COPYFILE_DISABLE=1 tar -C ~/.maria --exclude ./model -cf - . | docker compose run --rm --no-deps -T data tar -C /datasets/maria -xf -
  ```

- **Deleting everything.** `docker compose down -v` deletes the containers, **the datasets and the model**.

## How it is made

| Container | What it does |
| --- | --- |
| `maria` or `joseph` | The tool you chose, built from its sources with Hesychia |
| `ai` | Holds Qwen3 4B and answers the tool; it stays loaded when you change tool |
| `data` | Holds the datasets of both tools; each tool only sees its own |
| `nginx` | The single door, on this computer only |

- `Makefile` gives the commands, and `compose.yaml` describes the containers.
- `Dockerfile` builds Hesychia from its sources on Alpine, then each program. What runs only holds Alpine, one program and, for Joseph, OpenSSL.
- `nginx/` holds the settings of the door, and the page shown while a tool starts.
- `ai/` is a small Hesychia program that holds the model. It is told what to sort and answers with one word among a few. Each question starts afresh from the rules of the tool that asks, kept apart for each, so nothing passes from Joseph to Maria.

Two variables of each tool make this possible, and change nothing when they are absent: `MARIA_AI` or `JOSEPH_AI`, the address of the model, and `MARIA_LISTEN` or `JOSEPH_LISTEN`, the address to listen on. The tools still refuse any page that does not come from this computer.

`make check` has Maria use the `ai` program and checks both for memory leaks. It needs `hsy`, valgrind, python3 and a copy of Maria's repository next to this one, or elsewhere with `MARIA=its-folder`. `ai/src/sorting/wording.hsy` and part of `sorting.hsy` also exist in Maria and Joseph: change them together.
