// HORIZON RP - Modern Los Santos v4 ClientMap (LSME in-game + stock map enhanced, FiveM-style)
// Full original Los Santos map (solid ground everywhere) + strong visible
// modern layer: palm-tree boulevards, real street lamps with glow heads,
// 3D landmark labels, extra parked modern cars, expanded map icons,
// golden-hour clear sky, and /goto fast travel between improved zones.
// LSME map loads natively in the client (SAMP/gta.dat -> data/maps/lsme/lsme.IPL).
// Server adds only the light layer below; it must NOT duplicate LSME objects.
// All dynamic objects use verified stock SA-MP models (711 palm, 1290
// lamppost2, 18691 glow sphere). Total dynamic objects kept low (~130)
// so mobile clients stay stable.
#include <a_samp>
#include <streamer>

main()
{
    print("----------------------------------");
    print(" Horizon RP - Modern Los Santos v4 ClientMap");
    print("----------------------------------");
}

stock AddLamp(Float:x, Float:y, Float:z)
{
    // Real street lamp post (1290 lamppost2, origin at base, ~6m tall)
    // + glow sphere on top of the lamp head.
    CreateDynamicObject(1290, x, y, z, 0.0, 0.0, 0.0, -1, -1, -1, 150.0, 300.0);
    CreateDynamicObject(18691, x, y, z + 6.2, 0.0, 0.0, 0.0, -1, -1, -1, 150.0, 300.0);
    return 1;
}

stock AddPalm(Float:x, Float:y, Float:z, Float:rz)
{
    // Palm tree 711 (vgs_palm02, origin at base, has collision)
    CreateDynamicObject(711, x, y, z, 0.0, 0.0, rz, -1, -1, -1, 150.0, 300.0);
    return 1;
}

