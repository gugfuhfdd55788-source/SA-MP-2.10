// ============================================================
// HORIZON RP v10 - Original Los Santos
// - Stock San Andreas map only: no custom objects, no streamer plugin,
//   no filterscripts (the LA/Vegas layer and boulevard objects are gone).
// - Spawn / respawn at Los Santos International Airport.
// - Vehicles use the original game parking spots (horizon_vehicles.inc).
// - Job points, race and /goto places sit on verified stock positions.
// - Balanced economy: jobs pay on delivery, cars and healing cost money.
// - Animation menu (/anims) and walking styles (/walk).
// ============================================================
#include <a_samp>
#include "horizon_vehicles.inc"

#define COL_WHITE   0xFFFFFFFF
#define COL_GREEN   0x33DD66FF
#define COL_RED     0xFF6666FF
#define COL_YELLOW  0xFFDD33FF
#define COL_BLUE    0x33AAFFFF
#define COL_GREY    0xAAAAAAFF

// Default character: the bald one. Change this number to use another skin.
#define DEFAULT_SKIN    112

// Airport spawn (arrivals road in front of the terminal)
#define SPAWN_X     1642.0900
#define SPAWN_Y     -2335.2700
#define SPAWN_Z     13.5469
#define SPAWN_A     0.0

// ---- economy (one place to balance everything) ----
#define START_MONEY     3000
#define CAR_PRICE       400
#define CAR_COOLDOWN    60      // seconds between /car
#define FIX_PRICE       250
#define HEAL_PRICE      200
#define RACE_FEE        500
#define RACE_PRIZE      2500
#define ARREST_BONUS    800
#define DEATH_FEE       150
#define PAY_BASE        250
#define PAY_PER_100M    45      // per 100 metres driven to the destination
#define PAY_MAX         1800

#define DIALOG_HELP     100
#define DIALOG_ANIMS    101
#define DIALOG_WALK     102
#define DIALOG_GOTO     103
#define DIALOG_SETTINGS 104

#define JOB_NONE        0
#define JOB_TRUCKER     1
#define JOB_TAXI        2
#define JOB_MECHANIC    3
#define JOB_COURIER     4

enum E_JOB
{
    Float:jX, Float:jY, Float:jZ,
    jVeh,
    jBonus,          // percent added on top of the distance pay
    jIcon,
    jName[24]
}
// All four points are original parking spots of the matching stock vehicle.
new JobInfo[][E_JOB] = {
    {0.0, 0.0, 0.0, 0, 0, 0, "None"},
    {2196.7461, -2236.3652, 14.1486, 403, 30, 51, "Trucker"},      // Ocean Docks depot
    {1741.8000, -1859.9400, 13.2740, 420,  0, 55, "Taxi Driver"},  // Unity Station rank
    {2226.0032, -2677.0149, 13.4329, 525, 20, 27, "Mechanic"},     // Ocean Docks yard
    {1924.2328, -2123.9316, 13.6772, 414, 10, 53, "Courier"}       // El Corona
};

enum E_PLACE { Float:pX, Float:pY, Float:pZ, pName[24] }
// Delivery / fare / teleport places. Each one is a stock parking spot (valid ground).
new Places[][E_PLACE] = {
    {SPAWN_X, SPAWN_Y, SPAWN_Z, "Airport"},
    {1748.9358, -1859.9502, 13.2721, "Unity Station"},
    {1928.4520, -1795.0306, 13.4708, "Idlewood"},
    {2501.3005, -1685.7114, 13.2052, "Grove Street"},
    {2426.9795, -1241.6071, 24.0514, "East Los Santos"},
    {1991.7618, -1119.2262, 26.6329, "Glen Park"},
    {2185.0557, -1434.4803, 25.6846, "Jefferson"},
    {1145.1482, -1366.7389, 13.5456, "Market"},
    {1136.5767, -1695.5199, 13.6956, "Verona Beach"},
    {489.1148,  -1514.9581, 20.0516, "Rodeo"},
    {383.4589,  -1740.6958, 8.8571,  "Santa Maria Beach"},
    {1422.6184, -915.6990,  35.9254, "Vinewood"},
    {1248.1569, -804.1443,  83.7656, "Mulholland"},
    {1003.6659, -1054.6088, 30.6946, "Temple"},
    {2516.4746, -2452.8889, 13.6216, "Ocean Docks"},
    {2794.7859, -1464.7653, 40.1536, "East Beach"},
    {1562.0000, -1612.0000, 13.3800, "Police Station"},
    {2033.1270, -1432.2743, 17.2845, "Hospital"}
};
#define PLACE_POLICE    16
#define PLACE_HOSPITAL  17

// Street race: a loop through stock parking spots, starts at Unity Station.
new RaceRoute[] = {1, 2, 3, 4, 5, 7, 8, 1};

