# Horizon RP — SA-MP 2.10 Android · Los Santos Next Generation

عميل Android لـ **SA-MP 2.10 / GTA San Andreas** مخصص للانشر لعبة **HORIZON RP — LOS SANTOS NEXT GENERATION WORLD**.

اللانشر مهيأ بالكامل بهوية Horizon RP: الاسم، الشعار (أبراج زجاجية على شكل H عند الغروب)، الأيقونة (أفق لوس سانتوس وقت الغروب — مطابقة لخلفية اللانشر)، والخادم الافتراضي `85.208.9.224:5774`، وقناة تحديث ملفات اللعبة `samp-mobile.shop`.

## الخريطة — Horizon RP World (`horizon-map/`) — مدينة FBX كاملة (2.1.7)

دُمجت خريطة `HORIZON_MAP.zip` المرفوعة (17 ملف FBX + ملف Blender لمدينة كاملة: تضاريس، طرق سريعة، جسور، أنفاق، جبال، مطار، شواطئ + 11,454 قطعة منفردة في 8 أحياء) داخل المستودع كحزمة خادم تعمل اليوم مع هذا اللانشر:

- **8,383 أوبجكت ديناميكي** (`CreateDynamicObject` + streamer plugin) مستخرجة من المواضع العالمية الحقيقية لقطع FBX، موزعة على 8 أحياء: Downtown Core، Commercial & Financial، Residential، Industrial & Power، Harbor & Port، Landmarks & Civic (16 معلمًا: برج Horizon، الساحة المركزية، البلدية، شرطة، مستشفى، فندق، مول، استاد، حلبة، مارينا، منتجع، وكالة، لوجستيات، تدريب شرطة، مرصد، محطة مركزية)، Coast & Beachfront، Hills & Observatory.
- كل الـ Model IDs المستخدمة **موثقة** من قاعدة Prineside وقائمة SA-MP Wiki — لا IDs مخترعة (تم التحقق حتى من موديل السفينة الشراعية 8977 بعد اكتشاف أن 1930/1932 أكوام رقائق بوكر).
- الملفات: `horizon-map/gamemode/horizon_map.inc` + `horizon_zones.inc` (مولّدة من FBX)، قالب مود `horizon_rp.pwn` (نقطة ظهور عند الساحة المركزية)، إعدادات خادم `server.cfg.example`، ومانيفست `server/map_manifest.json` + مواقع القطع الخام `server/fbx_placements.json`.
- **مصدر FBX/Blend الأصلي محفوظ كاملًا** في `horizon-map/source-fbx/` لمرحلة DFF/TXD الثانية (تضاريس وطرق وجسور حقيقية كحزمة IMG عبر قناة تحديث اللانشر).
- الخريطة السابقة (976 أوبجكت) محفوظة في `gamemode/horizon_map.inc.phase1.bak`.
- إعادة توليد الخريطة من بيانات FBX: `python3 horizon-map/tools/build_from_fbx.py`
- التوثيق الكامل: [تحويل FBX ودمجها](horizon-map/docs/FBX_CONVERSION.md) · [تخطيط العالم](horizon-map/docs/MAP_LAYOUT.md) · [خط إنتاج DFF/TXD للمرحلة الثانية](horizon-map/docs/BUILD_DFF_TXD.md) · [أماكن أنظمة RP](horizon-map/docs/RP_LOCATIONS.md) · [مرجع الـ IDs](horizon-map/docs/OBJECT_IDS.md)

> ملاحظة هندسية مهمة: محرك San Andreas لا يقرأ FBX إطلاقًا، لذلك لا يمكن نسخ ملفات الخريطة كما هي داخل اللانشر. الدمج الصحيح هو ما تم هنا: تحويل كل قطعة إلى أوبجكت خادم ديناميكي يعمل اليوم على أي خادم SA-MP/open.mp مع عميل هذا المستودع، مع حفظ مصدر FBX الكامل لمرحلة DFF/TXD الموثقة في `BUILD_DFF_TXD.md`. التفاصيل في [`FBX_CONVERSION.md`](horizon-map/docs/FBX_CONVERSION.md).

## صور الخريطة (مطابقة 1:1 للبيانات الحقيقية)