stock Horizon_PalmsAndLamps()
{
    // ---- Grove Street boulevard (ground z ~12.5-13, spawn 2508,-1674) ----
    new Float:groveLamps[][3] = {
        {2470.0, -1658.0, 12.5}, {2495.0, -1658.0, 12.5}, {2520.0, -1658.0, 12.5},
        {2545.0, -1658.0, 12.5}, {2570.0, -1658.0, 12.5},
        {2470.0, -1692.0, 12.5}, {2495.0, -1692.0, 12.5}, {2520.0, -1692.0, 12.5},
        {2545.0, -1692.0, 12.5}, {2570.0, -1692.0, 12.5}
    };
    for (new i = 0; i < sizeof(groveLamps); i++)
        AddLamp(groveLamps[i][0], groveLamps[i][1], groveLamps[i][2]);

    new Float:grovePalms[][4] = {
        {2482.0, -1658.0, 12.4, 0.0}, {2507.0, -1658.0, 12.4, 70.0},
        {2532.0, -1658.0, 12.4, 140.0}, {2557.0, -1658.0, 12.4, 210.0},
        {2482.0, -1692.0, 12.4, 45.0}, {2507.0, -1692.0, 12.4, 115.0},
        {2532.0, -1692.0, 12.4, 185.0}, {2557.0, -1692.0, 12.4, 255.0}
    };
    for (new i = 0; i < sizeof(grovePalms); i++)
        AddPalm(grovePalms[i][0], grovePalms[i][1], grovePalms[i][2], grovePalms[i][3]);

    // Grove center neon glow row (kept from v1, slightly higher)
    new Float:groveGlow[][3] = {
        {2490.0, -1674.0, 17.5}, {2515.0, -1674.0, 17.5},
        {2540.0, -1674.0, 17.5}, {2565.0, -1674.0, 17.5}
    };
    for (new i = 0; i < sizeof(groveGlow); i++)
        CreateDynamicObject(18691, groveGlow[i][0], groveGlow[i][1], groveGlow[i][2], 0.0, 0.0, 0.0, -1, -1, -1, 120.0, 250.0);

    // ---- Pershing Square park (1440..1583, -1722..-1577, ground z ~14) ----
    new Float:pershLamps[][3] = {
        {1455.0, -1705.0, 14.0}, {1510.0, -1705.0, 14.0}, {1565.0, -1705.0, 14.0},
        {1455.0, -1595.0, 14.0}, {1510.0, -1595.0, 14.0}, {1565.0, -1595.0, 14.0}
    };
    for (new i = 0; i < sizeof(pershLamps); i++)
        AddLamp(pershLamps[i][0], pershLamps[i][1], pershLamps[i][2]);

    new Float:pershPalms[][4] = {
        {1475.0, -1680.0, 13.9, 30.0}, {1545.0, -1680.0, 13.9, 120.0},
        {1475.0, -1620.0, 13.9, 200.0}, {1545.0, -1620.0, 13.9, 290.0},
        {1510.0, -1650.0, 13.9, 80.0}
    };
    for (new i = 0; i < sizeof(pershPalms); i++)
        AddPalm(pershPalms[i][0], pershPalms[i][1], pershPalms[i][2], pershPalms[i][3]);

    // ---- Airport terminal front (ground z ~13.5-14) ----
    new Float:airLamps[][3] = {
        {1600.0, -2320.0, 13.5}, {1650.0, -2320.0, 13.5}, {1700.0, -2320.0, 13.5},
        {1750.0, -2320.0, 13.5}, {1800.0, -2320.0, 13.5}
    };
    for (new i = 0; i < sizeof(airLamps); i++)
        AddLamp(airLamps[i][0], airLamps[i][1], airLamps[i][2]);

    new Float:airPalms[][4] = {
        {1625.0, -2300.0, 13.4, 20.0}, {1675.0, -2300.0, 13.4, 110.0},
        {1725.0, -2300.0, 13.4, 190.0}, {1775.0, -2300.0, 13.4, 270.0}
    };
    for (new i = 0; i < sizeof(airPalms); i++)
        AddPalm(airPalms[i][0], airPalms[i][1], airPalms[i][2], airPalms[i][3]);

    // ---- Idlewood main street (ground z ~13) ----
    new Float:idleLamps[][3] = {
        {1850.0, -1780.0, 12.8}, {1950.0, -1780.0, 12.8}, {2050.0, -1780.0, 12.8}
    };
    for (new i = 0; i < sizeof(idleLamps); i++)
        AddLamp(idleLamps[i][0], idleLamps[i][1], idleLamps[i][2]);

    AddPalm(1900.0, -1760.0, 12.7, 60.0);
    AddPalm(2000.0, -1760.0, 12.7, 180.0);
    AddPalm(2100.0, -1760.0, 12.7, 300.0);

    // ---- Ganton edge (ground z ~13.5) ----
    AddLamp(2300.0, -1700.0, 13.3);
    AddLamp(2400.0, -1700.0, 13.3);
    AddPalm(2350.0, -1680.0, 13.2, 150.0);

    return 1;
}

stock Horizon_LandmarkLabels()
{
    // Floating 3D POI labels (GTA V / FiveM style), visible from ~80m
    CreateDynamic3DTextLabel("LOS SANTOS INTERNATIONAL AIRPORT", 0x00FFCCFF, 1700.0, -2300.0, 22.0, 90.0);
    CreateDynamic3DTextLabel("PERSHING SQUARE", 0x00FFCCFF, 1512.0, -1650.0, 22.0, 80.0);
    CreateDynamic3DTextLabel("GROVE STREET", 0x00FF66FF, 2508.0, -1674.0, 21.0, 80.0);
    CreateDynamic3DTextLabel("IDLEWOOD", 0xFFFF66FF, 2000.0, -1750.0, 20.0, 80.0);
    CreateDynamic3DTextLabel("DOWNTOWN LOS SANTOS", 0x00FFCCFF, 1512.0, -1545.0, 24.0, 80.0);
    CreateDynamic3DTextLabel("GANTON", 0xFFFF66FF, 2350.0, -1700.0, 20.0, 80.0);
    return 1;
}

