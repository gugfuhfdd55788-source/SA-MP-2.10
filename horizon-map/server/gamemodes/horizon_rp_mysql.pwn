// ============================================================
// HORIZON RP - Modern Los Santos v5 STRONG (FiveM-style systems)
// LSME client map (in-game, SAMP/gta.dat) + stock LS solid ground
// + STRONG server layer: boulevards, neon, labels, parked cars
// + FULL job/economy systems: Trucker, Taxi, Mechanic, Courier,
//   Racer (checkpoints), Police wanted, Bank/ATM, Garage, /stats
// All dynamic objects use verified stock SA-MP models.
// Total dynamic objects kept mobile-safe (~450 streamed).
// ============================================================
#include <a_samp>
#include <a_mysql>
// v9 ROLLBACK 2026-12-28: airport spawn at Los Santos International Airport; NO streamer dependency, static objects

#define MAX_JOBS 5
#define ADMIN_DIALOG 700
#define ACTIVATE_DIALOG 701
#define ADMIN_OWNER_NAME "Abu_Akrab"
#define ADMIN_ACTIVATION_CODE "AKRAB-2026"
#define ACTIVATION_DIALOG 702
#define MYSQL_CONFIG_FILE "mysql.ini"
new g_PlayerJob[MAX_PLAYERS];
new g_PlayerCashShown[MAX_PLAYERS];
new g_WantedLevel[MAX_PLAYERS];
new g_RaceStage[MAX_PLAYERS];
new g_RaceTimer[MAX_PLAYERS];
new g_DutyFaction[MAX_PLAYERS]; // 0 none, 1 police, 2 medic
new g_AdminLevel[MAX_PLAYERS];
new bool:g_DataLoaded[MAX_PLAYERS];
new bool:g_Activated[MAX_PLAYERS];
new MySQL:g_SQL;

stock ShowActivationDialog(playerid)
{
    ShowPlayerDialog(playerid, ACTIVATION_DIALOG, DIALOG_STYLE_INPUT, "تفعيل المدينة", "اكتب اسم اللاعب المسجل بالضبط حتى يتم التحقق من حسابك\nإذا الاسم غير مسجل راح يتم منعك من اللعب.", "تحقق", "خروج");
    TogglePlayerControllable(playerid, 0);
    return 1;
}

forward OnActivationCheck(playerid, const requestedName[]);
public OnActivationCheck(playerid, const requestedName[])
{
    if (!IsPlayerConnected(playerid)) return 1;
    if (cache_num_rows() < 1)
    {
        SendClientMessage(playerid, 0xFF6666FF, "اسمك غير مسجل، توجه إلى تفعيل المدينة.");
        SetTimerEx("KickUnactivated", 2500, false, "i", playerid);
        return 1;
    }
    new level, activated, money, skin, job, wanted;
    new Float:px, Float:py, Float:pz, Float:pa;
    cache_get_value_name_int(0, "admin_level", level);
    cache_get_value_name_int(0, "activated", activated);
    if (!activated)
    {
        SendClientMessage(playerid, 0xFF6666FF, "الحساب غير مفعّل، توجه إلى مدير التفعيل.");
        SetTimerEx("KickUnactivated", 2500, false, "i", playerid);
        return 1;
    }
    g_Activated[playerid] = true;
    g_AdminLevel[playerid] = level;
    cache_get_value_name_int(0, "money", money);
    cache_get_value_name_int(0, "skin", skin);
    cache_get_value_name_int(0, "job", job);
    cache_get_value_name_int(0, "wanted", wanted);
    cache_get_value_name_float(0, "pos_x", px);
    cache_get_value_name_float(0, "pos_y", py);
    cache_get_value_name_float(0, "pos_z", pz);
    cache_get_value_name_float(0, "pos_a", pa);
    if (money >= 0) GivePlayerMoney(playerid, money - GetPlayerMoney(playerid));
    if (skin > 0) SetPlayerSkin(playerid, skin);
    g_PlayerJob[playerid] = job;
    g_WantedLevel[playerid] = wanted;
    SetPlayerWantedLevel(playerid, wanted);
    if (pz > 1.0) SetPlayerPos(playerid, px, py, pz);
    SetPlayerFacingAngle(playerid, pa);
    TogglePlayerControllable(playerid, 1);
    SendClientMessage(playerid, 0x00FF00FF, "تم تفعيل حسابك بنجاح. أهلاً بك في Horizon RP.");
    return 1;
}

forward KickUnactivated(playerid);
public KickUnactivated(playerid)
{
    if (IsPlayerConnected(playerid) && !g_Activated[playerid]) Kick(playerid);
    return 1;
}

stock CheckPlayerActivation(playerid, const requestedName[])
{
    new safeName[MAX_PLAYER_NAME], query[256];
    mysql_escape_string(requestedName, safeName, sizeof(safeName), g_SQL);
    mysql_format(g_SQL, query, sizeof(query), "SELECT admin_level, activated, money, skin, job, wanted, pos_x, pos_y, pos_z, pos_a FROM accounts WHERE name='%s' LIMIT 1", safeName);
    mysql_tquery(g_SQL, query, "OnActivationCheck", "is", playerid, requestedName);
    return 1;
}

stock bool:IsServerOwner(playerid)
{
    new name[MAX_PLAYER_NAME];
    GetPlayerName(playerid, name, sizeof(name));
    return !strcmp(name, ADMIN_OWNER_NAME, true);
}

