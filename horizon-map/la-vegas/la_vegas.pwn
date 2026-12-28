// ============================================================
// HORIZON RP - Los Angeles + Las Vegas (filterscript)
// Loads la_vegas_map.inc and adds:
//   "Welcome to Los Angeles / Las Vegas" when a player enters a city
//   the real-world place name when a player reaches a landmark
//   /places            list of all places
//   /la   /vegas       teleport to the city centre   (admins by default)
//   /goto <number>     teleport to a place from /places (admins by default)
//
// Install: compile to la_vegas.amx, copy to filterscripts/, then add
// "la_vegas" to the filterscripts line in server.cfg.
// ============================================================
#define FILTERSCRIPT
#include <a_samp>

#define LAV_TP_ADMIN_ONLY   (1)      // 0 = every player may use /la /vegas /goto
#define LAV_CHECK_MS        (1500)

#include "la_vegas_map.inc"

new gPlayerCity[MAX_PLAYERS] = {LAV_CITY_NONE, ...};
new gPlayerPlace[MAX_PLAYERS] = {-1, ...};
new gCheckTimer = -1;

forward LAV_Check();

public OnFilterScriptInit()
{
    new n = LAV_Load();
    printf("[LA-VEGAS] %d places loaded (Los Angeles + Las Vegas).", n);
    for (new i = 0; i < MAX_PLAYERS; i++)
    {
        if (IsPlayerConnected(i)) LAV_ShowIcons(i);
    }
    gCheckTimer = SetTimer("LAV_Check", LAV_CHECK_MS, true);
    return 1;
}

public OnFilterScriptExit()
{
    if (gCheckTimer != -1) KillTimer(gCheckTimer);
    for (new i = 0; i < MAX_PLAYERS; i++)
    {
        if (IsPlayerConnected(i)) LAV_HideIcons(i);
    }
    LAV_Unload();
    return 1;
}

public OnPlayerConnect(playerid)
{
    gPlayerCity[playerid] = LAV_CITY_NONE;
    gPlayerPlace[playerid] = -1;
    LAV_ShowIcons(playerid);
    return 1;
}

public LAV_Check()
{
    new Float:x, Float:y, Float:z, msg[96];
    for (new i = 0; i < MAX_PLAYERS; i++)
    {
        if (!IsPlayerConnected(i) || IsPlayerNPC(i)) continue;
        if (GetPlayerInterior(i) != 0) continue;
        GetPlayerPos(i, x, y, z);

        new city = LAV_CityAt(x, y);
        if (city != gPlayerCity[i])
        {
            gPlayerCity[i] = city;
            if (city != LAV_CITY_NONE)
            {
                format(msg, sizeof msg, "~w~Welcome to~n~~y~%s", LAV_CityName(city));
                GameTextForPlayer(i, msg, 4000, 1);
            }
        }

        new place = LAV_PlaceAt(x, y);
        if (place != gPlayerPlace[i])
        {
            gPlayerPlace[i] = place;
            if (place != -1)
            {
                format(msg, sizeof msg, "* %s - %s", gLavPlaces[place][lavReal], LAV_CityName(gLavPlaces[place][lavCity]));
                SendClientMessage(i, 0xFFCC33FF, msg);
            }
        }
    }
    return 1;
}

stock LAV_CanTeleport(playerid)
{
    #if LAV_TP_ADMIN_ONLY
    if (!IsPlayerAdmin(playerid))
    {
        SendClientMessage(playerid, 0xFF4444FF, "This command is for admins only.");
        return 0;
    }
    #else
    #pragma unused playerid
    #endif
    return 1;
}

public OnPlayerCommandText(playerid, cmdtext[])
{
    if (!strcmp(cmdtext, "/places", true))
    {
        new line[96];
        SendClientMessage(playerid, 0x33CCFFFF, "--- Los Angeles / Las Vegas places ---");
        for (new i = 0; i < LAV_PlaceCount(); i++)
        {
            format(line, sizeof line, "%d. %s (%s)", i + 1, gLavPlaces[i][lavReal], LAV_CityName(gLavPlaces[i][lavCity]));
            SendClientMessage(playerid, -1, line);
        }
        return 1;
    }
    if (!strcmp(cmdtext, "/la", true))
    {
        if (LAV_CanTeleport(playerid)) LAV_Teleport(playerid, 0);
        return 1;
    }
    if (!strcmp(cmdtext, "/vegas", true))
    {
        if (LAV_CanTeleport(playerid))
        {
            for (new i = 0; i < LAV_PlaceCount(); i++)
            {
                if (gLavPlaces[i][lavCity] == LAV_CITY_VEGAS)
                {
                    LAV_Teleport(playerid, i);
                    break;
                }
            }
        }
        return 1;
    }
    if (!strcmp(cmdtext, "/goto ", true, 6))
    {
        // Only numbers are ours; "/goto airport" etc. belongs to the gamemode.
        if (cmdtext[6] < '0' || cmdtext[6] > '9') return 0;
        if (!LAV_CanTeleport(playerid)) return 1;
        new n = strval(cmdtext[6]);
        if (!LAV_Teleport(playerid, n - 1))
        {
            SendClientMessage(playerid, 0xFF4444FF, "Use /goto <number> - see /places for the numbers.");
        }
        return 1;
    }
    return 0;
}
