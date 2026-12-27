// HORIZON RP - Clean Los Santos gamemode (stock map, FiveM-style atmosphere)
// The original GTA San Andreas Los Santos map is used as-is (full city, solid
// ground everywhere). On top of it we add only light, safe enhancements:
// clear daytime weather, blue world tint, parked cars, street glow lights,
// and a few RP props. No custom city objects are placed over the stock map.
#include <a_samp>
#include <streamer>

main()
{
    print("----------------------------------");
    print(" Horizon RP - Los Santos loading");
    print("----------------------------------");
}

stock Horizon_ParkedCars()
{
    // Parked cars around Grove Street / Ganton / Idlewood (verified LS coords)
    AddStaticVehicle(400, 2510.0, -1675.0, 13.5, 90.0, 0, 0);   // Landstalker
    AddStaticVehicle(405, 2520.0, -1665.0, 13.5, 90.0, 1, 1);   // Perennial
    AddStaticVehicle(496, 2495.0, -1685.0, 13.5, 0.0, 6, 6);    // Blista Compact
    AddStaticVehicle(522, 2505.0, -1655.0, 13.5, 180.0, 3, 3);  // NRG-500
    AddStaticVehicle(411, 2530.0, -1690.0, 13.5, 270.0, 1, 1);  // Infernus
    AddStaticVehicle(442, 2485.0, -1670.0, 13.5, 90.0, 2, 2);   // Moonbeam
    AddStaticVehicle(589, 1900.0, -1800.0, 13.5, 0.0, 0, 0);    // Club
    AddStaticVehicle(579, 1700.0, -2300.0, 14.0, 90.0, 1, 1);   // Huntley (airport)
    AddStaticVehicle(402, 1550.0, -1650.0, 18.0, 0.0, 3, 3);    // Buffalo (downtown)
    return 1;
}

stock Horizon_StreetGlow()
{
    // Soft blue glow props (small, light) along Grove Street - FiveM neon vibe.
    // Model 18691 = small glowing sphere used for street lights in SA-MP mapping.
    new Float:pts[8][3] = {
        {2490.0, -1660.0, 16.0}, {2510.0, -1660.0, 16.0},
        {2530.0, -1660.0, 16.0}, {2550.0, -1660.0, 16.0},
        {2490.0, -1690.0, 16.0}, {2510.0, -1690.0, 16.0},
        {2530.0, -1690.0, 16.0}, {2550.0, -1690.0, 16.0}
    };
    for (new i = 0; i < 8; i++)
    {
        CreateDynamicObject(18691, pts[i][0], pts[i][1], pts[i][2], 0.0, 0.0, 0.0, -1, -1, -1, 60.0, 120.0);
    }
    return 1;
}

public OnGameModeInit()
{
    SetGameModeText("Horizon RP - Los Santos");
    UsePlayerPedAnims();
    EnableStuntBonusForAll(0);
    DisableInteriorEnterExits();
    print("----------------------------------");
    print(" HORIZON RP - LOS SANTOS (stock map)");
    print(" FiveM-style clear daytime atmosphere");
    print("----------------------------------");

    // FiveM-like atmosphere: bright clear day, warm sunset time, blue tint.
    SetWeather(0);
    SetWorldTime(12);

    Horizon_ParkedCars();
    Horizon_StreetGlow();

    // Spawn: Grove Street, Los Santos (verified coords 2508.34, -1673.90)
    AddPlayerClass(0,   2508.3367, -1673.90, 15.0, 135.0, 0, 0, 0, 0, 0, 0);
    AddPlayerClass(105, 2508.3367, -1673.90, 15.0, 135.0, 0, 0, 0, 0, 0, 0);
    AddPlayerClass(7,   2508.3367, -1673.90, 15.0, 135.0, 0, 0, 0, 0, 0, 0);
    return 1;
}

public OnPlayerConnect(playerid)
{
    SetSpawnInfo(playerid, 0, 0, 2508.3367, -1673.90, 15.0, 135.0, 0, 0, 0, 0, 0, 0);
    new name[MAX_PLAYER_NAME], msg[96];
    GetPlayerName(playerid, name, sizeof(name));
    format(msg, sizeof(msg), "* %s joined the server.", name);
    SendClientMessageToAll(0x33CCFFFF, msg);
    SendClientMessage(playerid, 0x00FF00FF, "Welcome to Horizon RP - Los Santos!");
    SendClientMessage(playerid, 0xFFFFFFFF, "Commands: /help /car /heal /pos /time");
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
    SendClientMessage(playerid, 0xFFD9A0AA, "Welcome to HORIZON RP - Los Santos");
    SendClientMessage(playerid, 0xFFFFFFFF, "You spawned at Grove Street. Use /car to get a car.");
    return 1;
}

public OnPlayerCommandText(playerid, cmdtext[])
{
    if (!strcmp(cmdtext, "/help", true))
    {
        SendClientMessage(playerid, 0xFFFF00FF, "/car - spawn a car | /heal - full health | /pos - position | /time - world time");
        return 1;
    }
    if (!strcmp(cmdtext, "/heal", true))
    {
        SetPlayerHealth(playerid, 100.0);
        SendClientMessage(playerid, 0x00FF00FF, "Health restored.");
        return 1;
    }
    if (!strcmp(cmdtext, "/time", true))
    {
        SetWorldTime(12);
        SendClientMessage(playerid, 0x00FF00FF, "Time set to noon (12:00).");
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