stock Horizon_ModernCars()
{
    // Modern sports / luxury cars parked at key locations (verified LS areas)
    AddStaticVehicle(411, 2530.0, -1690.0, 13.5, 270.0, 1, 1);   // Infernus - Grove
    AddStaticVehicle(402, 2525.0, -1650.0, 13.5, 90.0, 3, 3);    // Buffalo - Grove
    AddStaticVehicle(522, 2505.0, -1655.0, 13.5, 180.0, 3, 3);   // NRG-500 - Grove
    AddStaticVehicle(496, 2495.0, -1685.0, 13.5, 0.0, 6, 6);     // Blista - Grove
    AddStaticVehicle(400, 2510.0, -1675.0, 13.5, 90.0, 0, 0);    // Landstalker - Grove
    AddStaticVehicle(559, 2535.0, -1690.0, 13.5, 270.0, 0, 0);   // Jester - Grove
    AddStaticVehicle(429, 2490.0, -1650.0, 13.5, 90.0, 1, 1);    // Banshee - Grove
    AddStaticVehicle(579, 1700.0, -2300.0, 14.0, 90.0, 1, 1);    // Huntley - Airport
    AddStaticVehicle(580, 1720.0, -2285.0, 14.0, 90.0, 0, 0);    // Stafford - Airport
    AddStaticVehicle(585, 1740.0, -2285.0, 14.0, 90.0, 2, 2);    // Elegant - Airport
    AddStaticVehicle(402, 1760.0, -2285.0, 14.0, 90.0, 3, 3);    // Buffalo - Airport
    AddStaticVehicle(560, 1550.0, -1650.0, 18.0, 0.0, 3, 3);     // Sultan - Downtown
    AddStaticVehicle(585, 1535.0, -1665.0, 18.0, 90.0, 2, 2);    // Elegant - Downtown
    AddStaticVehicle(415, 1490.0, -1620.0, 15.0, 90.0, 1, 1);    // Cheetah - Pershing
    AddStaticVehicle(589, 1900.0, -1800.0, 13.5, 0.0, 0, 0);     // Club - Idlewood
    AddStaticVehicle(496, 1950.0, -1800.0, 13.5, 0.0, 6, 6);     // Blista - Idlewood
    AddStaticVehicle(522, 1920.0, -1760.0, 13.5, 90.0, 3, 3);    // NRG-500 - Idlewood
    AddStaticVehicle(434, 1512.0, -1600.0, 15.0, 180.0, 0, 1);   // Hotknife - Pershing
    AddStaticVehicle(547, 2180.0, -1200.0, 15.0, 0.0, 1, 1);     // Premier - Jefferson
    AddStaticVehicle(400, 2350.0, -1720.0, 14.0, 270.0, 0, 0);   // Landstalker - Ganton
    return 1;
}

stock Horizon_LandmarkIcons(playerid)
{
    // Map icons (SA-MP IDs): 57 airport, 30 police, 22 hospital, 52 bank,
    // 62 grove, 27 mod garage, 10 burger shot, 54 gym, 63 payns spray, 55 car
    SetPlayerMapIcon(playerid, 1, 1700.0, -2300.0, 14.0, 57, 0, MAPICON_GLOBAL);
    SetPlayerMapIcon(playerid, 2, 1512.0, -1600.0, 15.0, 30, 0, MAPICON_GLOBAL);
    SetPlayerMapIcon(playerid, 3, 2180.0, -1200.0, 15.0, 22, 0, MAPICON_GLOBAL);
    SetPlayerMapIcon(playerid, 4, 1455.0, -1685.0, 15.0, 52, 0, MAPICON_GLOBAL);
    SetPlayerMapIcon(playerid, 5, 2508.0, -1674.0, 15.0, 62, 0, MAPICON_GLOBAL);
    SetPlayerMapIcon(playerid, 6, 1800.0, -2400.0, 14.0, 27, 0, MAPICON_GLOBAL);
    SetPlayerMapIcon(playerid, 7, 1900.0, -1800.0, 14.0, 10, 0, MAPICON_GLOBAL);
    SetPlayerMapIcon(playerid, 8, 2400.0, -1750.0, 14.0, 54, 0, MAPICON_GLOBAL);
    SetPlayerMapIcon(playerid, 9, 2560.0, -1660.0, 14.0, 63, 0, MAPICON_GLOBAL);
    SetPlayerMapIcon(playerid, 10, 1750.0, -2300.0, 14.0, 55, 0, MAPICON_GLOBAL);
    return 1;
}

