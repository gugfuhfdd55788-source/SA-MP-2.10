// HORIZON RP - Modern Los Santos (stock map enhanced, FiveM-style)
// Full original Los Santos map (solid ground everywhere) + modern layer:
// clear daytime, map icons for landmarks, modern parked cars, neon glow,
// street lamps, and weather/time control. No custom city over the stock map.
#include <a_samp>
#include <streamer>

main()
{
    print("----------------------------------");
    print(" Horizon RP - Modern Los Santos");
    print("----------------------------------");
}

stock Horizon_ModernCars()
{
    // Modern sports / luxury cars parked at key locations (verified LS areas)
    AddStaticVehicle(411, 2530.0, -1690.0, 13.5, 270.0, 1, 1);   // Infernus - Grove
    AddStaticVehicle(402, 2525.0, -1650.0, 13.5, 90.0, 3, 3);    // Buffalo - Grove
    AddStaticVehicle(522, 2505.0, -1655.0, 13.5, 180.0, 3, 3);   // NRG-500 - Grove
    AddStaticVehicle(496, 2495.0, -1685.0, 13.5, 0.0, 6, 6);     // Blista - Grove
    AddStaticVehicle(400, 2510.0, -1675.0, 13.5, 90.0, 0, 0);    // Landstalker - Grove
    AddStaticVehicle(579, 1700.0, -2300.0, 14.0, 90.0, 1, 1);    // Huntley - Airport
    AddStaticVehicle(580, 1720.0, -2285.0, 14.0, 90.0, 0, 0);    // Stafford - Airport
    AddStaticVehicle(560, 1550.0, -1650.0, 18.0, 0.0, 3, 3);     // Sultan - Downtown
    AddStaticVehicle(585, 1535.0, -1665.0, 18.0, 90.0, 2, 2);    // Elegant - Downtown
    AddStaticVehicle(589, 1900.0, -1800.0, 13.5, 0.0, 0, 0);     // Club - Idlewood
    AddStaticVehicle(434, 1512.0, -1600.0, 15.0, 180.0, 0, 1);   // Hotknife - Pershing
    AddStaticVehicle(547, 2180.0, -1200.0, 15.0, 0.0, 1, 1);     // Premier - Jefferson
    return 1;
}

stock Horizon_NeonGlow()
{
    // Small glowing spheres (18691) as modern neon street lights.
    // Grove Street row
    new Float:grove[8][3] = {
        {2490.0, -1660.0, 16.0}, {2510.0, -1660.0, 16.0},
        {2530.0, -1660.0, 16.0}, {2550.0, -1660.0, 16.0},
        {2490.0, -1690.0, 16.0}, {2510.0, -1690.0, 16.0},
        {2530.0, -1690.0, 16.0}, {2550.0, -1690.0, 16.0}
    };
    for (new i = 0; i < 8; i++)
        CreateDynamicObject(18691, grove[i][0], grove[i][1], grove[i][2], 0.0, 0.0, 0.0, -1, -1, -1, 60.0, 120.0);
    // Pershing Square corners (1440..1583, -1722..-1577)
    new Float:persh[4][3] = {
        {1450.0, -1710.0, 16.0}, {1570.0, -1710.0, 16.0},
        {1450.0, -1590.0, 16.0}, {1570.0, -1590.0, 16.0}
    };
    for (new i = 0; i < 4; i++)
        CreateDynamicObject(18691, persh[i][0], persh[i][1], persh[i][2], 0.0, 0.0, 0.0, -1, -1, -1, 60.0, 120.0);
    // Airport terminal front (LSIA zone 1249..2201, -2730..-2179)
    new Float:air[4][3] = {
        {1650.0, -2280.0, 16.0}, {1750.0, -2280.0, 16.0},
        {1650.0, -2350.0, 16.0}, {1750.0, -2350.0, 16.0}
    };
    for (new i = 0; i < 4; i++)
        CreateDynamicObject(18691, air[i][0], air[i][1], air[i][2], 0.0, 0.0, 0.0, -1, -1, -1, 60.0, 120.0);
    return 1;
}

stock Horizon_LandmarkIcons(playerid)
{
    // Map icons (SA-MP IDs): 57 airport, 30 police, 22 hospital, 52 bank/robbery, 62 grove, 27 mod garage
    SetPlayerMapIcon(playerid, 1, 1700.0, -2300.0, 14.0, 57, 0, MAPICON_GLOBAL);
    SetPlayerMapIcon(playerid, 2, 1512.0, -1600.0, 15.0, 30, 0, MAPICON_GLOBAL);
    SetPlayerMapIcon(playerid, 3, 2180.0, -1200.0, 15.0, 22, 0, MAPICON_GLOBAL);
    SetPlayerMapIcon(playerid, 4, 1455.0, -1685.0, 15.0, 52, 0, MAPICON_GLOBAL);
    SetPlayerMapIcon(playerid, 5, 2508.0, -1674.0, 15.0, 62, 0, MAPICON_GLOBAL);
    SetPlayerMapIcon(playerid, 6, 1800.0, -2400.0, 14.0, 27, 0, MAPICON_GLOBAL);
    return 1;
}