الصور في [`horizon-map/images/`](horizon-map/images/) **مرسومة من نفس بيانات الخريطة** (`CreateDynamicObject` في `horizon_map.inc`) — مو صور مولّدة بالذكاء الاصطناعي. كل نقطة = أوبجكت حقيقي بإحداثياته الحقيقية، وكل حي مرقّم بنفس ترتيب الفهرس:

- `01-world-overview.png` — العالم كامل (976 أوبجكت، 18 حي، دوائر المناطق، نقاط الظهور ★)
- `02-districts-index.png` — فهرس الأحياء: المراكز، الأنصاف، Ground Z، عدد الأوبجكتات
- `district-*.png` — خريطة تكبير لكل حي رئيسي (Downtown, Vinewood, Vespucci, LSIA, Port, Horizon Island, Horizon Arena, Horizon Motorplex) مع بصمات الأوبجكتات مدوّرة حسب `rz` وأطول الأبراج موسومة برقم الموديل والارتفاع
- `07-elevation-profile.png` — مقطع جانبي (X/Y مقابل Z) يوضح ارتفاعات الأبراج والتضاريس
- `08-density-heatmap.png` — كثافة الأوبجكتات على الخريطة

إعادة توليد الصور بعد أي تعديل على الخريطة: `python3 horizon-map/tools/render_map_images.py`

## البناء التلقائي (GitHub Actions)

كل دفعة (push) على فرع `GTA-2.10` تشغّل البناء تلقائياً في **Actions**:

- `android-debug.yml` — يبني Debug APK + يشغّل lint + يرفع تقرير lint كـ artifact
- `android-release.yml` — يبني Release APK ويتحقق من التوقيع والمحتويات

## تصليحات مراجعة شاملة (Lint + أخطاء كود)

تم فحص اللانشر بـ Android Lint والبناء الكامل وإصلاح كل الأخطاء الحرجة (من 6 Fatal + 11 Error إلى **صفر**):

- **`attachedit.xml`**: إصلاح 4 معرفات مكسورة (`attach_topbott_icon` وغيرها كانت تشير لعناصر غير موجودة) وإضافة القيود الناقصة (MissingConstraints) — شاشة تعديل الأوبجكتات كانت تقفز لمواقع خاطئة
- **`FirebaseMessageReceiver`**: إضافة `FLAG_IMMUTABLE` للـ PendingIntent (إلزامي من Android 12)، دالة `onNewToken`، حماية من `null`
- **`AndroidManifest`**: إضافة `LEANBACK_LAUNCHER` لنشاط اللعبة
- **`MainActivity`**: إزالة انهيار `RuntimeException` عند فشل قائمة السيرفرات، حد أقصى 3 محاولات إعادة بدل التكرار اللانهائي، إزالة حلقات انتظار `Thread.sleep` على الخيط الرئيسي (كانت تجمّد الواجهة)، حماية من `null` في نتائج استعلام السيرفر، إغلاق الـ UDP socket في كل المسارات
- **`UpdateService`**: حد أقصى 3 محاولات لتنزيل تحديث اللعبة بدل التكرار الذاتي اللانهائي عند الخطأ
- **`SplashActivity`**: `apply()` بدل `commit()`
- إزالة بقايا هوية **Las Venturas** من ملفات Actions وتوحيدها على Horizon RP، وإصلاح خطأ إملائي `Adress` → `Address`

### إصلاح خروج اللعبة الفوري (2.1.1-horizon)

من سجل Logcat حقيقي من جهاز المستخدم: اللعبة كانت تخرج فوراً بـ `SuperNotCalledException: Activity {com.samp.mobile/com.samp.mobile.game.SAMP} did not call through to super.onCreate()`.

السبب بسلسلتين مترابطتين:
1. ملف `Textures/fonts/JapaneseFont.png` كان **مفقوداً أصلاً من أصول المشروع** (مذكور في `assetfile.txt` لكن غير موجود)، فكان `ConfigValidator` يفشل دائماً (`gameAssetsReady=false valid=false`) على كل جهاز.
2. `GTASA.onCreate` كان يفحص الملفات **قبل** `super.onCreate()` وعند الفشل يعمل `finish(); return;` بدون استدعاء `super` — وهذا وحده كراش قاتل في أندرويد.

