FROM ubuntu:22.04

RUN apt-get update && \
            apt-get install -y --no-install-recommends fortune-mod fortunes-min cowsay netcat-openbsd && \
    rm -rf /var/lib/apt/lists/*

ENV PATH="/usr/games:${PATH}"

# wisecow.sh creates a named pipe ("response") in its working dir,
# so the non-root user must own the directory.
RUN useradd -r -u 10001 wisecow && mkdir /app && chown wisecow /app
WORKDIR /app
COPY --chown=wisecow wisecow.sh .
RUN chmod +x wisecow.sh
USER 10001

EXPOSE 4499
CMD ["./wisecow.sh"]