stock SavePlayerData(playerid)
{
    if (!IsPlayerConnected(playerid)) return 0;
    new name[MAX_PLAYER_NAME], path[64], line[96];
    new Float:x, Float:y, Float:z, Float:a;
    GetPlayerName(playerid, name, sizeof(name));
    GetPlayerPos(playerid, x, y, z);
    GetPlayerFacingAngle(playerid, a);
    format(path, sizeof(path), "scriptfiles/%s.sav", name);
    new File:f = fopen(path, io_write);
    if (!f) return 0;
    format(line, sizeof(line), "money=%d\n", GetPlayerMoney(playerid)); fwrite(f, line);
    format(line, sizeof(line), "skin=%d\n", GetPlayerSkin(playerid)); fwrite(f, line);
    format(line, sizeof(line), "job=%d\n", g_PlayerJob[playerid]); fwrite(f, line);
    format(line, sizeof(line), "wanted=%d\n", g_WantedLevel[playerid]); fwrite(f, line);
    format(line, sizeof(line), "admin=%d\n", g_AdminLevel[playerid]); fwrite(f, line);
    format(line, sizeof(line), "pos=%.2f,%.2f,%.2f,%.2f\n", x, y, z, a); fwrite(f, line);
    fclose(f);
    if (g_SQL != MYSQL_INVALID_HANDLE && g_Activated[playerid])
    {
        new safeName[MAX_PLAYER_NAME], query[512];
        mysql_escape_string(name, safeName, sizeof(safeName), g_SQL);
        mysql_format(g_SQL, query, sizeof(query), "INSERT INTO accounts (name, admin_level, activated, money, skin, job, wanted, pos_x, pos_y, pos_z, pos_a) VALUES ('%s', %d, 1, %d, %d, %d, %d, %.2f, %.2f, %.2f, %.2f) ON DUPLICATE KEY UPDATE admin_level=%d, activated=1, money=%d, skin=%d, job=%d, wanted=%d, pos_x=%.2f, pos_y=%.2f, pos_z=%.2f, pos_a=%.2f", safeName, g_AdminLevel[playerid], GetPlayerMoney(playerid), GetPlayerSkin(playerid), g_PlayerJob[playerid], g_WantedLevel[playerid], x, y, z, a, g_AdminLevel[playerid], GetPlayerMoney(playerid), GetPlayerSkin(playerid), g_PlayerJob[playerid], g_WantedLevel[playerid], x, y, z, a);
        mysql_tquery(g_SQL, query);
    }
    return 1;
}

stock LoadPlayerData(playerid)
{
    new name[MAX_PLAYER_NAME], path[64], line[128], value[96];
    GetPlayerName(playerid, name, sizeof(name));
    format(path, sizeof(path), "scriptfiles/%s.sav", name);
    new File:f = fopen(path, io_read);
    if (!f) return 0;
    while (fread(f, line))
    {
        new eq = strfind(line, "=", true);
        if (eq == -1) continue;
        strmid(value, line, eq + 1, strlen(line), sizeof(value));
        if (!strcmp(line, "money=", true, 6)) GivePlayerMoney(playerid, strval(value) - GetPlayerMoney(playerid));
        else if (!strcmp(line, "skin=", true, 5)) SetPlayerSkin(playerid, strval(value));
        else if (!strcmp(line, "job=", true, 4)) g_PlayerJob[playerid] = strval(value);
        else if (!strcmp(line, "wanted=", true, 7)) { g_WantedLevel[playerid] = strval(value); SetPlayerWantedLevel(playerid, g_WantedLevel[playerid]); }
        else if (!strcmp(line, "admin=", true, 6) && !IsServerOwner(playerid)) g_AdminLevel[playerid] = strval(value);
    }
    fclose(f);
    g_DataLoaded[playerid] = true;
    return 1;
}

stock ShowAdminPanel(playerid)
{
    if (g_AdminLevel[playerid] < 1) return 0;
    ShowPlayerDialog(playerid, ADMIN_DIALOG, DIALOG_STYLE_LIST, "لوحة إدارة السيرفر - Abu_Akrab", "نقل إلى المطار\nإرجاع الصحة والدرع\nإعطاء 10000$\nحفظ بياناتي الآن", "اختيار", "إغلاق");
    return 1;
}

forward SaveAllPlayers();
public SaveAllPlayers()
{
    for (new i = 0; i < MAX_PLAYERS; i++)
        if (IsPlayerConnected(i)) SavePlayerData(i);
    return 1;
}

// Race checkpoints (Los Santos street circuit, verified road coords)
new Float:RaceCP[][3] = {
    {2508.0, -1674.0, 15.0},   // Grove start
    {2300.0, -1650.0, 15.0},
    {2000.0, -1750.0, 15.0},   // Idlewood
    {1700.0, -1800.0, 15.0},
    {1512.0, -1650.0, 18.0},   // Pershing
    {1512.0, -1545.0, 20.0},   // Downtown
    {1800.0, -2000.0, 15.0},
    {2000.0, -2200.0, 15.0},
    {1700.0, -2300.0, 16.0},   // Airport
    {2508.0, -1674.0, 15.0}    // back to Grove
};

// Job pickup points
new Float:JobPoints[][4] = {
    // x, y, z, jobid  (1 trucker, 2 taxi, 3 mechanic, 4 courier, 5 racer)
    {2440.0, -1600.0, 15.0, 1.0}, // Truck depot Grove edge
    {2500.0, -1720.0, 15.0, 2.0}, // Taxi rank Grove
    {1780.0, -2420.0, 15.0, 3.0}, // Mechanic Airport garage
    {1455.0, -1685.0, 16.0, 4.0}, // Courier Pershing bank
    {1512.0, -1600.0, 16.0, 5.0}  // Racer Downtown
};

main()
{
    print("----------------------------------");
    print(" Horizon RP - لوس سانتوس الحديثة v9");
    print(" خريطة LSME داخل اللعبة + الوظائف + الاقتصاد + السباقات");
    print("----------------------------------");
}

stock AddLamp(Float:x, Float:y, Float:z)
{
    CreateObject(1290, x, y, z, 0.0, 0.0, 0.0);
    CreateObject(18691, x, y, z + 6.2, 0.0, 0.0, 0.0);
    return 1;
}
stock AddPalm(Float:x, Float:y, Float:z, Float:rz)
{
    CreateObject(711, x, y, z, 0.0, 0.0, rz);
    return 1;
}
stock AddNeonBar(Float:x, Float:y, Float:z, Float:rz)
{
    // Neon glow bar (18691 sphere scaled by streamer? use small spheres row)
    CreateObject(18691, x, y, z, 0.0, 0.0, rz);
    return 1;
}

