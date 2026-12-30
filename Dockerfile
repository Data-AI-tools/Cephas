# Maria, Joseph, Paul, John, Matthew, Judas and the program that holds their model, built from their sources and run under Alpine.
# compose.yaml picks one target of this file for each container; the Makefile runs it all.

# --- the tools: a C compiler, OpenSSL and zlib, and Hesychia built from its sources
FROM alpine:3.25 AS hesychia
RUN apk add --no-cache gcc musl-dev openssl-dev zlib-dev
ARG HESYCHIA_REF=main
ADD https://github.com/The-Hesychia-language/Hesychia.git#${HESYCHIA_REF} /hesychia
RUN sh /hesychia/bootstrap/build.sh && mv /hesychia/bootstrap/hsy /usr/local/bin/hsy

# --- the programs
FROM hesychia AS maria-build
ARG MARIA_REF=main
ADD https://github.com/Data-AI-tools/Maria.git#${MARIA_REF} /maria
RUN cd /maria && hsy build

FROM hesychia AS joseph-build
ARG JOSEPH_REF=main
ADD https://github.com/Data-AI-tools/Joseph.git#${JOSEPH_REF} /joseph
RUN cd /joseph && hsy build

FROM hesychia AS paul-build
# Empty: the main branch of his repository, whatever its name.
ARG PAUL_REF=
ADD https://github.com/Data-AI-tools/Paul.git#${PAUL_REF} /paul
RUN cd /paul && hsy build

FROM hesychia AS john-build
ARG JOHN_REF=main
ADD https://github.com/Data-AI-tools/John.git#${JOHN_REF} /john
RUN cd /john && hsy build

FROM hesychia AS matthew-build
ARG MATTHEW_REF=main
ADD https://github.com/Data-AI-tools/Matthew.git#${MATTHEW_REF} /matthew
RUN cd /matthew && hsy build

FROM hesychia AS judas-build
ARG JUDAS_REF=main
ADD https://github.com/Data-AI-tools/Judas.git#${JUDAS_REF} /judas
RUN cd /judas && hsy build

FROM hesychia AS ai-build
COPY ai/hesychia.toml /ai/
COPY ai/src /ai/src
RUN cd /ai && hsy build

# --- what runs: Alpine, one program, and a user without rights
FROM alpine:3.25 AS base
RUN adduser -D -u 1000 keeper && install -d -o keeper -m 700 /data

FROM base AS maria
COPY --from=maria-build /maria/target/release/maria /usr/local/bin/
USER keeper
ENV MARIA_HOME=/data MARIA_LISTEN=0.0.0.0
ENTRYPOINT ["maria", "--no-browser"]

FROM base AS joseph
RUN apk add --no-cache libssl3 zlib ca-certificates
COPY --from=joseph-build /joseph/target/release/joseph /usr/local/bin/
USER keeper
ENV JOSEPH_HOME=/data JOSEPH_LISTEN=0.0.0.0
ENTRYPOINT ["joseph", "--no-browser"]

FROM base AS paul
COPY --from=paul-build /paul/target/release/paul /usr/local/bin/
USER keeper
ENV PAUL_HOME=/data PAUL_LISTEN=0.0.0.0
ENTRYPOINT ["paul", "--no-browser"]

FROM base AS john
COPY --from=john-build /john/target/release/john /usr/local/bin/
USER keeper
ENV JOHN_HOME=/data JOHN_LISTEN=0.0.0.0
ENTRYPOINT ["john", "--no-browser"]

FROM base AS matthew
COPY --from=matthew-build /matthew/target/release/matthew /usr/local/bin/
USER keeper
ENV MATTHEW_HOME=/data MATTHEW_LISTEN=0.0.0.0
ENTRYPOINT ["matthew", "--no-browser"]

FROM base AS judas
COPY --from=judas-build /judas/target/release/judas /usr/local/bin/
USER keeper
ENV JUDAS_HOME=/data JUDAS_LISTEN=0.0.0.0
ENTRYPOINT ["judas", "--no-browser"]

FROM base AS ai
# mimalloc: Alpine's own way of handing out memory makes the model two to three times slower.
RUN apk add --no-cache curl mimalloc3
COPY --from=ai-build /ai/target/release/ai /usr/local/bin/
COPY ai/start.sh /usr/local/bin/start-ai
USER keeper
ENTRYPOINT ["sh", "/usr/local/bin/start-ai"]
HEALTHCHECK --interval=5s --timeout=3s --start-period=10s CMD curl -fs http://127.0.0.1:4949/health

# --- the data of the tools: no program, only the folders, with their owner
FROM base AS data
RUN install -d -o keeper -m 700 /datasets/maria /datasets/joseph /datasets/paul /datasets/john /datasets/matthew /datasets/judas
USER keeper
CMD ["sleep", "infinity"]

FROM nginx:1-alpine AS nginx
COPY nginx/default.conf.template /etc/nginx/templates/
COPY nginx/opening.html /usr/share/nginx/html/