enum E_ANIM { aLib[16], aName[24], aLoop, aLabel[20] }
new Anims[][E_ANIM] = {
    {"BEACH",       "ParkSit_M_loop",   1, "Sit"},
    {"BEACH",       "bather",           1, "Lie down"},
    {"CRACK",       "crckidle2",        1, "Sleep"},
    {"ON_LOOKERS",  "wave_loop",        1, "Wave"},
    {"COP_AMBIENT", "Coplook_loop",     1, "Cross arms"},
    {"GANGS",       "leanIDLE",         1, "Lean"},
    {"SMOKING",     "M_smklean_loop",   1, "Smoke"},
    {"BAR",         "dnk_stndM_loop",   1, "Drink"},
    {"RAPPING",     "Laugh_01",         0, "Laugh"},
    {"GRAVEYARD",   "mrnF_loop",        1, "Cry"},
    {"PARK",        "Tai_Chi_Loop",     1, "Tai chi"},
    {"SWEET",       "Sweet_injuredloop",1, "Injured"},
    {"MEDIC",       "CPR",              0, "CPR"},
    {"ON_LOOKERS",  "Pointup_loop",     1, "Point up"},
    {"GANGS",       "prtial_gngtlkA",   1, "Talk"},
    {"GANGS",       "hndshkfa",         0, "Handshake"},
    {"PED",         "cower",            1, "Cower"},
    {"RIOT",        "RIOT_CHANT",       1, "Cheer"}
};

enum E_WALK { wName[20], wLabel[20] }
new Walks[][E_WALK] = {
    {"WALK_player",     "Normal"},
    {"WALK_civi",       "Civilian"},
    {"WALK_gang1",      "Gangster 1"},
    {"WALK_gang2",      "Gangster 2"},
    {"WALK_old",        "Old man"},
    {"WALK_fat",        "Heavy"},
    {"WALK_drunk",      "Drunk"},
    {"WALK_shuffle",    "Shuffle"},
    {"WOMAN_walknorm",  "Woman"},
    {"WOMAN_walksexy",  "Woman 2"},
    {"WALK_armed",      "Armed"},
    {"JOG_maleA",       "Jog"}
};

new g_Job[MAX_PLAYERS];
new g_JobDest[MAX_PLAYERS];          // -1 = no delivery running
new g_JobPay[MAX_PLAYERS];
new g_JobVeh[MAX_PLAYERS];
new g_Race[MAX_PLAYERS];             // 0 = not racing, else next index in RaceRoute
new g_Wanted[MAX_PLAYERS];
new g_Faction[MAX_PLAYERS];          // 0 civilian, 1 police, 2 medic
new g_Car[MAX_PLAYERS];
new g_CarTick[MAX_PLAYERS];
new g_GotStart[MAX_PLAYERS];
new g_Skin[MAX_PLAYERS];
new g_AnimLibsLoaded[MAX_PLAYERS];

main()
{
    print("----------------------------------");
    print(" Horizon RP v10 - Original Los Santos");
    print("----------------------------------");
}

stock Float:Dist2D(Float:x1, Float:y1, Float:x2, Float:y2)
{
    return floatsqroot((x1 - x2) * (x1 - x2) + (y1 - y2) * (y1 - y2));
}

stock IsNear(playerid, Float:x, Float:y, Float:range)
{
    new Float:px, Float:py, Float:pz;
    GetPlayerPos(playerid, px, py, pz);
    return (Dist2D(px, py, x, y) <= range);
}

stock TakeMoney(playerid, amount)
{
    if (GetPlayerMoney(playerid) < amount) return 0;
    GivePlayerMoney(playerid, -amount);
    return 1;
}

stock DestroyOwned(&vehicleid)
{
    if (vehicleid != 0)
    {
        DestroyVehicle(vehicleid);
        vehicleid = 0;
    }
    return 1;
}

// Puts the player inside a new vehicle at the exact spot he is standing on.
// That spot is free ground, so the car can not land in a wall, a tree or on its roof.
stock SpawnCarOnPlayer(playerid, model)
{
    new Float:x, Float:y, Float:z, Float:a;
    GetPlayerPos(playerid, x, y, z);
    GetPlayerFacingAngle(playerid, a);
    new v = CreateVehicle(model, x, y, z + 0.6, a, -1, -1, -1);
    if (v == INVALID_VEHICLE_ID) return 0;
    SetVehicleVirtualWorld(v, GetPlayerVirtualWorld(playerid));
    LinkVehicleToInterior(v, GetPlayerInterior(playerid));
    PutPlayerInVehicle(playerid, v, 0);
    return v;
}

stock StopActivity(playerid)
{
    g_JobDest[playerid] = -1;
    g_JobPay[playerid] = 0;
    g_Race[playerid] = 0;
    DisablePlayerCheckpoint(playerid);
    return 1;
}

stock NextDelivery(playerid)
{
    new Float:x, Float:y, Float:z;
    GetPlayerPos(playerid, x, y, z);
    new dest, tries = 0;
    // pick a place that is not right next to the player
    do { dest = random(sizeof(Places) - 2); tries++; }
    while (Dist2D(x, y, Places[dest][pX], Places[dest][pY]) < 350.0 && tries < 20);

    new Float:d = Dist2D(x, y, Places[dest][pX], Places[dest][pY]);
    new pay = PAY_BASE + floatround(d / 100.0) * PAY_PER_100M;
    pay += (pay * JobInfo[g_Job[playerid]][jBonus]) / 100;
    if (pay > PAY_MAX) pay = PAY_MAX;

    g_JobDest[playerid] = dest;
    g_JobPay[playerid] = pay;
    SetPlayerCheckpoint(playerid, Places[dest][pX], Places[dest][pY], Places[dest][pZ], 7.0);

    new msg[128];
    format(msg, sizeof(msg), "%s: drive to %s (%d m). Pay on arrival: $%d", JobInfo[g_Job[playerid]][jName], Places[dest][pName], floatround(d), pay);
    SendClientMessage(playerid, COL_YELLOW, msg);
    return 1;
}

