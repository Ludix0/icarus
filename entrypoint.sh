#!/bin/bash

# Ajustement de l'utilisateur steam
USER_ID=${PUID:-1000}
GROUP_ID=${PGID:-1000}

groupmod -g $GROUP_ID steam
usermod -u $USER_ID -g $GROUP_ID steam
chown -R steam:steam /home/steam

# Mise à jour Icarus (SteamCMD)
if [ "$UPDATE_ON_START" = "true" ] || [ ! -f "/home/steam/server_data/Icarus/Binaries/Win64/IcarusServer-Win64-Shipping.exe" ]; then
    echo "--- Mise à jour Icarus (SteamCMD) ---"
    gosu steam /home/steam/steamcmd/steamcmd.sh \
        +@sSteamCmdForcePlatformType windows \
        +force_install_dir /home/steam/server_data \
        +login anonymous \
        +app_update 2089300 validate +quit
fi

# Configuration du fichier .ini
CONF_DIR="/home/steam/server_data/Saved/Config/WindowsServer"
gosu steam mkdir -p "$CONF_DIR"

gosu steam cat > "$CONF_DIR/ServerSettings.ini" <<EOL
[/Script/Icarus.DedicatedServerSettings]
SessionName="$SESSIONNAME"
JoinPassword="$JOINPASSWORD"
MaxPlayers=$MAXPLAYERS
ShutdownIfNotJoinedFor=$SHUTDOWNIFNOTJOINEDFOR
ShutdownIfEmptyFor=$SHUTDOWNIFEMPTYFOR
AdminPassword="$ADMINPASSWORD"
LoadProspect="$LOADPROSPECT"
CreateProspect="$CREATEPROSPECT"
ResumeProspect=$RESUMEPROSPECT
LastProspectName="$LASTPROSPECTNAME"
AllowNonAdminsToLaunchProspects=$ALLOWNONADMINSTOLAUNCHPROSPECTS
AllowNonAdminsToDeleteProspects=$ALLOWNONADMINSTODELETEPROSPECTS
FiberFoliageRespawn=$FIBERFOLIAGERESPAWN
LargeStonesRespawn=$LARGESTONESRESPAWN
EOL

echo portGame=$GAME_PORT - portQuery=$QUERY_PORT jeux1=$jeux1 query=$steamQuery

# Lancement
echo "--- Démarrage du serveur Icarus (Debian Stable) ---"
cd /home/steam/server_data
gosu steam xvfb-run --auto-servernum --server-args='-screen 0 640x480x24:32' \
wine /home/steam/server_data/Icarus/Binaries/Win64/IcarusServer-Win64-Shipping.exe \
-Log -PORT=17777 -QueryPort=27015 -UserDir="/home/steam/server_data" -SteamServerName="${SESSIONNAME}"