الإصلاح:
- إضافة `JapaneseFont.png` الناقص (أطلس خط 512x512 بنفس مواصفات `RussianFont.png` الموجود)، فصار كل ما في `assetfile.txt` موجوداً فعلياً.
- نقل `super.onCreate(bundle)` لأول سطر في `GTASA.onCreate`، وجعل فحص الملفات best-effort (تسجيل + تنبيه فقط، بدون `finish/return` قبل super) — فأي نقص مستقبلي لن يقتل العملية أبداً.
- رفع الإصدار إلى `2.1.2-horizon` (versionCode 2102) حتى يصل الإصلاح كتحديث.

### إصلاح انهيار المحرك النيتيف عند غياب settings.ini ‏(2.1.2-horizon)

من سجل Logcat ثانٍ حقيقي: إصلاح 2.1.1 نجح (لا `SuperNotCalledException` بعد)، لكن اللعبة انهارت فوراً بـ `SIGABRT / std::terminate()` لأن المحرك النيتيف (`CSettings` في `settings.cpp`) يقرأ `SAMP/settings.ini` أثناء `super.onCreate()` وعند فشل القراءة يستدعي `std::terminate()` قاتلاً العملية. على تثبيت نظيف / تشغيل مباشر لنشاط `SAMP` (وهو نفسه LAUNCHER) بدون المرور بـ `MainActivity` لم يكن الملف مجهزاً بعد.

الإصلاح بثلاث طبقات:
- **`GTASA.onCreate`**: تجهيز `settings.ini` والأصول عبر `ConfigValidator` **قبل** `super.onCreate()` (الذي يقلع المحرك)، مع استدعاء `super` دائماً وبدون أي `return` مبكر — فيُصلح فخّي `SuperNotCalledException` و`SIGABRT` معاً.
- **`settings.cpp`**: إزالة `std::terminate()`؛ عند فشل تحميل الملف يُسجَّل تحذير وتُستخدم القيم الافتراضية المدمجة في كل استعلامات `Get*` بدل قتل العملية.
- **`ConfigValidator`**: ضمان كتابة `settings.ini` الافتراضي عند غيابه/فراغه قبل أي إقلاع نيتيف، دون المساس بملف مستخدم موجود صالح.

## ما تم إصلاحه وتحسينه في اللانشر

- هوية Horizon RP كاملة: اسم التطبيق `Horizon RP`، الإصدار `2.1.2-horizon` (versionCode 2102)، شعار وأيقونة وأيقونة تكيفية جديدة متناسقة مع خلفية لوس سانتوس الحالية في اللانشر.
- كلاس إعدادات مركزي واحد `HorizonConfig` (اسم الخادم، IP:Port الافتراضي، قناة التحديث، روابط المجتمع) — لا روابط مكتوبة يدويًا في الشاشات.
- الخادم الافتراضي يظهر باسم **Horizon RP** في قائمة المفضلة، ورسائل التحديث محدثة، وإزالة رسالة بيع إضافة السيرفر القديمة.
- توقيع محلي عبر متغيرات بيئة (`HORIZON_KEYSTORE_PASSWORD`...) مع مفتاح تطوير محلي خارج المستودع (`../keys/new.jks`) — لا مفاتيح حقيقية في GitHub.
- دعم ARM32 وARM64.

## المتطلبات

- جهاز Android بإصدار يدعم `minSdk 26`.
- معالج ARM32 أو ARM64.
- نسخة قانونية ومتوافقة من ملفات GTA San Andreas (تُنزّل عبر قناة التحديث).
- اتصال إنترنت عند تنزيل تحديثات العميل أو ملفات اللعبة.

## البناء

افتح المشروع في Android Studio أو نفّذ:

```bash
bash ./gradlew assembleDebug
```

لإنشاء نسخة Release، استخدم توقيعك المحلي عبر Android Studio أو متغيرات البيئة. لا تضع ملفات `.jks` أو كلمات المرور في GitHub.

## الترخيص والتنبيه

هذا المشروع لأغراض تعليمية وبحثية. Grand Theft Auto وGrand Theft Auto: San Andreas وSA-MP علامات مملوكة لأصحابها. المشروع غير تابع أو معتمد من Rockstar Games أو Take-Two Interactive أو فريق SA-MP الأصلي.