// ---- STRONG visual boulevards: lamp rows every ~25m on main roads ----
stock Horizon_Boulevards()
{
    // Grove Street east-west boulevard (y=-1658 / -1692)
    for (new Float:x = 2430.0; x <= 2620.0; x += 25.0)
    {
        AddLamp(x, -1658.0, 12.5);
        AddLamp(x, -1692.0, 12.5);
    }
    for (new Float:x = 2455.0; x <= 2605.0; x += 50.0)
    {
        AddPalm(x, -1658.0, 12.4, x * 0.1);
        AddPalm(x, -1692.0, 12.4, x * 0.13 + 40.0);
    }
    // Idlewood main street (y=-1780)
    for (new Float:x = 1800.0; x <= 2200.0; x += 25.0)
    {
        AddLamp(x, -1780.0, 12.8);
        if (Float:x - 1800.0 >= 0.0 && floatround(x) % 50 == 0) AddPalm(x, -1762.0, 12.7, x * 0.07);
    }
    // Airport terminal front (y=-2320)
    for (new Float:x = 1550.0; x <= 1900.0; x += 25.0)
    {
        AddLamp(x, -2320.0, 13.5);
        if (floatround(x) % 50 == 0) AddPalm(x, -2298.0, 13.4, x * 0.05);
    }
    // Pershing Square perimeter
    new Float:pp[][3] = {
        {1455.0,-1705.0,14.0},{1510.0,-1705.0,14.0},{1565.0,-1705.0,14.0},
        {1455.0,-1595.0,14.0},{1510.0,-1595.0,14.0},{1565.0,-1595.0,14.0},
        {1455.0,-1650.0,14.0},{1565.0,-1650.0,14.0}
    };
    for (new i = 0; i < sizeof(pp); i++) AddLamp(pp[i][0], pp[i][1], pp[i][2]);
    AddPalm(1475.0,-1680.0,13.9,30.0); AddPalm(1545.0,-1680.0,13.9,120.0);
    AddPalm(1475.0,-1620.0,13.9,200.0); AddPalm(1545.0,-1620.0,13.9,290.0);
    AddPalm(1510.0,-1650.0,13.9,80.0);
    // Downtown avenue lamps (1512 column)
    for (new Float:y = -1700.0; y <= -1450.0; y += 30.0)
    {
        AddLamp(1495.0, y, 15.0);
        AddLamp(1530.0, y, 15.0);
    }
    // Ganton edge
    AddLamp(2300.0,-1700.0,13.3); AddLamp(2400.0,-1700.0,13.3);
    AddPalm(2350.0,-1680.0,13.2,150.0);
    // Grove neon center row (stronger, every 12m)
    for (new Float:x = 2478.0; x <= 2580.0; x += 12.0)
        CreateObject(18691, x, -1674.0, 17.5, 0.0, 0.0, 0.0);
    return 1;
}

stock Horizon_JobObjects()
{
    // Job markers: colored glow spheres + floating labels at each job point
    new jobs = sizeof(JobPoints);
    for (new i = 0; i < jobs; i++)
    {
        new Float:x = JobPoints[i][0], Float:y = JobPoints[i][1], Float:z = JobPoints[i][2];
        CreateObject(18691, x, y, z + 1.0, 0.0, 0.0, 0.0);
    }
    Create3DTextLabel("وظيفة الشاحنات - /work", 0x00FFCCFF, 2440.0,-1600.0,17.0, 60.0);
    Create3DTextLabel("وظيفة التاكسي - /work", 0xFFFF00FF, 2500.0,-1720.0,17.0, 60.0);
    Create3DTextLabel("وظيفة الميكانيكي - /work", 0xFF9900FF, 1780.0,-2420.0,17.0, 60.0);
    Create3DTextLabel("وظيفة التوصيل - /work", 0x00CCFFFF, 1455.0,-1685.0,18.0, 60.0);
    Create3DTextLabel("سباق الشوارع - /race", 0xFF0066FF, 1512.0,-1600.0,18.0, 60.0);
    Create3DTextLabel("البنك / الصراف - /bank", 0x00FF00FF, 1445.0,-1685.0,18.0, 60.0);
    Create3DTextLabel("الكراج - /garage", 0xFFFFFF00, 1800.0,-2400.0,17.0, 60.0);
    Create3DTextLabel("الشرطة - /duty police", 0x3366FFFF, 1512.0,-1600.0,21.0, 80.0);
    Create3DTextLabel("المستشفى - /duty medic", 0xFF6666FF, 2180.0,-1200.0,18.0, 80.0);
    return 1;
}

stock Horizon_Landmarks()
{
    Create3DTextLabel("مطار لوس سانتوس الدولي", 0x00FFCCFF, 1700.0,-2300.0,22.0, 90.0);
    Create3DTextLabel("PERSHING SQUARE", 0x00FFCCFF, 1512.0,-1650.0,22.0, 80.0);
    Create3DTextLabel("GROVE STREET", 0x00FF66FF, 2508.0,-1674.0,21.0, 80.0);
    Create3DTextLabel("IDLEWOOD", 0xFFFF66FF, 2000.0,-1750.0,20.0, 80.0);
    Create3DTextLabel("DOWNTOWN LOS SANTOS", 0x00FFCCFF, 1512.0,-1545.0,24.0, 80.0);
    Create3DTextLabel("GANTON", 0xFFFF66FF, 2350.0,-1700.0,20.0, 80.0);
    Create3DTextLabel("VINEWOOD", 0xFF66FFFF, 2150.0,-1150.0,22.0, 80.0);
    Create3DTextLabel("OCEAN DOCKS", 0x00CCFFFF, 2300.0,-2500.0,20.0, 80.0);
    return 1;
}

stock Horizon_ModernCars()
{
    AddStaticVehicle(411, 2530.0,-1690.0,13.5,270.0,1,1);
    AddStaticVehicle(402, 2525.0,-1650.0,13.5,90.0,3,3);
    AddStaticVehicle(522, 2505.0,-1655.0,13.5,180.0,3,3);
    AddStaticVehicle(496, 2495.0,-1685.0,13.5,0.0,6,6);
    AddStaticVehicle(400, 2476.0,-1668.5,13.5,90.0,0,0); // moved off the player spawn point (2508,-1674)
    AddStaticVehicle(559, 2535.0,-1690.0,13.5,270.0,0,0);
    AddStaticVehicle(429, 2490.0,-1650.0,13.5,90.0,1,1);
    AddStaticVehicle(579, 1700.0,-2300.0,14.0,90.0,1,1);
    AddStaticVehicle(580, 1720.0,-2285.0,14.0,90.0,0,0);
    AddStaticVehicle(585, 1740.0,-2285.0,14.0,90.0,2,2);
    AddStaticVehicle(402, 1760.0,-2285.0,14.0,90.0,3,3);
    AddStaticVehicle(560, 1550.0,-1650.0,18.0,0.0,3,3);
    AddStaticVehicle(585, 1535.0,-1665.0,18.0,90.0,2,2);
    AddStaticVehicle(415, 1490.0,-1620.0,15.0,90.0,1,1);
    AddStaticVehicle(589, 1900.0,-1800.0,13.5,0.0,0,0);
    AddStaticVehicle(496, 1950.0,-1800.0,13.5,0.0,6,6);
    AddStaticVehicle(522, 1920.0,-1760.0,13.5,90.0,3,3);
    AddStaticVehicle(434, 1512.0,-1600.0,15.0,180.0,0,1);
    AddStaticVehicle(547, 2180.0,-1200.0,15.0,0.0,1,1);
    AddStaticVehicle(400, 2350.0,-1720.0,14.0,270.0,0,0);
    // Job vehicles parked at job points
    AddStaticVehicle(514, 2435.0,-1595.0,15.0,90.0,1,1); // Tanker trucker
    AddStaticVehicle(420, 2495.0,-1715.0,15.0,180.0,6,6); // Taxi
    AddStaticVehicle(525, 1775.0,-2415.0,15.0,0.0,3,3); // Towtruck mechanic
    AddStaticVehicle(498, 1450.0,-1680.0,16.0,90.0,0,0); // Boxville courier
    AddStaticVehicle(451, 1505.0,-1595.0,16.0,0.0,1,1); // Turismo racer start
    AddStaticVehicle(596, 1518.0,-1610.0,16.0,180.0,1,1); // Police cruiser
    AddStaticVehicle(416, 2175.0,-1195.0,15.0,90.0,0,0); // Ambulance
    return 1;
}