stock PlayAnim(playerid, index)
{
    if (IsPlayerInAnyVehicle(playerid)) return SendClientMessage(playerid, COL_RED, "Leave the vehicle first.");
    ApplyAnimation(playerid, Anims[index][aLib], Anims[index][aName], 4.1, Anims[index][aLoop], 0, 0, Anims[index][aLoop], 0, 1);
    if (Anims[index][aLoop]) SendClientMessage(playerid, COL_GREY, "Type /stopanim to stop.");
    return 1;
}

stock PreloadAnimLibs(playerid)
{
    // An animation library does nothing the first time it is used unless it was loaded before.
    new libs[][] = {"PED","BEACH","CRACK","ON_LOOKERS","COP_AMBIENT","GANGS","SMOKING","BAR","RAPPING","GRAVEYARD","PARK","SWEET","MEDIC","RIOT"};
    for (new i = 0; i < sizeof(libs); i++) ApplyAnimation(playerid, libs[i], "null", 0.0, 0, 0, 0, 0, 0, 0);
    return 1;
}

stock ShowHelp(playerid)
{
    new text[900];
    strcat(text, "{FFDD33}Jobs{FFFFFF}\n");
    strcat(text, "/work at a job point (truck, taxi, tow truck, courier)\n");
    strcat(text, "/stopwork  /job  /stats  /pay <id> <amount>\n\n");
    strcat(text, "{FFDD33}Character{FFFFFF}\n");
    strcat(text, "/anims  /stopanim  /walk  /handsup  /dance <1-4>  /skin <id>\n\n");
    strcat(text, "{FFDD33}City{FFFFFF}\n");
    strcat(text, "/goto  /car ($400)  /fixcar ($250)  /heal ($200)  /race ($500 entry)\n\n");
    strcat(text, "{FFDD33}Factions{FFFFFF}\n");
    strcat(text, "/duty police | medic | off  /su <id>  /arrest <id>  /wanted");
    ShowPlayerDialog(playerid, DIALOG_HELP, DIALOG_STYLE_MSGBOX, "Horizon RP", text, "OK", "");
    return 1;
}

public OnGameModeInit()
{
    SetGameModeText("Horizon RP v10");
    UsePlayerPedAnims();
    EnableStuntBonusForAll(0);
    DisableInteriorEnterExits();
    ShowPlayerMarkers(PLAYER_MARKERS_MODE_STREAMED);
    ShowNameTags(1);
    SetNameTagDrawDistance(40.0);
    SetWeather(1);
    SetWorldTime(12);

    new count = Horizon_StockVehicles();
    printf(" %d stock Los Santos vehicles created", count);

    for (new i = 1; i < sizeof(JobInfo); i++)
    {
        new label[48];
        format(label, sizeof(label), "%s job\n/work", JobInfo[i][jName]);
        Create3DTextLabel(label, COL_YELLOW, JobInfo[i][jX], JobInfo[i][jY], JobInfo[i][jZ] + 1.8, 35.0, 0, 1);
    }
    Create3DTextLabel("Police\n/duty police", COL_BLUE, Places[PLACE_POLICE][pX], Places[PLACE_POLICE][pY], Places[PLACE_POLICE][pZ] + 1.8, 35.0, 0, 1);
    Create3DTextLabel("Hospital\n/duty medic  /heal", COL_RED, Places[PLACE_HOSPITAL][pX], Places[PLACE_HOSPITAL][pY], Places[PLACE_HOSPITAL][pZ] + 1.8, 35.0, 0, 1);
    Create3DTextLabel("Street race\n/race", COL_GREEN, Places[1][pX], Places[1][pY], Places[1][pZ] + 2.6, 35.0, 0, 1);

    AddPlayerClass(DEFAULT_SKIN, SPAWN_X, SPAWN_Y, SPAWN_Z, SPAWN_A, 0, 0, 0, 0, 0, 0);
    return 1;
}