public OnGameModeInit()
{
    SetGameModeText("Horizon RP - Modern Los Santos");
    UsePlayerPedAnims();
    EnableStuntBonusForAll(0);
    DisableInteriorEnterExits();
    print("----------------------------------");
    print(" HORIZON RP - MODERN LOS SANTOS v4 CLIENTMAP");
    print(" Client LSME map (in-game) + palms + lamps + labels + cars");
    print("----------------------------------");

    // Modern atmosphere: crystal-clear golden afternoon (GTA V vibe).
    SetWeather(0);
    SetWorldTime(16);

    Horizon_ModernCars();
    Horizon_PalmsAndLamps();
    Horizon_LandmarkLabels();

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
    SendClientMessage(playerid, 0x00FF00FF, "Welcome to Horizon RP - Modern Los Santos v4!");
    SendClientMessage(playerid, 0xFFFFFFFF, "LSME map is built into the game client + server palms, lamps, labels.");
    SendClientMessage(playerid, 0xFFFFFFFF, "Commands: /help /car /heal /pos /goto /time /weather");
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
    SendClientMessage(playerid, 0xFFD9A0AA, "Welcome to HORIZON RP - Modern Los Santos v4 ClientMap");
    SendClientMessage(playerid, 0xFFFFFFFF, "Spawned at Grove Street. Use /goto airport | pershing | idlewood | downtown");
    return 1;
}

public OnPlayerCommandText(playerid, cmdtext[])
{
    if (!strcmp(cmdtext, "/help", true))
    {
        SendClientMessage(playerid, 0xFFFF00FF, "/car spawn car | /heal | /pos | /goto airport/pershing/idlewood/downtown/grove | /time <hour> | /weather <id>");
        return 1;
    }
    if (!strcmp(cmdtext, "/heal", true))
    {
        SetPlayerHealth(playerid, 100.0);
        SendClientMessage(playerid, 0x00FF00FF, "Health restored.");
        return 1;
    }
    if (!strcmp(cmdtext, "/goto", true, 5))
    {
        if (strfind(cmdtext, "airport", true) != -1)
        {
            SetPlayerPos(playerid, 1700.0, -2290.0, 16.0);
            SetPlayerFacingAngle(playerid, 90.0);
            SendClientMessage(playerid, 0x00FF00FF, "Teleported to Los Santos International Airport.");
            return 1;
        }
        if (strfind(cmdtext, "pershing", true) != -1)
        {
            SetPlayerPos(playerid, 1512.0, -1640.0, 17.0);
            SetPlayerFacingAngle(playerid, 180.0);
            SendClientMessage(playerid, 0x00FF00FF, "Teleported to Pershing Square.");
            return 1;
        }
        if (strfind(cmdtext, "idlewood", true) != -1)
        {
            SetPlayerPos(playerid, 1900.0, -1790.0, 15.0);
            SetPlayerFacingAngle(playerid, 90.0);
            SendClientMessage(playerid, 0x00FF00FF, "Teleported to Idlewood.");
            return 1;
        }
        if (strfind(cmdtext, "downtown", true) != -1)
        {
            SetPlayerPos(playerid, 1512.0, -1545.0, 20.0);
            SetPlayerFacingAngle(playerid, 0.0);
            SendClientMessage(playerid, 0x00FF00FF, "Teleported to Downtown Los Santos.");
            return 1;
        }
        if (strfind(cmdtext, "grove", true) != -1)
        {
            SetPlayerPos(playerid, 2508.3367, -1673.90, 15.0);
            SetPlayerFacingAngle(playerid, 135.0);
            SendClientMessage(playerid, 0x00FF00FF, "Teleported to Grove Street.");
            return 1;
        }
        SendClientMessage(playerid, 0xFFFF00FF, "Usage: /goto airport | pershing | idlewood | downtown | grove");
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
