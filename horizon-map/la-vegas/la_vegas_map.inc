// ============================================================
// HORIZON RP - Los Angeles + Las Vegas map layer
// Los Santos  -> Los Angeles   |   Las Venturas -> Las Vegas
//
// Server-side only (no client download, no streamer plugin):
//   - name signs (CreateObject + SetObjectMaterialText)
//   - 3D text labels with the real-world name of each place
//   - radar map icons
//   - city / place detection for "Welcome to ..." messages
//
// Model used: 19353 (wall001, SA-MP 0.3e+ object) as the sign panel.
// Coordinates are stock San Andreas coordinates. Z values and sign
// rotations are approximate: check each sign once in game and adjust
// the table below. Never place extra objects on vanilla roads.
// ============================================================
#if defined _la_vegas_map_included
 #endinput
#endif
#define _la_vegas_map_included

#define LAV_CITY_NONE   (-1)
#define LAV_CITY_LA     (0)
#define LAV_CITY_VEGAS  (1)

#if !defined LAV_ENABLE_SIGNS
 #define LAV_ENABLE_SIGNS   (1)      // 0 = labels and icons only, no objects
#endif
#if !defined LAV_ICON_BASE
 #define LAV_ICON_BASE      (60)     // first map-icon slot used (0-99 per player)
#endif
#if !defined LAV_SIGN_MODEL
 #define LAV_SIGN_MODEL     (19353)
#endif
#define LAV_SIGN_HEIGHT     (4.5)    // metres above the place point
#define LAV_LABEL_DIST      (120.0)
#define LAV_PLACE_RADIUS    (120.0)

enum E_LAV_PLACE
{
    lavCity,
    lavReal[40],     // real-world name shown to players
    lavGta[32],      // San Andreas location it sits on
    Float:lavX,
    Float:lavY,
    Float:lavZ,
    Float:lavA,      // facing angle (teleport + sign rotation)
    lavIcon          // radar icon type
}

new const gLavPlaces[][E_LAV_PLACE] =
{
    // ---------------- LOS ANGELES (Los Santos) ----------------
    {LAV_CITY_LA, "Downtown Los Angeles",  "Pershing Square",   1479.0, -1710.0,  14.0,   0.0, 56},
    {LAV_CITY_LA, "LA City Hall",          "City Hall",         1481.0, -1771.0,  18.8,   0.0, 56},
    {LAV_CITY_LA, "US Bank Tower",         "Los Santos Tower",  1570.0, -1337.0,  16.5,  90.0, 56},
    {LAV_CITY_LA, "Hollywood Boulevard",   "Vinewood",          1022.0, -1130.0,  23.8,   0.0, 56},
    {LAV_CITY_LA, "Hollywood Sign",        "Vinewood Sign",     1415.0,  -807.0,  85.0, 180.0, 56},
    {LAV_CITY_LA, "Beverly Hills",         "Rodeo",              460.0, -1500.0,  31.0,  90.0, 56},
    {LAV_CITY_LA, "Santa Monica Pier",     "Santa Maria Beach",  370.0, -2040.0,   7.8,   0.0, 9},
    {LAV_CITY_LA, "Venice Beach",          "Verona Beach",       830.0, -1850.0,  12.9,   0.0, 56},
    {LAV_CITY_LA, "Griffith Observatory",  "Verdant Bluffs",    1150.0, -2037.0,  69.0,  90.0, 56},
    {LAV_CITY_LA, "Union Station",         "Unity Station",     1743.0, -1862.0,  13.6,   0.0, 56},
    {LAV_CITY_LA, "LAX Airport",           "LS International",  1685.7, -2238.0,  13.5, 180.0, 5},
    {LAV_CITY_LA, "Echo Park",             "Glen Park",         1970.0, -1200.0,  25.0,   0.0, 56},
    {LAV_CITY_LA, "Compton",               "Grove Street",      2495.0, -1687.0,  13.5,   0.0, 56},
    {LAV_CITY_LA, "The Forum",             "LS Stadium",        2695.0, -1704.0,  11.8,  90.0, 56},
    {LAV_CITY_LA, "Port of Los Angeles",   "Ocean Docks",       2750.0, -2450.0,  13.6,   0.0, 9},

    // ---------------- LAS VEGAS (Las Venturas) ----------------
    {LAV_CITY_VEGAS, "Welcome to Las Vegas", "The Strip South",   2030.0,   880.0,  10.8,   0.0, 56},
    {LAV_CITY_VEGAS, "Imperial Palace",      "Four Dragons",      2019.3,  1007.9,  10.8, 270.0, 25},
    {LAV_CITY_VEGAS, "Excalibur",            "Come-A-Lot",        2180.0,  1115.0,  12.6,  90.0, 25},
    {LAV_CITY_VEGAS, "Luxor",                "The Camel's Toe",   2265.0,  1285.0,  10.8,  90.0, 25},
    {LAV_CITY_VEGAS, "Treasure Island",      "Pirates in Men's Pants", 2000.0, 1545.0, 13.6, 270.0, 25},
    {LAV_CITY_VEGAS, "Caesars Palace",       "Caligula's Palace", 2196.9,  1677.2,  12.4,  90.0, 25},
    {LAV_CITY_VEGAS, "Circus Circus",        "The Clown's Pocket", 2230.0, 1840.0,  10.8,  90.0, 25},
    {LAV_CITY_VEGAS, "The Mirage",           "The Visage",        2020.0,  1915.0,  12.3, 270.0, 25},
    {LAV_CITY_VEGAS, "Fremont Street",       "Old Venturas Strip", 2420.0, 2110.0,  10.8,   0.0, 25},
    {LAV_CITY_VEGAS, "Emerald Isle",         "The Emerald Isle",  2130.0,  2380.0,  10.8,   0.0, 25},
    {LAV_CITY_VEGAS, "Las Vegas Police",     "LVPD HQ",           2290.0,  2430.0,  10.8,   0.0, 30},
    {LAV_CITY_VEGAS, "Las Vegas Airport",    "LV Airport",        1682.0,  1447.0,  10.8, 270.0, 5},
    {LAV_CITY_VEGAS, "Las Vegas Stadium",    "Blackfield Stadium", 1380.0, 2190.0,  11.0,   0.0, 56}
};

