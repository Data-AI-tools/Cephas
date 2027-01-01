# Cephas

The entry door for [Maria](https://github.com/Data-AI-tools/Maria), [Joseph](https://github.com/Data-AI-tools/Joseph), [Paul](https://github.com/Data-AI-tools/Paul), [John](https://github.com/Data-AI-tools/John), [Matthew](https://github.com/Data-AI-tools/Matthew), [Judas](https://github.com/Data-AI-tools/Judas) and the whole suite.

- **Maria** draws conclusions from your data.
- **Joseph** cleans your data and adds to it.
- **Paul** takes a concept apart, down to its first principles.
- **John** gives a vision of a possible future, turning what you understand about the world into archetypal figures that will impact it.
- **Matthew** talks with you about your life, and remembers what matters.
- **Judas** helps you set up a project, tells you how realistic it is, and gives you the next step.

Cephas installs the one you choose on your computer, with its AI model and everything else it needs.

## Install

1. Install [Docker Desktop](https://www.docker.com/products/docker-desktop/) and open it. On a Mac, give it 4 GB of memory (Settings, Resources).
2. Check that you have `git` and `make`. On a Mac, `xcode-select --install` gives both.
3. Download Cephas and open Maria:

   ```sh
   git clone https://github.com/Data-AI-tools/Cephas.git && cd Cephas && make
   ```

   For Joseph, end the line with `make joseph`; for Paul, `make paul`; for John, `make john`; for Matthew, `make matthew`; for Judas, `make judas`.

The page opens at http://127.0.0.1:8080/. The first time takes a few minutes, then the AI model downloads (2.5 GB). The page works meanwhile, and its question field opens when the model is ready.

## Everyday use

| Command | What it does |
| --- | --- |
| `make maria` | Opens Maria |
| `make joseph` | Opens Joseph |
| `make paul` | Opens Paul |
| `make john` | Opens John |
| `make matthew` | Opens Matthew |
| `make judas` | Opens Judas |
| `make stop` | Stops everything; your data stays |
| `git pull && make update` | Gets the latest Cephas, Maria, Joseph, Paul, John, Matthew and Judas |
| `make backup` | Saves your data in one file, in `backups/` |

One tool runs at a time, and each keeps its own data when you change. A backup also holds the keys you gave Joseph, not encrypted: keep it for yourself.

## Going further

[DEV_DOC.md](DEV_DOC.md) has all the commands, the settings, and how Cephas is made.