public OnPlayerConnect(playerid)
{
    g_Job[playerid] = JOB_NONE;
    g_JobDest[playerid] = -1;
    g_JobPay[playerid] = 0;
    g_JobVeh[playerid] = 0;
    g_Race[playerid] = 0;
    g_Wanted[playerid] = 0;
    g_Faction[playerid] = 0;
    g_Car[playerid] = 0;
    g_CarTick[playerid] = 0;
    g_GotStart[playerid] = 0;
    g_Skin[playerid] = DEFAULT_SKIN;
    g_AnimLibsLoaded[playerid] = 0;

    SetSpawnInfo(playerid, NO_TEAM, DEFAULT_SKIN, SPAWN_X, SPAWN_Y, SPAWN_Z, SPAWN_A, 0, 0, 0, 0, 0, 0);

    for (new i = 1; i < sizeof(JobInfo); i++)
        SetPlayerMapIcon(playerid, i, JobInfo[i][jX], JobInfo[i][jY], JobInfo[i][jZ], JobInfo[i][jIcon], 0, MAPICON_GLOBAL);
    SetPlayerMapIcon(playerid, 10, Places[PLACE_POLICE][pX], Places[PLACE_POLICE][pY], Places[PLACE_POLICE][pZ], 30, 0, MAPICON_GLOBAL);
    SetPlayerMapIcon(playerid, 11, Places[PLACE_HOSPITAL][pX], Places[PLACE_HOSPITAL][pY], Places[PLACE_HOSPITAL][pZ], 22, 0, MAPICON_GLOBAL);
    SetPlayerMapIcon(playerid, 12, SPAWN_X, SPAWN_Y, SPAWN_Z, 5, 0, MAPICON_GLOBAL);
    SetPlayerMapIcon(playerid, 13, Places[1][pX], Places[1][pY], Places[1][pZ], 53, 0, MAPICON_LOCAL);

    new name[MAX_PLAYER_NAME], msg[96];
    GetPlayerName(playerid, name, sizeof(name));
    format(msg, sizeof(msg), "* %s joined Horizon RP.", name);
    SendClientMessageToAll(COL_BLUE, msg);
    SendClientMessage(playerid, COL_GREEN, "Welcome to Horizon RP - Los Santos.");
    SendClientMessage(playerid, COL_WHITE, "Type /help to see everything you can do.");
    return 1;
}

public OnPlayerDisconnect(playerid, reason)
{
    DestroyOwned(g_Car[playerid]);
    DestroyOwned(g_JobVeh[playerid]);
    new name[MAX_PLAYER_NAME], msg[96];
    GetPlayerName(playerid, name, sizeof(name));
    format(msg, sizeof(msg), "* %s left the server.", name);
    SendClientMessageToAll(COL_GREY, msg);
    return 1;
}

public OnPlayerRequestClass(playerid, classid)
{
    SetPlayerInterior(playerid, 0);
    SetPlayerPos(playerid, SPAWN_X, SPAWN_Y, SPAWN_Z);
    SetPlayerFacingAngle(playerid, 180.0);
    SetPlayerCameraPos(playerid, SPAWN_X, SPAWN_Y - 5.0, SPAWN_Z + 1.2);
    SetPlayerCameraLookAt(playerid, SPAWN_X, SPAWN_Y, SPAWN_Z + 0.5);
    return 1;
}

public OnPlayerSpawn(playerid)
{
    SetPlayerInterior(playerid, 0);
    SetPlayerVirtualWorld(playerid, 0);
    SetPlayerHealth(playerid, 100.0);
    SetPlayerSkin(playerid, g_Skin[playerid]);
    SetCameraBehindPlayer(playerid);
    if (!g_AnimLibsLoaded[playerid])
    {
        PreloadAnimLibs(playerid);
        g_AnimLibsLoaded[playerid] = 1;
    }
    if (!g_GotStart[playerid])
    {
        g_GotStart[playerid] = 1;
        GivePlayerMoney(playerid, START_MONEY);
        SendClientMessage(playerid, COL_WHITE, "You arrived at Los Santos Airport. Type /car for a ride or /goto to travel.");
    }
    return 1;
}

public OnPlayerDeath(playerid, killerid, reason)
{
    StopActivity(playerid);
    DestroyOwned(g_JobVeh[playerid]);
    if (GetPlayerMoney(playerid) >= DEATH_FEE) GivePlayerMoney(playerid, -DEATH_FEE);
    // respawn always happens at the airport
    SetSpawnInfo(playerid, NO_TEAM, g_Skin[playerid], SPAWN_X, SPAWN_Y, SPAWN_Z, SPAWN_A, 0, 0, 0, 0, 0, 0);
    return 1;
}

public OnPlayerEnterCheckpoint(playerid)
{
    new msg[128];
    if (g_Race[playerid] > 0)
    {
        g_Race[playerid]++;
        if (g_Race[playerid] >= sizeof(RaceRoute))
        {
            StopActivity(playerid);
            GivePlayerMoney(playerid, RACE_PRIZE);
            format(msg, sizeof(msg), "Race finished! You won $%d.", RACE_PRIZE);
            SendClientMessage(playerid, COL_GREEN, msg);
            return 1;
        }
        new p = RaceRoute[g_Race[playerid]];
        SetPlayerCheckpoint(playerid, Places[p][pX], Places[p][pY], Places[p][pZ], 10.0);
        format(msg, sizeof(msg), "Checkpoint %d/%d - next: %s", g_Race[playerid], sizeof(RaceRoute) - 1, Places[p][pName]);
        SendClientMessage(playerid, COL_YELLOW, msg);
        return 1;
    }
    if (g_JobDest[playerid] != -1)
    {
        if (g_JobVeh[playerid] == 0 || GetPlayerVehicleID(playerid) != g_JobVeh[playerid])
        {
            SendClientMessage(playerid, COL_RED, "Bring your job vehicle to the checkpoint to get paid.");
            return 1;
        }
        GivePlayerMoney(playerid, g_JobPay[playerid]);
        format(msg, sizeof(msg), "Delivered. You earned $%d.", g_JobPay[playerid]);
        SendClientMessage(playerid, COL_GREEN, msg);
        DisablePlayerCheckpoint(playerid);
        NextDelivery(playerid);
        return 1;
    }
    return 1;
}

