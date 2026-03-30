FROM debian:bookworm-slim

# Éviter les questions interactives
ENV DEBIAN_FRONTEND=noninteractive

# 1. Ajout de l'architecture 32 bits et installation des dépendances
RUN dpkg --add-architecture i386 && \
    apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    software-properties-common \
    gnupg2 \
    xauth \
    curl \
    wget \
    gosu \
    procps \
    xvfb \
    winbind \
    wine \
    wine64 \
    wine32:i386 \
    lib32gcc-s1 \
    && apt-get clean  && rm -rf /var/lib/apt/lists/*

# 2. Installation de SteamCMD manuellement (puisqu'on n'utilise plus l'image cm2network)
RUN mkdir -p /home/steam/steamcmd && cd /home/steam/steamcmd && \
    curl -sqL "https://steamcdn-a.akamaihd.net/client/installer/steamcmd_linux.tar.gz" | tar zxvf -

# 3. Création de l'utilisateur et des dossiers
RUN useradd -m steam && \
    mkdir -p /home/steam/server_data && \
    chown -R steam:steam /home/steam

WORKDIR /home/steam/server_data

# 4. Copie du script de lancement
COPY --chown=steam:steam entrypoint.sh /home/steam/entrypoint.sh
RUN chmod +x /home/steam/entrypoint.sh

ENTRYPOINT ["/home/steam/entrypoint.sh"]
