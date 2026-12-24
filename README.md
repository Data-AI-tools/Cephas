# Cephas

The entry door for [Maria](https://github.com/My-sidequests/Maria), [Joseph](https://github.com/My-sidequests/Joseph) and the whole suite.

- **Maria** draws conclusions from your data.
- **Joseph** cleans your data and adds to it.

Cephas installs the one you choose on your computer, with its AI model and everything else it needs.

## Install

1. Install [Docker Desktop](https://www.docker.com/products/docker-desktop/) and open it. On a Mac, give it 4 GB of memory (Settings, Resources).
2. Check that you have `git` and `make`. On a Mac, `xcode-select --install` gives both.
3. Download Cephas:

   ```sh
   git clone https://github.com/My-sidequests/Cephas.git
   cd Cephas
   ```

4. Open the tool you want:

   ```sh
   make maria       # or: make joseph
   ```

The page opens at http://127.0.0.1:8080/. The first time takes a few minutes, then the AI model downloads (2.5 GB). The page works meanwhile, and its question field opens when the model is ready.

The repositories are private, so your GitHub account needs access to them. If Cephas cannot find your account, it tells you what to do.

## Everyday use

| Command | What it does |
| --- | --- |
| `make maria` | Opens Maria |
| `make joseph` | Opens Joseph |
| `make stop` | Stops everything; your data stays |
| `make update` | Gets the latest Maria and Joseph |
| `make backup` | Saves your data in one file, in `backups/` |

One tool runs at a time, and each keeps its own data when you change. A backup also holds the keys you gave Joseph, not encrypted: keep it for yourself.

## Going further

[DEV_DOC.md](DEV_DOC.md) has all the commands, the settings, and how Cephas is made.