public OnDialogResponse(playerid, dialogid, response, listitem, inputtext[])
{
    if (!response) return 1;
    switch (dialogid)
    {
        case DIALOG_ANIMS:
        {
            if (listitem >= 0 && listitem < sizeof(Anims)) PlayAnim(playerid, listitem);
        }
        case DIALOG_WALK:
        {
            if (listitem >= 0 && listitem < sizeof(Walks))
            {
                if (IsPlayerInAnyVehicle(playerid)) return SendClientMessage(playerid, COL_RED, "Leave the vehicle first.");
                ApplyAnimation(playerid, "PED", Walks[listitem][wName], 4.1, 1, 1, 1, 1, 0, 1);
                SendClientMessage(playerid, COL_GREY, "Walking style on. Type /stopanim to stop.");
            }
        }
        case DIALOG_GOTO:
        {
            if (listitem >= 0 && listitem < sizeof(Places))
            {
                if (g_Wanted[playerid] > 0) return SendClientMessage(playerid, COL_RED, "You can not travel while you are wanted.");
                if (g_JobDest[playerid] != -1 || g_Race[playerid] > 0) return SendClientMessage(playerid, COL_RED, "Finish or cancel your job or race first.");
                if (IsPlayerInAnyVehicle(playerid)) RemovePlayerFromVehicle(playerid);
                SetPlayerInterior(playerid, 0);
                // land a little above the spot so the player never drops inside a parked car
                SetPlayerPos(playerid, Places[listitem][pX], Places[listitem][pY], Places[listitem][pZ] + 2.5);
                new msg[64];
                format(msg, sizeof(msg), "You travelled to %s.", Places[listitem][pName]);
                SendClientMessage(playerid, COL_GREEN, msg);
            }
        }
    }
    return 1;
}

stock ParamInt(const cmdtext[], start, &value)
{
    while (cmdtext[start] == ' ') start++;
    if (cmdtext[start] == 0) return 0;
    value = strval(cmdtext[start]);
    return 1;
}

