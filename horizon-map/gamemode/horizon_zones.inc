// Horizon RP — district areas (streamer) — HORIZON_MAP city layout
#if defined _horizon_zones_included
 #endinput
#endif
#define _horizon_zones_included

new g_HorizonArea_Downtown;
new g_HorizonArea_Commercial;
new g_HorizonArea_Residential;
new g_HorizonArea_Industrial;
new g_HorizonArea_Harbor;
new g_HorizonArea_Landmarks;
new g_HorizonArea_Coast;
new g_HorizonArea_Hills;

stock Horizon_CreateZones()
{
    g_HorizonArea_Downtown = CreateDynamicCircle(-23.73, -186.53, 664.81, -1, -1, -1);
    g_HorizonArea_Commercial = CreateDynamicCircle(-312.16, -62.17, 1200.00, -1, -1, -1);
    g_HorizonArea_Residential = CreateDynamicCircle(-1285.44, -683.54, 1200.00, -1, -1, -1);
    g_HorizonArea_Industrial = CreateDynamicCircle(1660.55, -687.29, 769.24, -1, -1, -1);
    g_HorizonArea_Harbor = CreateDynamicCircle(1471.37, -1666.84, 1200.00, -1, -1, -1);
    g_HorizonArea_Landmarks = CreateDynamicCircle(-170.81, -117.56, 1200.00, -1, -1, -1);
    g_HorizonArea_Coast = CreateDynamicCircle(-468.42, -2199.97, 1200.00, -1, -1, -1);
    g_HorizonArea_Hills = CreateDynamicCircle(-940.00, 1685.67, 1200.00, -1, -1, -1);
    return 1;
}

stock Horizon_ZoneName(areaid)
{
    static buf[64];
    if (areaid == g_HorizonArea_Downtown) format(buf, sizeof buf, "Horizon City - Downtown Core");
    else if (areaid == g_HorizonArea_Commercial) format(buf, sizeof buf, "Horizon City - Commercial & Financial");
    else if (areaid == g_HorizonArea_Residential) format(buf, sizeof buf, "Horizon City - Residential");
    else if (areaid == g_HorizonArea_Industrial) format(buf, sizeof buf, "Horizon City - Industrial & Power");
    else if (areaid == g_HorizonArea_Harbor) format(buf, sizeof buf, "Horizon City - Harbor & Port");
    else if (areaid == g_HorizonArea_Landmarks) format(buf, sizeof buf, "Horizon City - Landmarks & Civic");
    else if (areaid == g_HorizonArea_Coast) format(buf, sizeof buf, "Horizon City - Coast & Beachfront");
    else if (areaid == g_HorizonArea_Hills) format(buf, sizeof buf, "Horizon City - Hills & Observatory");
    else buf[0] = EOS;
    return buf;
}