public OnGameModeInit()
{
    SetGameModeText("Horizon RP - Modern Los Santos");
    UsePlayerPedAnims();
    EnableStuntBonusForAll(0);
    DisableInteriorEnterExits();
    print("----------------------------------");
    print(" HORIZON RP - MODERN LOS SANTOS");
    print(" Stock city + modern FiveM-style layer");
    print("----------------------------------");

    // Modern atmosphere: crystal-clear day at noon.
    SetWeather(0);
    SetWorldTime(12);

    Horizon_ModernCars();
    Horizon_NeonGlow();

    // Spawn: Grove Street (2508.34, -1673.90) - verified
    AddPlayerClass(0,   2508.3367, -1673.90, 15.0, 135.0, 0, 0, 0, 0, 0, 0);
    AddPlayerClass(105, 2508.3367, -1673.90, 15.0, 135.0, 0, 0, 0, 0, 0, 0);
    AddPlayerClass(7,   2508.3367, -1673.90, 15.0, 135.0, 0, 0, 0, 0, 0, 0);
    return 1;
}

public OnPlayerConnect(playerid)
{
    SetSpawnInfo(playerid, 0, 0, 2508.3367, -1673.90, 15.0, 135.0, 0, 0, 0, 0, 0, 0);
    Horizon_LandmarkIcons(playerid);
    new name[MAX_PLAYER_NAME], msg[96];
    GetPlayerName(playerid, name, sizeof(name));
    format(msg, sizeof(msg), "* %s joined the server.", name);
    SendClientMessageToAll(0x33CCFFFF, msg);
    SendClientMessage(playerid, 0x00FF00FF, "Welcome to Horizon RP - Modern Los Santos!");
    SendClientMessage(playerid, 0xFFFFFFFF, "Check your map: airport, police, hospital, bank marked.");
    SendClientMessage(playerid, 0xFFFFFFFF, "Commands: /help /car /heal /pos /time /weather");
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
    SetPlayerPos(playerid, 2508.3367, -1673.90, 15.0);
    SetPlayerFacingAngle(playerid, 135.0);
    SetPlayerCameraPos(playerid, 2503.0, -1668.0, 17.0);
    SetPlayerCameraLookAt(playerid, 2508.3367, -1673.90, 15.0);
    return 1;
}

public OnPlayerSpawn(playerid)
{
    SetPlayerInterior(playerid, 0);
    SetPlayerVirtualWorld(playerid, 0);
    SetPlayerHealth(playerid, 100.0);
    GivePlayerMoney(playerid, 5000);
    SetPlayerWeather(playerid, 0);
    SendClientMessage(playerid, 0xFFD9A0AA, "Welcome to HORIZON RP - Modern Los Santos");
    SendClientMessage(playerid, 0xFFFFFFFF, "Spawned at Grove Street. Modern cars are parked nearby - use /car.");
    return 1;
}

public OnPlayerCommandText(playerid, cmdtext[])
{
    if (!strcmp(cmdtext, "/help", true))
    {
        SendClientMessage(playerid, 0xFFFF00FF, "/car - spawn a car | /heal - full health | /pos - position | /time <hour> - set time | /weather <id> - set weather");
        return 1;
    }
    if (!strcmp(cmdtext, "/heal", true))
    {
        SetPlayerHealth(playerid, 100.0);
        SendClientMessage(playerid, 0x00FF00FF, "Health restored.");
        return 1;
    }
    if (!strcmp(cmdtext, "/time", true, 5))
    {
        new hour = 12;
        if (cmdtext[5] == ' ') hour = strval(cmdtext[6]);
        if (hour < 0) hour = 0;
        if (hour > 23) hour = 23;
        SetWorldTime(hour);
        new msg[64];
        format(msg, sizeof(msg), "World time set to %02d:00.", hour);
        SendClientMessage(playerid, 0x00FF00FF, msg);
        return 1;
    }
    if (!strcmp(cmdtext, "/weather", true, 8))
    {
        new wid = 0;
        if (cmdtext[8] == ' ') wid = strval(cmdtext[9]);
        if (wid < 0) wid = 0;
        if (wid > 69) wid = 69;
        SetWeather(wid);
        new msg[64];
        format(msg, sizeof(msg), "Weather set to %d.", wid);
        SendClientMessage(playerid, 0x00FF00FF, msg);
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