stock Horizon_Icons(playerid)
{
    SetPlayerMapIcon(playerid, 1, 1700.0,-2300.0,14.0, 57, 0, MAPICON_GLOBAL);
    SetPlayerMapIcon(playerid, 2, 1512.0,-1600.0,15.0, 30, 0, MAPICON_GLOBAL);
    SetPlayerMapIcon(playerid, 3, 2180.0,-1200.0,15.0, 22, 0, MAPICON_GLOBAL);
    SetPlayerMapIcon(playerid, 4, 1455.0,-1685.0,15.0, 52, 0, MAPICON_GLOBAL);
    SetPlayerMapIcon(playerid, 5, 2508.0,-1674.0,15.0, 62, 0, MAPICON_GLOBAL);
    SetPlayerMapIcon(playerid, 6, 1800.0,-2400.0,14.0, 27, 0, MAPICON_GLOBAL);
    SetPlayerMapIcon(playerid, 7, 1900.0,-1800.0,14.0, 10, 0, MAPICON_GLOBAL);
    SetPlayerMapIcon(playerid, 8, 2400.0,-1750.0,14.0, 54, 0, MAPICON_GLOBAL);
    SetPlayerMapIcon(playerid, 9, 2560.0,-1660.0,14.0, 63, 0, MAPICON_GLOBAL);
    SetPlayerMapIcon(playerid, 10, 1750.0,-2300.0,14.0, 55, 0, MAPICON_GLOBAL);
    SetPlayerMapIcon(playerid, 11, 2440.0,-1600.0,15.0, 50, 0, MAPICON_GLOBAL);
    SetPlayerMapIcon(playerid, 12, 2500.0,-1720.0,15.0, 56, 0, MAPICON_GLOBAL);
    return 1;
}

stock JobName(jobid)
{
    new s[32];
    switch (jobid)
    {
        case 1: s = "Trucker";
        case 2: s = "Taxi Driver";
        case 3: s = "Mechanic";
        case 4: s = "Courier";
        case 5: s = "Street Racer";
        default: s = "None";
    }
    return s;
}


// ---- NPC CHARACTERS (pedestrians standing/walking in city) ----
// Uses CreateActor (SA-MP 0.3.7) - mobile safe, no NPC bots needed.
new g_NPCs[12];
stock Horizon_Characters()
{
    // Grove Street life
    g_NPCs[0] = CreateActor(105, 2495.0,-1660.0,13.5, 90.0);
    g_NPCs[1] = CreateActor(7,   2520.0,-1690.0,13.5, 270.0);
    g_NPCs[2] = CreateActor(120, 2545.0,-1665.0,13.5, 180.0);
    // Pershing Square people
    g_NPCs[3] = CreateActor(93,  1500.0,-1650.0,15.0, 0.0);
    g_NPCs[4] = CreateActor(64,  1525.0,-1640.0,15.0, 180.0);
    g_NPCs[5] = CreateActor(205, 1490.0,-1670.0,15.0, 90.0);
    // Downtown workers
    g_NPCs[6] = CreateActor(280, 1512.0,-1580.0,17.0, 0.0);   // police officer
    g_NPCs[7] = CreateActor(277, 2180.0,-1200.0,16.0, 90.0);  // medic at hospital
    // Airport staff + travellers
    g_NPCs[8] = CreateActor(61,  1700.0,-2300.0,15.0, 180.0);
    g_NPCs[9] = CreateActor(33,  1750.0,-2290.0,15.0, 270.0);
    // Idlewood locals
    g_NPCs[10] = CreateActor(112, 1950.0,-1780.0,13.5, 90.0);
    g_NPCs[11] = CreateActor(155, 2050.0,-1760.0,13.5, 0.0);
    for (new i = 0; i < 12; i++) if (IsValidActor(g_NPCs[i])) SetActorInvulnerable(g_NPCs[i], true);
    Create3DTextLabel("مواطنو Horizon", 0xFFFFFFAA, 2510.0,-1674.0,19.0, 50.0);
    return 1;
}
stock Horizon_MoveNPCs()
{
    // Gentle idle rotation so characters feel alive (called periodically via timer below is not needed; actors face city)
    for (new i = 0; i < 12; i++)
    {
        if (IsValidActor(g_NPCs[i]))
        {
            new Float:x, Float:y, Float:z, Float:a;
            GetActorPos(g_NPCs[i], x, y, z);
            GetActorFacingAngle(g_NPCs[i], a);
            SetActorFacingAngle(g_NPCs[i], a + 0.5);
        }
    }
    return 1;
}
forward Horizon_NPCTick();
public Horizon_NPCTick() { Horizon_MoveNPCs(); return 1; }

forward ForceAirportSpawn(playerid);
public ForceAirportSpawn(playerid)
{
    if (!IsPlayerConnected(playerid)) return 1;
    SetPlayerInterior(playerid, 0);
    SetPlayerVirtualWorld(playerid, 0);
    SetPlayerPos(playerid, 1685.0, -2330.0, 14.0);
    SetPlayerVelocity(playerid, 0.0, 0.0, 0.0);
    SetPlayerFacingAngle(playerid, 90.0);
    TogglePlayerControllable(playerid, 1);
    return 1;
}

