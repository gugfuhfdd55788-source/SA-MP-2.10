package com.samp.mobile.launcher.config;

/**
 * HORIZON RP — LOS SANTOS NEXT GENERATION WORLD launcher configuration.
 *
 * Single source of truth for everything player-facing in the launcher:
 * server name, built-in server address, update channel and community
 * links. The map itself is server-side (see horizon-map/); this client
 * only connects to the Horizon RP server, whose gamemode streams the
 * Horizon world built from the supplied FBX city (HORIZON_MAP.zip:
 * Downtown, Commercial, Residential, Industrial, Harbor, Landmarks,
 * Coast, Hills — 8,383 dynamic objects, see horizon-map/server/
 * map_manifest.json). No client files are needed for the map itself.
 */
public final class HorizonConfig {

    private HorizonConfig() {
    }

    /** Display name shown in the launcher and server list. */
    public static final String SERVER_NAME = "HORIZON RP — LOS SANTOS NEXT GENERATION WORLD";

    /** Short name used in dialogs and notifications. */
    public static final String SERVER_SHORT_NAME = "Horizon RP";

    /** Built-in Horizon RP server (added to favourites on first launch). */
    public static final String SERVER_IP = "85.208.9.224";
    public static final int SERVER_PORT = 5774;

    /** Game-data update channel (client_config.json + files/). */
    public static final String UPDATE_BASE_URL = "https://samp-mobile.shop";
    public static final String CLIENT_CONFIG_URL = UPDATE_BASE_URL + "/client_config.json";
    public static final String HOSTED_SERVERS_URL = UPDATE_BASE_URL + "/hosted.json";
    public static final String FILES_BASE_URL = UPDATE_BASE_URL + "/files/";
    // Downtown [V] pack removed 2026-12-28: caused crashes on device; back to LSME/stock map.


    /** Community links (Home screen buttons). */
    public static final String YOUTUBE_URL = "https://bit.ly/x1y2z_yt";
    public static final String DISCORD_URL = "https://discord.gg/tGMPx7wNR";
    public static final String WEBSITE_URL = "https://samp-mobile.shop";
}
