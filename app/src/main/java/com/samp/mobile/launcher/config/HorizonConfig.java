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

    /** Horizon RP Downtown Los Santos [V] pack (internal download from GitHub Release). */
    public static final String MAP_PACK_BASE_URL = "https://github.com/gugfuhfdd55788-source/SA-MP-2.10/releases/download/horizon-dt-v1/";
    /** Local destination paths (relative to external files root). */
    public static final String[] MAP_PACK_FILES = {
            "texdb/HORIZON_DT.IMG",
            "texdb/horizon/horizon.txt",
            "texdb/horizon/horizon.dxt.dat",
            "texdb/horizon/horizon.dxt.toc",
            "texdb/horizon/horizon.dxt.tmb",
            "data/maps/hdt/hdt.IDE",
            "data/maps/hdt/hdt.IPL",
            "data/maps/hdt/ls_v_downtown.col"
    };
    /** Remote asset names on the GitHub Release (flat, no directories). */
    public static final String[] MAP_PACK_REMOTE = {
            "HORIZON_DT.IMG",
            "horizon.txt",
            "horizon.dxt.dat",
            "horizon.dxt.toc",
            "horizon.dxt.tmb",
            "hdt.IDE",
            "hdt.IPL",
            "ls_v_downtown.col"
    };
    public static final long[] MAP_PACK_SIZES = {
            38817792L, 0L, 61263884L, 0L, 0L, 0L, 0L, 3532756L
    };

    /** Community links (Home screen buttons). */
    public static final String YOUTUBE_URL = "https://bit.ly/x1y2z_yt";
    public static final String DISCORD_URL = "https://discord.gg/tGMPx7wNR";
    public static final String WEBSITE_URL = "https://samp-mobile.shop";
}