public OnGameModeInit()
{
    g_SQL = mysql_connect_file(MYSQL_CONFIG_FILE);
    if (g_SQL == MYSQL_INVALID_HANDLE) print("[MYSQL] Connection failed.");
    else
    {
        mysql_tquery(g_SQL, "CREATE TABLE IF NOT EXISTS accounts (name VARCHAR(24) PRIMARY KEY, admin_level INT NOT NULL DEFAULT 0, activated TINYINT NOT NULL DEFAULT 0, money INT NOT NULL DEFAULT 5000, skin INT NOT NULL DEFAULT 0, job INT NOT NULL DEFAULT 0, wanted INT NOT NULL DEFAULT 0, pos_x FLOAT NOT NULL DEFAULT 1685, pos_y FLOAT NOT NULL DEFAULT -2330, pos_z FLOAT NOT NULL DEFAULT 14, pos_a FLOAT NOT NULL DEFAULT 90, updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP)");
        mysql_tquery(g_SQL, "INSERT INTO accounts (name, admin_level, activated) VALUES ('Abu_Akrab', 5, 1) ON DUPLICATE KEY UPDATE admin_level=5, activated=1");
        print("[MYSQL] Horizon RP database connected.");
    }
    SetGameModeText("Horizon RP - لوس سانتوس الحديثة");
    UsePlayerPedAnims();
    EnableStuntBonusForAll(0);
    DisableInteriorEnterExits();
    ManualVehicleEngineAndLights();
    print("----------------------------------");
    print(" HORIZON RP - لوس سانتوس الحديثة");
    print(" خريطة LSME + الشوارع + الوظائف + السباقات + البنك");
    print("----------------------------------");
    SetWeather(0);
    SetWorldTime(16);
    Horizon_ModernCars();
    // Keep the stock GTA map collision clean on SA-MP Mobile.
    // Decorative object layers were disabled because they caused z-fighting and
    // collision glitches over the original airport/Los Santos ground.
    SetTimer("Horizon_NPCTick", 2000, true);
    SetTimer("SaveAllPlayers", 60000, true);
    AddPlayerClass(0,   1685.0,-2330.0,14.0,90.0,0,0,0,0,0,0);
    AddPlayerClass(105, 1685.0,-2330.0,14.0,90.0,0,0,0,0,0,0);
    AddPlayerClass(7,   1685.0,-2330.0,14.0,90.0,0,0,0,0,0,0);
    AddPlayerClass(280, 1512.0,-1600.0,17.0,0.0,0,0,0,0,0,0);
    AddPlayerClass(277, 2180.0,-1200.0,16.0,0.0,0,0,0,0,0,0);
    return 1;
}

public OnPlayerConnect(playerid)
{
    g_PlayerJob[playerid] = 0;
    g_WantedLevel[playerid] = 0;
    g_RaceStage[playerid] = 0;
    g_RaceTimer[playerid] = 0;
    g_DutyFaction[playerid] = 0;
    g_AdminLevel[playerid] = 0;
    g_DataLoaded[playerid] = false;
    g_Activated[playerid] = false;
    if (IsServerOwner(playerid)) { g_AdminLevel[playerid] = 5; g_Activated[playerid] = true; }
    else LoadPlayerData(playerid);
    SetSpawnInfo(playerid, 0, 0, 1685.0,-2330.0,14.0,90.0,0,0,0,0,0,0);
    Horizon_Icons(playerid);
    new name[MAX_PLAYER_NAME], msg[96];
    GetPlayerName(playerid, name, sizeof(name));
    format(msg, sizeof(msg), "* %s انضم إلى Horizon RP.", name);
    SendClientMessageToAll(0x33CCFFFF, msg);
    SendClientMessage(playerid, 0x00FF00FF, "أهلاً بك في Horizon RP - لوس سانتوس الحديثة!");
    SendClientMessage(playerid, 0xFFFFFFFF, "اكتب /help لعرض الوظائف والبنك والسباقات والكراج والفصائل.");
    if (IsServerOwner(playerid)) SendClientMessage(playerid, 0xFFD700FF, "تم تفعيل صلاحيات صاحب السيرفر لك: Abu_Akrab.");
    return 1;
}

public OnPlayerDisconnect(playerid, reason)
{
    new name[MAX_PLAYER_NAME], msg[96];
    GetPlayerName(playerid, name, sizeof(name));
    format(msg, sizeof(msg), "* %s left the server.", name);
    SendClientMessageToAll(0xAAAAAAFF, msg);
    SavePlayerData(playerid);
    return 1;
}

public OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    if (dialogid == ACTIVATION_DIALOG)
    {
        if (!response) { SetTimerEx("KickUnactivated", 500, false, "i", playerid); return 1; }
        new currentName[MAX_PLAYER_NAME];
        GetPlayerName(playerid, currentName, sizeof(currentName));
        if (strcmp(inputtext, currentName, false) != 0)
        {
            SendClientMessage(playerid, 0xFF6666FF, "اكتب اسمك الحالي نفسه بالضبط حتى يتم التفعيل.");
            ShowActivationDialog(playerid);
            return 1;
        }
        CheckPlayerActivation(playerid, inputtext);
        return 1;
    }
    if (dialogid == ACTIVATE_DIALOG)
    {
        if (!response) return 1;
        if (!strcmp(inputtext, ADMIN_ACTIVATION_CODE, false))
        {
            g_AdminLevel[playerid] = 1;
            SavePlayerData(playerid);
            SendClientMessage(playerid, 0x00FF00FF, "تم تفعيل رتبة الأدمن بنجاح.");
            ShowAdminPanel(playerid);
        }
        else SendClientMessage(playerid, 0xFF6666FF, "رمز التفعيل غير صحيح.");
        return 1;
    }
    if (dialogid == ADMIN_DIALOG)
    {
        if (!response || g_AdminLevel[playerid] < 1) return 1;
        switch (listitem)
        {
            case 0: { SetPlayerPos(playerid, 1685.0, -2330.0, 14.0); SetPlayerFacingAngle(playerid, 90.0); SendClientMessage(playerid, 0x00FF00FF, "تم نقلك إلى نقطة المطار الآمنة."); }
            case 1: { SetPlayerHealth(playerid, 100.0); SetPlayerArmour(playerid, 100.0); SendClientMessage(playerid, 0x00FF00FF, "تمت استعادة الصحة والدرع."); }
            case 2: { GivePlayerMoney(playerid, 10000); SendClientMessage(playerid, 0x00FF00FF, "تمت إضافة 10000$."); }
            case 3: { SavePlayerData(playerid); SendClientMessage(playerid, 0x00FF00FF, "تم حفظ بياناتك بنجاح."); }
        }
        return 1;
    }
    return 0;
}