static gLavSign[sizeof(gLavPlaces)] = {INVALID_OBJECT_ID, ...};
static Text3D:gLavLabel[sizeof(gLavPlaces)];
static bool:gLavLoaded = false;

stock LAV_PlaceCount()
{
    return sizeof(gLavPlaces);
}

stock LAV_CityName(city)
{
    new buf[16];
    if (city == LAV_CITY_LA) buf = "Los Angeles";
    else if (city == LAV_CITY_VEGAS) buf = "Las Vegas";
    return buf;
}

// City limits = stock San Andreas "Los Santos" / "Las Venturas" boxes.
stock LAV_CityAt(Float:x, Float:y)
{
    if (x >= 44.6 && x <= 2997.0 && y >= -2892.9 && y <= -768.0) return LAV_CITY_LA;
    if (x >= 869.4 && x <= 2997.0 && y >= 596.3 && y <= 2993.8) return LAV_CITY_VEGAS;
    return LAV_CITY_NONE;
}

// Nearest named place within LAV_PLACE_RADIUS, or -1.
stock LAV_PlaceAt(Float:x, Float:y)
{
    new best = -1;
    new Float:bestd = LAV_PLACE_RADIUS * LAV_PLACE_RADIUS;
    for (new i = 0; i < sizeof(gLavPlaces); i++)
    {
        new Float:dx = x - gLavPlaces[i][lavX];
        new Float:dy = y - gLavPlaces[i][lavY];
        new Float:d = dx * dx + dy * dy;
        if (d < bestd)
        {
            bestd = d;
            best = i;
        }
    }
    return best;
}

stock LAV_Load()
{
    if (gLavLoaded) return 0;
    new text[128];
    for (new i = 0; i < sizeof(gLavPlaces); i++)
    {
        new color = (gLavPlaces[i][lavCity] == LAV_CITY_LA) ? 0x33CCFFFF : 0xFFCC33FF;
        format(text, sizeof text, "%s\n{FFFFFF}%s", gLavPlaces[i][lavReal], LAV_CityName(gLavPlaces[i][lavCity]));
        gLavLabel[i] = Create3DTextLabel(text, color,
            gLavPlaces[i][lavX], gLavPlaces[i][lavY], gLavPlaces[i][lavZ] + 1.5,
            LAV_LABEL_DIST, 0, 0);

        #if LAV_ENABLE_SIGNS
        gLavSign[i] = CreateObject(LAV_SIGN_MODEL,
            gLavPlaces[i][lavX], gLavPlaces[i][lavY], gLavPlaces[i][lavZ] + LAV_SIGN_HEIGHT,
            0.0, 0.0, gLavPlaces[i][lavA], 300.0);
        if (gLavSign[i] != INVALID_OBJECT_ID)
        {
            SetObjectMaterialText(gLavSign[i], gLavPlaces[i][lavReal], 0,
                OBJECT_MATERIAL_SIZE_256x128, "Arial", 28, 1,
                (gLavPlaces[i][lavCity] == LAV_CITY_LA) ? 0xFF33CCFF : 0xFFFFCC33,
                0xFF101018, OBJECT_MATERIAL_TEXT_ALIGN_CENTER);
        }
        #endif
    }
    gLavLoaded = true;
    return sizeof(gLavPlaces);
}

stock LAV_Unload()
{
    if (!gLavLoaded) return 0;
    for (new i = 0; i < sizeof(gLavPlaces); i++)
    {
        Delete3DTextLabel(gLavLabel[i]);
        if (gLavSign[i] != INVALID_OBJECT_ID)
        {
            DestroyObject(gLavSign[i]);
            gLavSign[i] = INVALID_OBJECT_ID;
        }
    }
    gLavLoaded = false;
    return 1;
}

stock LAV_ShowIcons(playerid)
{
    for (new i = 0; i < sizeof(gLavPlaces); i++)
    {
        if (LAV_ICON_BASE + i > 99) break;
        SetPlayerMapIcon(playerid, LAV_ICON_BASE + i,
            gLavPlaces[i][lavX], gLavPlaces[i][lavY], gLavPlaces[i][lavZ],
            gLavPlaces[i][lavIcon], 0, MAPICON_LOCAL);
    }
    return 1;
}

stock LAV_HideIcons(playerid)
{
    for (new i = 0; i < sizeof(gLavPlaces); i++)
    {
        if (LAV_ICON_BASE + i > 99) break;
        RemovePlayerMapIcon(playerid, LAV_ICON_BASE + i);
    }
    return 1;
}

stock LAV_Teleport(playerid, place)
{
    if (place < 0 || place >= sizeof(gLavPlaces)) return 0;
    SetPlayerInterior(playerid, 0);
    SetPlayerVirtualWorld(playerid, 0);
    SetPlayerPos(playerid, gLavPlaces[place][lavX], gLavPlaces[place][lavY], gLavPlaces[place][lavZ] + 1.0);
    SetPlayerFacingAngle(playerid, gLavPlaces[place][lavA]);
    SetCameraBehindPlayer(playerid);
    return 1;
}
