// Horizon - مود بسيط للتجربة
// يكفي للتأكد أن اللانشر يتصل بالسيرفر ويدخل اللاعب للعبة.
#include <a_samp>

main()
{
    print("----------------------------------");
    print(" Horizon Test Gamemode loaded");
    print("----------------------------------");
}

public OnGameModeInit()
{
    SetGameModeText("Horizon Test");
    UsePlayerPedAnims();
    EnableStuntBonusForAll(0);
    // مكان الظهور: Grove Street
    AddPlayerClass(0, 2495.33, -1687.36, 13.51, 0.0, 0, 0, 0, 0, 0, 0);
    AddPlayerClass(105, 2495.33, -1687.36, 13.51, 0.0, 0, 0, 0, 0, 0, 0);
    AddStaticVehicle(411, 2487.0, -1682.0, 13.1, 90.0, 1, 1);
    AddStaticVehicle(522, 2500.0, -1682.0, 13.0, 90.0, 3, 3);
    return 1;
}

public OnPlayerConnect(playerid)
{
    new name[MAX_PLAYER_NAME], msg[96];
    GetPlayerName(playerid, name, sizeof(name));
    format(msg, sizeof(msg), "* %s joined the server.", name);
    SendClientMessageToAll(0x33CCFFFF, msg);
    SendClientMessage(playerid, 0x00FF00FF, "Welcome to Horizon! Connection works.");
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
    SetPlayerPos(playerid, 2495.33, -1687.36, 13.51);
    SetPlayerFacingAngle(playerid, 0.0);
    SetPlayerCameraPos(playerid, 2495.33, -1681.0, 14.5);
    SetPlayerCameraLookAt(playerid, 2495.33, -1687.36, 13.51);
    return 1;
}

public OnPlayerSpawn(playerid)
{
    SetPlayerInterior(playerid, 0);
    SetPlayerVirtualWorld(playerid, 0);
    SetPlayerHealth(playerid, 100.0);
    GivePlayerMoney(playerid, 5000);
    SendClientMessage(playerid, 0x00FF00FF, "You spawned successfully.");
    return 1;
}

public OnPlayerDeath(playerid, killerid, reason)
{
    SendDeathMessage(killerid, playerid, reason);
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
        new Float:x, Float:y, Float:z, msg[96];
        GetPlayerPos(playerid, x, y, z);
        format(msg, sizeof(msg), "Position: %.2f, %.2f, %.2f", x, y, z);
        SendClientMessage(playerid, 0xFFFFFFFF, msg);
        return 1;
    }
    return 0;
}