public OnPlayerRequestClass(playerid, classid)
{
    SetPlayerPos(playerid, 1685.0,-2330.0,14.0);
    SetPlayerFacingAngle(playerid, 90.0);
    SetPlayerCameraPos(playerid, 1678.0,-2322.0,19.0);
    SetPlayerCameraLookAt(playerid, 1685.0,-2330.0,14.0);
    return 1;
}

public OnPlayerSpawn(playerid)
{
    SetPlayerInterior(playerid, 0);
    SetPlayerVirtualWorld(playerid, 0);
    SetPlayerPos(playerid, 1685.0, -2330.0, 14.0);
    SetPlayerVelocity(playerid, 0.0, 0.0, 0.0);
    TogglePlayerControllable(playerid, 0);
    SetTimerEx("ForceAirportSpawn", 1800, false, "i", playerid);
    SetPlayerHealth(playerid, 100.0);
    SetPlayerArmour(playerid, 0.0);
    if (GetPlayerMoney(playerid) < 5000) GivePlayerMoney(playerid, 5000);
    SetPlayerWeather(playerid, 0);
    SetPlayerTime(playerid, 16, 0);
    if (g_AdminLevel[playerid] > 0 && g_Activated[playerid]) ShowAdminPanel(playerid);
    else if (!g_Activated[playerid]) ShowActivationDialog(playerid);
    SendClientMessage(playerid, 0xFFD9A0AA, "HORIZON RP v5 - تم الظهور في مطار لوس سانتوس الدولي.");
    SendClientMessage(playerid, 0xFFFFFFFF, "اذهب إلى علامة الوظيفة المضيئة واكتب /work أو /race للبدء!");
    return 1;
}

public OnPlayerEnterCheckpoint(playerid)
{
    if (g_RaceStage[playerid] > 0)
    {
        g_RaceStage[playerid]++;
        new total = sizeof(RaceCP);
        if (g_RaceStage[playerid] >= total)
        {
            new reward = 5000;
            GivePlayerMoney(playerid, reward);
            SendClientMessage(playerid, 0x00FF00FF, "انتهى السباق! ربحت $5000. اكتب /race لإعادة السباق.");
            g_RaceStage[playerid] = 0;
            DisablePlayerCheckpoint(playerid);
            return 1;
        }
        new s = g_RaceStage[playerid];
        SetPlayerCheckpoint(playerid, RaceCP[s][0], RaceCP[s][1], RaceCP[s][2], 8.0);
        new msg[64];
        format(msg, sizeof(msg), "Checkpoint %d/%d - keep going!", s+1, total);
        SendClientMessage(playerid, 0xFFFF00FF, msg);
    }
    return 1;
}