public OnPlayerCommandText(playerid, cmdtext[])
{
    new msg[160];

    if (!strcmp(cmdtext, "/help", true) || !strcmp(cmdtext, "/commands", true)) return ShowHelp(playerid);

    // ---------- ANIMATIONS + MOVEMENT ----------
    if (!strcmp(cmdtext, "/anims", true) || !strcmp(cmdtext, "/anim", true) || !strcmp(cmdtext, "/e", true))
    {
        new list[512];
        for (new i = 0; i < sizeof(Anims); i++)
        {
            if (i) strcat(list, "\n");
            strcat(list, Anims[i][aLabel]);
        }
        ShowPlayerDialog(playerid, DIALOG_ANIMS, DIALOG_STYLE_LIST, "Animations", list, "Play", "Close");
        return 1;
    }
    if (!strcmp(cmdtext, "/walk", true) || !strcmp(cmdtext, "/walkstyle", true))
    {
        new list[320];
        for (new i = 0; i < sizeof(Walks); i++)
        {
            if (i) strcat(list, "\n");
            strcat(list, Walks[i][wLabel]);
        }
        ShowPlayerDialog(playerid, DIALOG_WALK, DIALOG_STYLE_LIST, "Walking style", list, "Use", "Close");
        return 1;
    }
    if (!strcmp(cmdtext, "/stopanim", true) || !strcmp(cmdtext, "/sa", true))
    {
        ClearAnimations(playerid, 1);
        SetPlayerSpecialAction(playerid, SPECIAL_ACTION_NONE);
        return 1;
    }
    if (!strcmp(cmdtext, "/handsup", true))
    {
        if (IsPlayerInAnyVehicle(playerid)) return SendClientMessage(playerid, COL_RED, "Leave the vehicle first.");
        SetPlayerSpecialAction(playerid, SPECIAL_ACTION_HANDSUP);
        return 1;
    }
    if (!strcmp(cmdtext, "/dance", true, 6))
    {
        if (IsPlayerInAnyVehicle(playerid)) return SendClientMessage(playerid, COL_RED, "Leave the vehicle first.");
        new style = 1;
        ParamInt(cmdtext, 6, style);
        if (style < 1 || style > 4) return SendClientMessage(playerid, COL_YELLOW, "Usage: /dance <1-4>");
        SetPlayerSpecialAction(playerid, SPECIAL_ACTION_DANCE1 + (style - 1));
        return 1;
    }
    if (!strcmp(cmdtext, "/skin", true, 5))
    {
        new skin = -1;
        if (!ParamInt(cmdtext, 5, skin) || skin < 0 || skin > 311 || skin == 74)
            return SendClientMessage(playerid, COL_YELLOW, "Usage: /skin <0-311>");
        if (IsPlayerInAnyVehicle(playerid)) return SendClientMessage(playerid, COL_RED, "Leave the vehicle first.");
        g_Skin[playerid] = skin;
        SetPlayerSkin(playerid, skin);
        return 1;
    }

    // ---------- JOBS ----------
    if (!strcmp(cmdtext, "/work", true))
    {
        if (g_Race[playerid] > 0) return SendClientMessage(playerid, COL_RED, "Finish or cancel the race first (/stoprace).");
        if (IsPlayerInAnyVehicle(playerid)) return SendClientMessage(playerid, COL_RED, "Leave your vehicle first.");
        for (new i = 1; i < sizeof(JobInfo); i++)
        {
            if (!IsNear(playerid, JobInfo[i][jX], JobInfo[i][jY], 15.0)) continue;
            g_Job[playerid] = i;
            DestroyOwned(g_JobVeh[playerid]);
            g_JobVeh[playerid] = SpawnCarOnPlayer(playerid, JobInfo[i][jVeh]);
            if (g_JobVeh[playerid] == 0) return SendClientMessage(playerid, COL_RED, "No vehicle available right now, try again.");
            NextDelivery(playerid);
            return 1;
        }
        return SendClientMessage(playerid, COL_RED, "You are not at a job point. Look for the job icons on the map.");
    }
    if (!strcmp(cmdtext, "/stopwork", true))
    {
        if (g_Job[playerid] == JOB_NONE) return SendClientMessage(playerid, COL_RED, "You have no job.");
        g_JobDest[playerid] = -1;
        g_JobPay[playerid] = 0;
        DisablePlayerCheckpoint(playerid);
        DestroyOwned(g_JobVeh[playerid]);
        g_Job[playerid] = JOB_NONE;
        return SendClientMessage(playerid, COL_YELLOW, "You finished work.");
    }
    if (!strcmp(cmdtext, "/job", true))
    {
        format(msg, sizeof(msg), "Your job: %s. Job points are marked on the map.", JobInfo[g_Job[playerid]][jName]);
        return SendClientMessage(playerid, COL_WHITE, msg);
    }

    // ---------- RACE ----------
    if (!strcmp(cmdtext, "/race", true))
    {
        if (g_JobDest[playerid] != -1) return SendClientMessage(playerid, COL_RED, "Finish work first (/stopwork).");
        if (g_Race[playerid] > 0) return SendClientMessage(playerid, COL_RED, "You are already racing. /stoprace to cancel.");
        if (!IsNear(playerid, Places[1][pX], Places[1][pY], 40.0)) return SendClientMessage(playerid, COL_RED, "The race starts at Unity Station (flag icon on the map).");
        if (!IsPlayerInAnyVehicle(playerid)) return SendClientMessage(playerid, COL_RED, "You need a vehicle to race.");
        if (!TakeMoney(playerid, RACE_FEE)) return SendClientMessage(playerid, COL_RED, "The entry fee is $500.");
        g_Race[playerid] = 1;
        new p = RaceRoute[1];
        SetPlayerCheckpoint(playerid, Places[p][pX], Places[p][pY], Places[p][pZ], 10.0);
        format(msg, sizeof(msg), "Race started! First checkpoint: %s. Prize: $%d", Places[p][pName], RACE_PRIZE);
        return SendClientMessage(playerid, COL_GREEN, msg);
    }
    if (!strcmp(cmdtext, "/stoprace", true))
    {
        if (g_Race[playerid] == 0) return SendClientMessage(playerid, COL_RED, "You are not racing.");
        g_Race[playerid] = 0;
        DisablePlayerCheckpoint(playerid);
        return SendClientMessage(playerid, COL_YELLOW, "Race cancelled. The entry fee is not returned.");
    }

    // ---------- MONEY ----------
    if (!strcmp(cmdtext, "/pay", true, 4))
    {
        new pid, amount;
        new idx = 4;
        while (cmdtext[idx] == ' ') idx++;
        if (cmdtext[idx] == 0) return SendClientMessage(playerid, COL_YELLOW, "Usage: /pay <id> <amount>");
        pid = strval(cmdtext[idx]);
        while (cmdtext[idx] != ' ' && cmdtext[idx] != 0) idx++;
        if (!ParamInt(cmdtext, idx, amount) || amount <= 0) return SendClientMessage(playerid, COL_YELLOW, "Usage: /pay <id> <amount>");
        if (pid < 0 || pid >= MAX_PLAYERS || !IsPlayerConnected(pid) || pid == playerid) return SendClientMessage(playerid, COL_RED, "That player is not connected.");
        new Float:x, Float:y, Float:z;
        GetPlayerPos(pid, x, y, z);
        if (!IsNear(playerid, x, y, 8.0)) return SendClientMessage(playerid, COL_RED, "You must stand next to the player.");
        if (!TakeMoney(playerid, amount)) return SendClientMessage(playerid, COL_RED, "You do not have that much money.");
        GivePlayerMoney(pid, amount);
        format(msg, sizeof(msg), "You paid $%d to player %d.", amount, pid);
        SendClientMessage(playerid, COL_GREEN, msg);
        format(msg, sizeof(msg), "You received $%d from player %d.", amount, playerid);
        SendClientMessage(pid, COL_GREEN, msg);
        return 1;
    }
    if (!strcmp(cmdtext, "/stats", true) || !strcmp(cmdtext, "/bank", true) || !strcmp(cmdtext, "/atm", true))
    {
        new faction[10];
        if (g_Faction[playerid] == 1) faction = "Police";
        else if (g_Faction[playerid] == 2) faction = "Medic";
        else faction = "Civilian";
        format(msg, sizeof(msg), "Cash: $%d | Job: %s | Wanted: %d | Faction: %s", GetPlayerMoney(playerid), JobInfo[g_Job[playerid]][jName], g_Wanted[playerid], faction);
        return SendClientMessage(playerid, COL_WHITE, msg);
    }

    // ---------- VEHICLES ----------
    if (!strcmp(cmdtext, "/car", true) || !strcmp(cmdtext, "/garage", true))
    {
        if (IsPlayerInAnyVehicle(playerid)) return SendClientMessage(playerid, COL_RED, "You are already in a vehicle.");
        if (GetPlayerInterior(playerid) != 0) return SendClientMessage(playerid, COL_RED, "You can not do that indoors.");
        new left = CAR_COOLDOWN - (gettime() - g_CarTick[playerid]);
        if (left > 0)
        {
            format(msg, sizeof(msg), "Wait %d seconds before calling another car.", left);
            return SendClientMessage(playerid, COL_RED, msg);
        }
        if (!TakeMoney(playerid, CAR_PRICE)) return SendClientMessage(playerid, COL_RED, "A car costs $400.");
        DestroyOwned(g_Car[playerid]);
        g_Car[playerid] = SpawnCarOnPlayer(playerid, 560);
        if (g_Car[playerid] == 0)
        {
            GivePlayerMoney(playerid, CAR_PRICE);
            return SendClientMessage(playerid, COL_RED, "No vehicle available right now, try again.");
        }
        g_CarTick[playerid] = gettime();
        return SendClientMessage(playerid, COL_GREEN, "Your car is here. It replaces your previous one.");
    }
    if (!strcmp(cmdtext, "/fixcar", true))
    {
        new v = GetPlayerVehicleID(playerid);
        if (v == 0) return SendClientMessage(playerid, COL_RED, "You are not in a vehicle.");
        new price = (g_Job[playerid] == JOB_MECHANIC) ? 0 : FIX_PRICE;
        if (!TakeMoney(playerid, price)) return SendClientMessage(playerid, COL_RED, "A repair costs $250.");
        RepairVehicle(v);
        return SendClientMessage(playerid, COL_GREEN, "Vehicle repaired.");
    }

    // ---------- FACTIONS ----------
    if (!strcmp(cmdtext, "/duty", true, 5))
    {
        if (strfind(cmdtext, "police", true) != -1)
        {
            if (!IsNear(playerid, Places[PLACE_POLICE][pX], Places[PLACE_POLICE][pY], 40.0)) return SendClientMessage(playerid, COL_RED, "Go to the police station first.");
            g_Faction[playerid] = 1;
            SetPlayerSkin(playerid, 280);
            SetPlayerColor(playerid, COL_BLUE);
            return SendClientMessage(playerid, COL_BLUE, "Police duty on. /su <id> to mark a suspect, /arrest <id> to arrest.");
        }
        if (strfind(cmdtext, "medic", true) != -1)
        {
            if (!IsNear(playerid, Places[PLACE_HOSPITAL][pX], Places[PLACE_HOSPITAL][pY], 40.0)) return SendClientMessage(playerid, COL_RED, "Go to the hospital first.");
            g_Faction[playerid] = 2;
            SetPlayerSkin(playerid, 276);
            SetPlayerColor(playerid, COL_RED);
            return SendClientMessage(playerid, COL_RED, "Medic duty on. /heal <id> heals a player next to you.");
        }
        if (strfind(cmdtext, "off", true) != -1)
        {
            g_Faction[playerid] = 0;
            SetPlayerSkin(playerid, g_Skin[playerid]);
            SetPlayerColor(playerid, COL_WHITE);
            return SendClientMessage(playerid, COL_YELLOW, "Duty off.");
        }
        return SendClientMessage(playerid, COL_YELLOW, "Usage: /duty police | medic | off");
    }
    if (!strcmp(cmdtext, "/su", true, 3) && (cmdtext[3] == ' ' || cmdtext[3] == 0))
    {
        if (g_Faction[playerid] != 1) return SendClientMessage(playerid, COL_RED, "Only police on duty can do that.");
        new tid = -1;
        if (!ParamInt(cmdtext, 3, tid) || tid < 0 || tid >= MAX_PLAYERS || !IsPlayerConnected(tid) || tid == playerid) return SendClientMessage(playerid, COL_YELLOW, "Usage: /su <id>");
        if (g_Faction[tid] == 1) return SendClientMessage(playerid, COL_RED, "That player is a police officer.");
        if (g_Wanted[tid] < 6) g_Wanted[tid]++;
        SetPlayerWantedLevel(tid, g_Wanted[tid]);
        format(msg, sizeof(msg), "Player %d is now wanted (level %d).", tid, g_Wanted[tid]);
        SendClientMessage(playerid, COL_BLUE, msg);
        return SendClientMessage(tid, COL_RED, "The police are looking for you.");
    }
    if (!strcmp(cmdtext, "/arrest", true, 7))
    {
        if (g_Faction[playerid] != 1) return SendClientMessage(playerid, COL_RED, "Only police on duty can arrest.");
        new tid = -1;
        if (!ParamInt(cmdtext, 7, tid) || tid < 0 || tid >= MAX_PLAYERS || !IsPlayerConnected(tid) || tid == playerid) return SendClientMessage(playerid, COL_YELLOW, "Usage: /arrest <id>");
        if (g_Wanted[tid] <= 0) return SendClientMessage(playerid, COL_YELLOW, "That player is not wanted.");
        new Float:x, Float:y, Float:z;
        GetPlayerPos(tid, x, y, z);
        if (!IsNear(playerid, x, y, 6.0)) return SendClientMessage(playerid, COL_RED, "You must stand next to the suspect.");
        new bonus = ARREST_BONUS * g_Wanted[tid];
        g_Wanted[tid] = 0;
        SetPlayerWantedLevel(tid, 0);
        StopActivity(tid);
        if (IsPlayerInAnyVehicle(tid)) RemovePlayerFromVehicle(tid);
        SetPlayerPos(tid, Places[PLACE_POLICE][pX], Places[PLACE_POLICE][pY], Places[PLACE_POLICE][pZ] + 2.5);
        GivePlayerMoney(playerid, bonus);
        format(msg, sizeof(msg), "You arrested player %d and earned $%d.", tid, bonus);
        SendClientMessage(playerid, COL_GREEN, msg);
        return SendClientMessage(tid, COL_RED, "You were arrested and taken to the police station.");
    }
    if (!strcmp(cmdtext, "/wanted", true))
    {
        format(msg, sizeof(msg), "Your wanted level: %d", g_Wanted[playerid]);
        return SendClientMessage(playerid, COL_YELLOW, msg);
    }
    if (!strcmp(cmdtext, "/heal", true, 5) || !strcmp(cmdtext, "/healme", true))
    {
        new tid = -1;
        if (g_Faction[playerid] == 2 && cmdtext[5] == ' ' && ParamInt(cmdtext, 5, tid))
        {
            if (tid < 0 || tid >= MAX_PLAYERS || !IsPlayerConnected(tid)) return SendClientMessage(playerid, COL_RED, "That player is not connected.");
            new Float:x, Float:y, Float:z;
            GetPlayerPos(tid, x, y, z);
            if (!IsNear(playerid, x, y, 6.0)) return SendClientMessage(playerid, COL_RED, "You must stand next to the patient.");
            SetPlayerHealth(tid, 100.0);
            if (tid != playerid && TakeMoney(tid, HEAL_PRICE)) GivePlayerMoney(playerid, HEAL_PRICE);
            SendClientMessage(tid, COL_GREEN, "A medic treated you.");
            return SendClientMessage(playerid, COL_GREEN, "Patient treated.");
        }
        if (!IsNear(playerid, Places[PLACE_HOSPITAL][pX], Places[PLACE_HOSPITAL][pY], 40.0)) return SendClientMessage(playerid, COL_RED, "Go to the hospital (H icon on the map) or ask a medic.");
        if (!TakeMoney(playerid, HEAL_PRICE)) return SendClientMessage(playerid, COL_RED, "Treatment costs $200.");
        SetPlayerHealth(playerid, 100.0);
        return SendClientMessage(playerid, COL_GREEN, "You were treated.");
    }

    // ---------- TRAVEL ----------
    if (!strcmp(cmdtext, "/goto", true, 5) || !strcmp(cmdtext, "/gps", true))
    {
        new list[400];
        for (new i = 0; i < sizeof(Places); i++)
        {
            if (i) strcat(list, "\n");
            strcat(list, Places[i][pName]);
        }
        ShowPlayerDialog(playerid, DIALOG_GOTO, DIALOG_STYLE_LIST, "Travel to", list, "Go", "Close");
        return 1;
    }

    // ---------- ADMIN (RCON only) ----------
    if (!strcmp(cmdtext, "/time", true, 5))
    {
        if (!IsPlayerAdmin(playerid)) return 0;
        new hour = 12;
        ParamInt(cmdtext, 5, hour);
        if (hour < 0) hour = 0;
        if (hour > 23) hour = 23;
        SetWorldTime(hour);
        return SendClientMessage(playerid, COL_GREEN, "World time changed.");
    }
    if (!strcmp(cmdtext, "/weather", true, 8))
    {
        if (!IsPlayerAdmin(playerid)) return 0;
        new wid = 1;
        ParamInt(cmdtext, 8, wid);
        if (wid < 0) wid = 0;
        if (wid > 20) wid = 20;
        SetWeather(wid);
        return SendClientMessage(playerid, COL_GREEN, "Weather changed.");
    }
    if (!strcmp(cmdtext, "/pos", true))
    {
        if (!IsPlayerAdmin(playerid)) return 0;
        new Float:x, Float:y, Float:z, Float:a;
        GetPlayerPos(playerid, x, y, z);
        GetPlayerFacingAngle(playerid, a);
        format(msg, sizeof(msg), "%.4f, %.4f, %.4f, %.1f", x, y, z, a);
        return SendClientMessage(playerid, COL_WHITE, msg);
    }
    return 0;
}
