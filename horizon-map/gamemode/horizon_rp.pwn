// HORIZON RP - Gamemode (map + base commands)
#include <a_samp>
#include <streamer>
#include "horizon_map.inc"
#include "horizon_zones.inc"

main()
{
    print("----------------------------------");
    print(" Horizon RP Gamemode loading");
    print("----------------------------------");
}

public OnGameModeInit()
{
    SetGameModeText("Horizon RP");
    UsePlayerPedAnims();
    EnableStuntBonusForAll(0);
    print("----------------------------------");
    print(" HORIZON RP - LOS SANTOS NEXT GENERATION WORLD");
    print(" Loading Horizon world map...");
    print("----------------------------------");
    Horizon_BuildMap();
    Horizon_CreateZones();
    SetWeather(2);
    SetWorldTime(19);
    AddPlayerClass(0, 1850.0, -1350.0, 18.0, 0.0, 0, 0, 0, 0, 0, 0);
    AddPlayerClass(105, 1850.0, -1350.0, 18.0, 0.0, 0, 0, 0, 0, 0, 0);
    AddStaticVehicle(411, 1855.0, -1340.0, 18.0, 90.0, 1, 1);
    AddStaticVehicle(522, 1858.0, -1360.0, 18.0, 90.0, 3, 3);
    AddStaticVehicle(400, 1845.0, -1340.0, 18.0, 90.0, 0, 0);
    return 1;
}

public OnPlayerConnect(playerid)
{
    SetSpawnInfo(playerid, 0, 0, 1850.0, -1350.0, 18.0, 0.0, 0, 0, 0, 0, 0, 0);
    new name[MAX_PLAYER_NAME], msg[96];
    GetPlayerName(playerid, name, sizeof(name));
    format(msg, sizeof(msg), "* %s joined the server.", name);
    SendClientMessageToAll(0x33CCFFFF, msg);
    SendClientMessage(playerid, 0x00FF00FF, "Welcome to Horizon RP! Map loaded: 8383 objects.");
    SendClientMessage(playerid, 0xFFFFFFFF, "Commands: /help /car /heal /pos");
    return 1;
}

public OnPlayerDisconnect(playerid, reason)
{
    new name[MAX_PLAYER_NAME], msg[96];
    GetPlayerName(playerid, name, sizeof(name));
    format(msg, sizeof(msg), "* %s left the server.", name);
    SendClientMessageToAll(0xAAAAAAFF, msg);
    return 1;
}

public OnPlayerRequestClass(playerid, classid)
{
    SetPlayerPos(playerid, 1850.0, -1350.0, 18.0);
    SetPlayerFacingAngle(playerid, 0.0);
    SetPlayerCameraPos(playerid, 1850.0, -1340.0, 20.5);
    SetPlayerCameraLookAt(playerid, 1850.0, -1350.0, 18.0);
    return 1;
}

public OnPlayerSpawn(playerid)
{
    SetPlayerPos(playerid, 1850.0, -1350.0, 18.0);
    SetPlayerInterior(playerid, 0);
    SetPlayerVirtualWorld(playerid, 0);
    SetPlayerHealth(playerid, 100.0);
    GivePlayerMoney(playerid, 5000);
    SendClientMessage(playerid, 0xFFD9A0AA, "Welcome to HORIZON RP - LOS SANTOS NEXT GENERATION WORLD");
    return 1;
}

public OnPlayerEnterDynamicArea(playerid, areaid)
{
    new zone[64];
    zone = Horizon_ZoneName(_:areaid);
    if (zone[0] != EOS)
    {
        new msg[96];
        format(msg, sizeof msg, "~w~%s", zone);
        GameTextForPlayer(playerid, msg, 3000, 4);
    }
    return 1;
}

public OnPlayerCommandText(playerid, cmdtext[])
{
    if (!strcmp(cmdtext, "/help", true))
    {
        SendClientMessage(playerid, 0xFFFF00FF, "/car - spawn a car | /heal - full health | /pos - show position");
        return 1;
    }
    if (!strcmp(cmdtext, "/heal", true))
    {
        SetPlayerHealth(playerid, 100.0);
        SendClientMessage(playerid, 0x00FF00FF, "Health restored.");
        return 1;
    }
    if (!strcmp(cmdtext, "/car", true))
    {
        new Float:x, Float:y, Float:z, Float:a;
        GetPlayerPos(playerid, x, y, z);
        GetPlayerFacingAngle(playerid, a);
        new veh = CreateVehicle(411, x + 2.0, y, z + 0.5, a, -1, -1, 300);
        PutPlayerInVehicle(playerid, veh, 0);
        SendClientMessage(playerid, 0x00FF00FF, "Car spawned.");
        return 1;
    }
    if (!strcmp(cmdtext, "/pos", true))
    {
        new Float:x, Float:y, Float:z, Float:a;
        GetPlayerPos(playerid, x, y, z);
        GetPlayerFacingAngle(playerid, a);
        new msg[128];
        format(msg, sizeof(msg), "Position: %.2f, %.2f, %.2f  Angle: %.1f", x, y, z, a);
        SendClientMessage(playerid, 0xFFFFFFFF, msg);
        return 1;
    }
    return 0;
}