public OnPlayerCommandText(playerid, cmdtext[])
{
    new msg[160];
    if (!strcmp(cmdtext, "/admin", true))
    {
        if (g_AdminLevel[playerid] < 1) { SendClientMessage(playerid, 0xFF6666FF, "ليس لديك رتبة أدمن."); return 1; }
        ShowAdminPanel(playerid);
        return 1;
    }
    if (!strcmp(cmdtext, "/activate", true))
    {
        if (IsServerOwner(playerid)) { g_AdminLevel[playerid] = 5; SendClientMessage(playerid, 0xFFD700FF, "أنت صاحب السيرفر ومفعّل تلقائياً."); return 1; }
        ShowPlayerDialog(playerid, ACTIVATE_DIALOG, DIALOG_STYLE_INPUT, "تفعيل رتبة الأدمن", "أدخل رمز التفعيل الذي استلمته من صاحب السيرفر:", "تفعيل", "إلغاء");
        return 1;
    }
    if (!strcmp(cmdtext, "/save", true))
    {
        SavePlayerData(playerid);
        SendClientMessage(playerid, 0x00FF00FF, "تم حفظ بياناتك.");
        return 1;
    }
    // ---------- HELP ----------
    if (!strcmp(cmdtext, "/help", true) || !strcmp(cmdtext, "/commands", true))
    {
        SendClientMessage(playerid, 0xFFFF00FF, "=== أوامر HORIZON RP ===");
        SendClientMessage(playerid, 0xFFFFFFFF, "/work (at job point) /stopwork /job /stats /pay <id> <amount>");
        SendClientMessage(playerid, 0xFFFFFFFF, "/bank /atm /garage /race /duty police|medic /arrest /healme");
        SendClientMessage(playerid, 0xFFFFFFFF, "/car /fixcar /goto <place> /pos /time <hour> /weather <id> /wanted");
        SendClientMessage(playerid, 0xFFFFFFFF, "الوظائف: شاحنات $2500 | تاكسي $1500 | ميكانيكي $2000 | توصيل $1800 | سباق $5000");
        return 1;
    }
    // ---------- JOB SYSTEM ----------
    if (!strcmp(cmdtext, "/work", true))
    {
        new Float:x, Float:y, Float:z;
        GetPlayerPos(playerid, x, y, z);
        new found = 0;
        for (new i = 0; i < sizeof(JobPoints); i++)
        {
            if (floatabs(x - JobPoints[i][0]) < 12.0 && floatabs(y - JobPoints[i][1]) < 12.0)
            {
                g_PlayerJob[playerid] = floatround(JobPoints[i][3]);
                found = 1;
                new pay = 1500;
                if (g_PlayerJob[playerid] == 1) pay = 2500;
                else if (g_PlayerJob[playerid] == 2) pay = 1500;
                else if (g_PlayerJob[playerid] == 3) pay = 2000;
                else if (g_PlayerJob[playerid] == 4) pay = 1800;
                else if (g_PlayerJob[playerid] == 5) pay = 0;
                if (pay > 0)
                {
                    GivePlayerMoney(playerid, pay);
                    format(msg, sizeof(msg), "بدأت الوظيفة: %s - حصلت على $%d. اكتب /stopwork للإنهاء.", JobName(g_PlayerJob[playerid]), pay);
                    SendClientMessage(playerid, 0x00FF00FF, msg);
                    // Give job vehicle near player
                    new vehmodel = 411;
                    if (g_PlayerJob[playerid] == 1) vehmodel = 514;
                    else if (g_PlayerJob[playerid] == 2) vehmodel = 420;
                    else if (g_PlayerJob[playerid] == 3) vehmodel = 525;
                    else if (g_PlayerJob[playerid] == 4) vehmodel = 498;
                    else if (g_PlayerJob[playerid] == 5) vehmodel = 451;
                    new Float:a; GetPlayerFacingAngle(playerid, a);
                    new v = CreateVehicle(vehmodel, x + 3.0, y, z + 0.5, a, -1, -1, 600);
                    PutPlayerInVehicle(playerid, v, 0);
                }
                else
                {
                    SendClientMessage(playerid, 0xFFFF00FF, "تم اختيار السباق! اكتب /race لبدء سباق الشوارع.");
                }
                break;
            }
        }
        if (!found) SendClientMessage(playerid, 0xFF6666FF, "أنت لست عند نقطة وظيفة. اذهب إلى علامة مضيئة.");
        return 1;
    }
    if (!strcmp(cmdtext, "/stopwork", true))
    {
        format(msg, sizeof(msg), "انتهت الوظيفة. الوظيفة السابقة: %s", JobName(g_PlayerJob[playerid]));
        SendClientMessage(playerid, 0xFFFF00FF, msg);
        g_PlayerJob[playerid] = 0;
        return 1;
    }
    if (!strcmp(cmdtext, "/job", true))
    {
        format(msg, sizeof(msg), "وظيفتك: %s | اذهب إلى العلامة المناسبة لبدء العمل.", JobName(g_PlayerJob[playerid]));
        SendClientMessage(playerid, 0xFFFFFFFF, msg);
        return 1;
    }
    // ---------- RACE ----------
    if (!strcmp(cmdtext, "/race", true))
    {
        g_PlayerJob[playerid] = 5;
        g_RaceStage[playerid] = 1;
        SetPlayerCheckpoint(playerid, RaceCP[1][0], RaceCP[1][1], RaceCP[1][2], 8.0);
        SendClientMessage(playerid, 0xFF0066FF, "بدأ سباق الشوارع! اتبع نقاط التحقق الحمراء عبر لوس سانتوس. الجائزة = $5000");
        return 1;
    }
    if (!strcmp(cmdtext, "/stoprace", true))
    {
        g_RaceStage[playerid] = 0;
        DisablePlayerCheckpoint(playerid);
        SendClientMessage(playerid, 0xFFFF00FF, "تم إلغاء السباق.");
        return 1;
    }
    // ---------- BANK / ECONOMY ----------
    if (!strcmp(cmdtext, "/bank", true) || !strcmp(cmdtext, "/atm", true))
    {
        new money = GetPlayerMoney(playerid);
        format(msg, sizeof(msg), "BANK: Your cash is $%d. You are at Pershing Bank. Earn more with /work and /race!", money);
        SendClientMessage(playerid, 0x00FF00FF, msg);
        return 1;
    }
    if (!strcmp(cmdtext, "/pay", true, 4))
    {
        new pid, amount;
        // manual parse
        new tmp[32];
        if (cmdtext[4] == ' ')
        {
            // parse /pay <id> <amount>
            new idx = 5, n = 0;
            while (cmdtext[idx] != 0 && cmdtext[idx] != ' ' && n < 31) { tmp[n++] = cmdtext[idx]; idx++; }
            tmp[n] = 0; pid = strval(tmp);
            while (cmdtext[idx] == ' ') idx++;
            amount = strval(cmdtext[idx]);
            if (amount <= 0) { SendClientMessage(playerid, 0xFF6666FF, "الاستخدام: /pay <id> <amount>"); return 1; }
            if (GetPlayerMoney(playerid) < amount) { SendClientMessage(playerid, 0xFF6666FF, "لا يوجد مال كافٍ."); return 1; }
            if (!IsPlayerConnected(pid)) { SendClientMessage(playerid, 0xFF6666FF, "اللاعب غير متصل."); return 1; }
            GivePlayerMoney(playerid, -amount);
            GivePlayerMoney(pid, amount);
            format(msg, sizeof(msg), "You paid $%d to player %d.", amount, pid);
            SendClientMessage(playerid, 0x00FF00FF, msg);
            format(msg, sizeof(msg), "You received $%d from player %d.", amount, playerid);
            SendClientMessage(pid, 0x00FF00FF, msg);
            return 1;
        }
        SendClientMessage(playerid, 0xFFFF00FF, "الاستخدام: /pay <id> <amount>");
        return 1;
    }
    if (!strcmp(cmdtext, "/stats", true))
    {
        new money = GetPlayerMoney(playerid);
        format(msg, sizeof(msg), "STATS | Cash: $%d | Job: %s | Wanted: %d | Faction: %s", money, JobName(g_PlayerJob[playerid]), g_WantedLevel[playerid], (g_DutyFaction[playerid]==1?"Police":(g_DutyFaction[playerid]==2?"Medic":"Civilian")));
        SendClientMessage(playerid, 0xFFFFFFFF, msg);
        return 1;
    }
    // ---------- GARAGE / VEHICLES ----------
    if (!strcmp(cmdtext, "/garage", true))
    {
        new Float:x, Float:y, Float:z, Float:a;
        GetPlayerPos(playerid, x, y, z); GetPlayerFacingAngle(playerid, a);
        new v = CreateVehicle(411, x + 3.0, y, z + 0.5, a, -1, -1, 600);
        PutPlayerInVehicle(playerid, v, 0);
        SendClientMessage(playerid, 0x00FF00FF, "الكراج: تم استدعاء سيارة Infernus لك.");
        return 1;
    }
    if (!strcmp(cmdtext, "/car", true))
    {
        new Float:x, Float:y, Float:z, Float:a;
        GetPlayerPos(playerid, x, y, z); GetPlayerFacingAngle(playerid, a);
        new v = CreateVehicle(411, x + 2.0, y, z + 0.5, a, -1, -1, 300);
        PutPlayerInVehicle(playerid, v, 0);
        SendClientMessage(playerid, 0x00FF00FF, "تم استدعاء السيارة.");
        return 1;
    }
    if (!strcmp(cmdtext, "/fixcar", true))
    {
        new v = GetPlayerVehicleID(playerid);
        if (v == 0) { SendClientMessage(playerid, 0xFF6666FF, "You are not in a vehicle."); return 1; }
        RepairVehicle(v);
        SendClientMessage(playerid, 0x00FF00FF, "تم إصلاح المركبة. (خدمة الميكانيكي)");
        return 1;
    }
    // ---------- FACTIONS ----------
    if (!strcmp(cmdtext, "/duty", true, 5))
    {
        if (strfind(cmdtext, "police", true) != -1)
        {
            g_DutyFaction[playerid] = 1;
            SetPlayerSkin(playerid, 280);
            SetPlayerColor(playerid, 0x3366FFFF);
            SendClientMessage(playerid, 0x3366FFFF, "POLICE DUTY ON. Use /arrest <id> to arrest wanted players.");
            return 1;
        }
        if (strfind(cmdtext, "medic", true) != -1)
        {
            g_DutyFaction[playerid] = 2;
            SetPlayerSkin(playerid, 277);
            SetPlayerColor(playerid, 0xFF6666FF);
            SendClientMessage(playerid, 0xFF6666FF, "تم تفعيل خدمة الإسعاف. استخدم /healme لعلاج اللاعبين القريبين.");
            return 1;
        }
        if (strfind(cmdtext, "off", true) != -1)
        {
            g_DutyFaction[playerid] = 0;
            SetPlayerColor(playerid, 0xFFFFFFFF);
            SendClientMessage(playerid, 0xFFFF00FF, "تم إيقاف الخدمة. أنت مواطن الآن.");
            return 1;
        }
        SendClientMessage(playerid, 0xFFFF00FF, "الاستخدام: /duty police | medic | off");
        return 1;
    }
    if (!strcmp(cmdtext, "/arrest", true, 7))
    {
        if (g_DutyFaction[playerid] != 1) { SendClientMessage(playerid, 0xFF6666FF, "القبض متاح للشرطة أثناء الخدمة فقط. فعّل /duty police أولاً."); return 1; }
        new tmp[16]; new idx = 8, n = 0;
        while (cmdtext[idx] != 0 && n < 15) { tmp[n++] = cmdtext[idx]; idx++; }
        tmp[n] = 0;
        new tid = strval(tmp);
        if (!IsPlayerConnected(tid)) { SendClientMessage(playerid, 0xFF6666FF, "Usage: /arrest <playerid>"); return 1; }
        if (g_WantedLevel[tid] <= 0) { SendClientMessage(playerid, 0xFFFF00FF, "That player is not wanted."); return 1; }
        g_WantedLevel[tid] = 0;
        SetPlayerWantedLevel(tid, 0);
        GivePlayerMoney(playerid, 1000);
        format(msg, sizeof(msg), "You arrested player %d and earned $1000 bonus.", tid);
        SendClientMessage(playerid, 0x00FF00FF, msg);
        SendClientMessage(tid, 0xFF6666FF, "You were arrested by police! Wanted cleared.");
        return 1;
    }
    if (!strcmp(cmdtext, "/wanted", true))
    {
        format(msg, sizeof(msg), "Your wanted level: %d. Rob banks / race illegally to get wanted!", g_WantedLevel[playerid]);
        SendClientMessage(playerid, 0xFFFF00FF, msg);
        return 1;
    }
    if (!strcmp(cmdtext, "/healme", true))
    {
        SetPlayerHealth(playerid, 100.0);
        SendClientMessage(playerid, 0x00FF00FF, "تمت استعادة الصحة إلى 100.");
        return 1;
    }
    if (!strcmp(cmdtext, "/heal", true))
    {
        SetPlayerHealth(playerid, 100.0);
        SendClientMessage(playerid, 0x00FF00FF, "تمت استعادة الصحة.");
        return 1;
    }
    // ---------- GOTO / UTIL ----------
    if (!strcmp(cmdtext, "/goto", true, 5))
    {
        if (strfind(cmdtext, "airport", true) != -1) { SetPlayerPos(playerid, 1700.0,-2290.0,14.0); SetPlayerFacingAngle(playerid,90.0); SendClientMessage(playerid,0x00FF00FF,"تم نقلك إلى المطار."); return 1; }
        if (strfind(cmdtext, "pershing", true) != -1) { SetPlayerPos(playerid,1512.0,-1640.0,17.0); SetPlayerFacingAngle(playerid,180.0); SendClientMessage(playerid,0x00FF00FF,"تم نقلك إلى ساحة Pershing."); return 1; }
        if (strfind(cmdtext, "idlewood", true) != -1) { SetPlayerPos(playerid,1900.0,-1790.0,15.0); SetPlayerFacingAngle(playerid,90.0); SendClientMessage(playerid,0x00FF00FF,"تم نقلك إلى Idlewood."); return 1; }
        if (strfind(cmdtext, "downtown", true) != -1) { SetPlayerPos(playerid,1512.0,-1545.0,20.0); SetPlayerFacingAngle(playerid,0.0); SendClientMessage(playerid,0x00FF00FF,"تم نقلك إلى وسط المدينة."); return 1; }
        if (strfind(cmdtext, "grove", true) != -1) { SetPlayerPos(playerid,2508.3367,-1673.90,15.0); SetPlayerFacingAngle(playerid,135.0); SendClientMessage(playerid,0x00FF00FF,"تم نقلك إلى شارع Grove."); return 1; }
        if (strfind(cmdtext, "vinewood", true) != -1) { SetPlayerPos(playerid,2150.0,-1150.0,20.0); SendClientMessage(playerid,0x00FF00FF,"تم نقلك إلى Vinewood."); return 1; }
        if (strfind(cmdtext, "hospital", true) != -1) { SetPlayerPos(playerid,2180.0,-1200.0,17.0); SendClientMessage(playerid,0x00FF00FF,"تم نقلك إلى المستشفى."); return 1; }
        SendClientMessage(playerid,0xFFFF00FF,"الاستخدام: /goto airport | pershing | idlewood | downtown | grove | vinewood | hospital");
        return 1;
    }
    if (!strcmp(cmdtext, "/time", true, 5) || !strcmp(cmdtext, "/weather", true, 8))
    {
        SendClientMessage(playerid, 0xFFFF00FF, "الطقس والوقت ثابتان من إدارة السيرفر ولا يمكن للاعب تغييرهما.");
        return 1;
    }
    if (!strcmp(cmdtext, "/pos", true))
    {
        new Float:x, Float:y, Float:z, Float:a;
        GetPlayerPos(playerid, x, y, z); GetPlayerFacingAngle(playerid, a);
        format(msg, sizeof(msg), "الموقع: %.2f، %.2f، %.2f الاتجاه: %.1f", x, y, z, a);
        SendClientMessage(playerid, 0xFFFFFFFF, msg);
        return 1;
    }
    return 0;
}
