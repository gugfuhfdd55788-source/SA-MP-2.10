# Horizon RP — خريطة Los Santos Next Generation

هذا المستودع هو **عميل Android لـ GTA San Andreas / SA-MP** (اللانشر)، وخريطة Horizon RP موجودة داخله كحزمة خادم في مجلد [`horizon-map/`](../horizon-map/).

## الخريطة الحالية — مدينة FBX كاملة (HORIZON_MAP.zip)

دُمجت الخريطة المرفوعة (17 ملف FBX + ملف Blender) بالكامل:

- **اللانشر بهوية Horizon RP كاملة**: اسم التطبيق، الشعار والأيقونة والأيقونة التكيفية، الخادم الافتراضي `85.208.9.224:5774` باسم Horizon RP، وكل الروابط مركزة في `HorizonConfig.java`. إصدار اللانشر الحالي `2.1.7-horizon` (versionCode 2107).
- **8,383 أوبجكت ديناميكي** (`horizon-map/gamemode/horizon_map.inc`) مستخرجة من المواضع العالمية الحقيقية لقطع FBX، على 8 أحياء: Downtown Core، Commercial & Financial، Residential، Industrial & Power، Harbor & Port، Landmarks & Civic، Coast & Beachfront، Hills & Observatory — مع 16 معلمًا رئيسيًا (برج Horizon عند الأصل، الساحة المركزية، البلدية، مقر الشرطة، المركز الطبي، الفندق الكبير، المول، الاستاد، حلبة السباق، المارينا، منتجع الشاطئ، وكالة السيارات، اللوجستيات، مركز تدريب الشرطة، المرصد، المحطة المركزية) ومحطة طاقة.
- مناطق تفاعلية بأسماء الأحياء (`horizon_zones.inc`)، وقالب مود بنقطة ظهور عند الساحة المركزية (`horizon_rp.pwn`)، وإعدادات خادم نموذجية (`server.cfg.example`)، ومانيفست (`server/map_manifest.json`).
- **مصدر FBX/Blend الأصلي محفوظ** في `horizon-map/source-fbx/` (38MB) مع مواقع كل قطعة في `server/fbx_placements.json` — مادة مرحلة DFF/TXD الثانية.
- الخريطة السابقة (976 أوبجكت على 18 حيًا) محفوظة في `gamemode/horizon_map.inc.phase1.bak` للرجوع الفوري.

## صور الخريطة

- [`horizon-map/images/00-fbx-city-overview.png`](../horizon-map/images/00-fbx-city-overview.png) — توزيع مدينة FBX الحقيقي (كل نقطة = قطعة مستخرجة بإحداثياتها العالمية).
- صور الخريطة السابقة (Phase 1) ما زالت في [`horizon-map/images/`](../horizon-map/images/) للمرجع.

## ملاحظة مهمة حول صيغ الملفات

محرك San Andreas لا يقرأ FBX/Blend إطلاقًا (يقرأ IMG بصيغة RenderWare أو أوبجكتات خادم ديناميكية). لذلك:

1. **المرحلة الحالية (تعمل اليوم):** كل قطعة منفردة في ملفات أحياء FBX حُوّلت إلى أوبجكت ديناميكي بموديل SA-MP موثق في إحداثياتها العالمية الحقيقية — متوافق 100% مع عميل هذا المستودع وأي خادم SA-MP/open.mp. تفاصيل التحويل والاستثناءات (تفاصيل أسطح وسيارات متوقفة) في [`FBX_CONVERSION.md`](../horizon-map/docs/FBX_CONVERSION.md).
2. **المرحلة الثانية (موثقة):** ملفات FBX المدمجة (تضاريس/طرق/جسور/أنفاق/جبال) وملف Blender تُحوَّل إلى حزمة DFF/TXD/COL/IDE/IPL مخصصة — خط الإنتاج الكامل في [`horizon-map/docs/BUILD_DFF_TXD.md`](../horizon-map/docs/BUILD_DFF_TXD.md).

التفاصيل الكاملة (إحداثيات الأحياء، الشبكة، الميزانية، قائمة الاختبار): [`horizon-map/docs/MAP_LAYOUT.md`](../horizon-map/docs/MAP_LAYOUT.md)

لن يقوم اللانشر بتنزيل خريطة مجهولة أو استبدال ملفات اللعبة بصمت؛ أي حزمة خرائط مخصصة (مرحلة ثانية) يجب أن تمر عبر ملف تحديث موثوق يملكه صاحب الخادم.
