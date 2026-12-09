# Personal Expense Tracker — Impact Analysis Report
## تقرير الفحص والتحليل قبل التنفيذ
**التاريخ:** 9 ديسمبر 2026 — **الحالة:** تحليل فقط، لم يبدأ أي تنفيذ، بانتظار موافقة علي

---

## 1. Current Project Analysis — الوضع الحالي

| البند | النتيجة |
|---|---|
| مشروع Flutter موجود؟ | **لا.** لا يوجد أي مشروع باسم Expense Tracker في الـ workspace، ولا يوجد `pubspec.yaml` أو كود Dart خاص به. |
| كود يمكن إعادة استخدامه؟ | **لا يوجد كود جاهز.** لا يوجد كود أو Features من مشروع سابق يمكن نسخها مباشرة. |
| خبرة قابلة لإعادة الاستخدام | نعم — معرفة فقط، وليس كودًا: Clean Architecture + BLoC/Cubit + Dio من WorkWise وServ5 Hub. نفس النمط سيُطبَّق هنا، لكن الكود سيُكتب من الصفر. |
| Flutter / Dart على جهاز Muse (Linux VM) | **غير مثبَّت.** `flutter` و`dart` غير موجودين في الـ PATH، ولا يوجد SDK تحت `/opt` أو `~`. |
| Flutter على جهاز علي (Mac M3) | موجود حسب السياق السابق (Unity 6.3 مثبَّت، وخبرة Flutter)، لكن **إصدار Flutter/Dart غير مؤكَّد** — يجب تأكيده قبل Phase 1. |
| Android / iOS settings | لا توجد — مشروع جديد تمامًا، وستُنشأ الإعدادات الافتراضية من `flutter create`. |
| Backend / حسابات / APIs | لا يوجد، ولا يُحتاج — التطبيق Offline بالكامل كما هو مطلوب. |

**الخلاصة:** هذا **مشروع جديد من الصفر**، وليس تعديلًا على مشروع قائم. لا يوجد شيء يُحذف أو يُستبدل، ولا يوجد أي تعارض مع ملفات موجودة.

---

## 2. ما الذي يمكن إعادة استخدامه / ما الذي يحتاج إلى إنشاء

**قابل لإعادة الاستخدام (معرفة/نمط فقط):**
- نمط Clean Architecture: Presentation / Domain / Data / Core.
- نمط BLoC/Cubit وإدارة الحالة.
- خبرة التعامل مع التواريخ والـ API contracts من مشروع Serv5 Hub.

**يحتاج إلى إنشاء (كل شيء):**
- مشروع Flutter جديد + إعدادات Android/iOS.
- كل الـ Features: Periods, Transactions, Categories, Budgets, Savings Goals, Recurring, Payment Methods, Statistics, Backup/Restore, Settings.
- قاعدة البيانات Drift/SQLite كاملة + Migrations.
- Localization عربي/إنجليزي (ARB) + RTL/LTR.
- Theme فاتح/داكن + Design System.
- كل الاختبارات (Unit / Repository / Widget / Integration).

---

## 3. Proposed Architecture — المعمارية المقترحة

Feature-first Clean Architecture، لكل Feature مجلد مستقل:

```
lib/
  core/            # theme, constants, utils, errors, money, dates, DI
  data/            # drift database, DAOs, repositories impl, backup
  domain/          # entities, repositories (abstract), use cases
  features/
    periods/       # FinancialPeriods + Reset — قلب النظام
    transactions/  # add/edit/list/search/filter
    categories/
    budgets/
    savings_goals/
    recurring/
    payment_methods/
    statistics/
    settings/      # currency, language, theme, backup/restore
  app.dart / main.dart
```

**القواعد الملزمة:**
- لا Business Logic داخل Widgets، ولا `setState` لإدارة حالة الـ Features الأساسية.
- Cubit (`flutter_bloc`) + GetIt للـ DI + Repository Pattern.
- المبالغ تُخزَّن **Integer بالوحدة الصغرى** (قرش/cent) لتجنب أخطاء الـ float.
- التواريخ تُخزَّن بصيغة موحَّدة (ISO / epoch) وبمنطقة زمنية واحدة.
- لا Freezed، ولا Code Generation غير الضروري — **باستثناء Drift** (انظر القرار رقم 1 أدناه).

---

## 4. Database Design — تصميم قاعدة البيانات

| الجدول | أهم الأعمدة |
|---|---|
| `financial_periods` | `id, name, start_date, end_date (nullable), opening_balance (minor units), closing_balance (nullable), status (active/closed), notes, created_at, closed_at` — قيد: دورة نشطة واحدة فقط. |
| `transactions` | `id, type (income/expense), amount_minor, category_id, period_id, title, description, date, time, payment_method_id, notes, created_at, updated_at` — `period_id` يُحفَظ كـ snapshot وقت الإنشاء + يُشتق من التاريخ، ولا يتغيّر عند التصفير. |
| `categories` | `id, name, type (income/expense), icon, color, is_default, created_at` — افتراضية عند أول تشغيل (10 مصروفات + 6 دخل كما في المواصفة). |
| `budgets` | `id, period_id, category_id (nullable = ميزانية إجمالية), limit_minor, created_at` — مرتبطة بالدورة، لا بالشهر الميلادي. |
| `savings_goals` | `id, name, target_minor, saved_minor, target_date (nullable), icon, created_at` + جدول `goal_movements` (إضافة/سحب موثَّقة، لا تُحسب كمصروف). |
| `recurring_transactions` | `id, type, amount_minor, category_id, frequency (daily/weekly/monthly/yearly), start_date, end_date (nullable), is_active, last_generated_date` — `last_generated_date` + قيد فريد (recurring_id + due_date) يمنع التكرار عند إعادة التشغيل. |
| `payment_methods` | `id, name, type (cash/bank/credit/debit/wallet/other), is_active` — افتراضية: Cash, Bank Account, Credit/Debit Card, Mobile Wallet. |
| `app_settings` | `key, value` — العملة، اللغة، الـ Theme. (SharedPreferences للإعدادات البسيطة فقط كما في المواصفة؛ الإعدادات المالية في DB). |

**قواعد سلامة البيانات:**
- Foreign Keys مفعَّلة + Indexes على `(date)`, `(period_id)`, `(category_id)`.
- عمليات مركّبة (إغلاق دورة + فتح جديدة) داخل **DB Transaction واحدة** — إما تنجح كلها أو لا شيء.
- منع دورة نشطة ثانية ومنع التداخل: فحص `start_date` الجديدة > `end_date` (أو آخر يوم قبلها) للدورة السابقة؛ إن لم تُحدَّد نهاية، تُغلق السابقة تلقائيًا في اليوم السابق لبداية الجديدة.
- معاملة بتاريخ في دورة مغلقة: **لا تُعاد فتح الدورة تلقائيًا** — تُحفظ بتاريخها الأصلي ودورتها الأصلية، مع تنبيه واضح للمستخدم. (البديل: رفض الإضافة — يُحسم بقرار علي، انظر §8).
- لا يُحذف تصنيف مرتبط بمعاملات إلا بعد نقلها لتصنيف آخر أو تصنيف "Other"، مع تأكيد.
- Migrations محفوظة — لا حذف بيانات عند تحديث التطبيق.

---

## 5. Financial Periods — قلب النظام (التصميم قبل التنفيذ)

- **فصل صريح بين رقمين في كل شاشة:** `Period Net` (صافي حركة الدورة، يبدأ من 0) و`Total Actual Balance` (الرصيد المتراكم الحقيقي، لا يُصفَّر أبدًا).
- `opening_balance` للدورة الجديدة = `closing_balance` للدورة السابقة (محسوب: رصيد البداية + صافي الحركة)، مع حقل تعديل افتتاحي موثَّق إن لزم.
- التصفير = إغلاق دورة + فتح أخرى فقط. لا حذف معاملات، لا تغيير تواريخ، لا تصفير رصيد.
- كل الإحصائيات والميزانيات والرسوم البيانية تُحسب **حسب الدورة النشطة/المختارة**، مع إمكانية عرض دورة سابقة كاملة (Dashboard + معاملات + تقارير + ميزانية).
- **سيناريو القبول** (5 يناير → 11 فبراير، دخل 10,000 / مصروف 4,000، صافي 6,000، دورة جديدة 12 فبراير بصافي 0 ورصيد متراكم محفوظ) سيكون أول Integration Test في Phase 2.

---

## 6. Dependencies — المطلوبة

| الحزمة | الاستخدام | ملاحظة |
|---|---|---|
| `flutter_bloc` | Cubit لإدارة الحالة | مطلوبة |
| `get_it` | Dependency Injection | مطلوبة |
| `drift` + `drift_flutter` (+ `sqlite3_flutter_libs`) | Local DB + SQLite | مطلوبة حسب المواصفة — **تتطلب `build_runner` (Code Generation)**، انظر القرار 1 |
| `shared_preferences` | إعدادات بسيطة فقط | مطلوبة |
| `fl_chart` | الرسوم البيانية | مطلوبة |
| `intl` + `flutter_localizations` | عملات/تواريخ + عربي/إنجليزي RTL/LTR | مطلوبة |
| `equatable` | مقارنة الـ States | صغيرة، مقبولة |
| `path`, `file_picker`, `share_plus` | Backup JSON / CSV Export | في Phase 6 |
| `local_auth` | بصمة/PIN (اختياري) | في Phase 6، حسب دعم المنصة |
| `uuid` | معرِّفات مستقرة للـ Backup/Sync المستقبلي | صغيرة |

**لن تُستخدم:** Freezed، ولا أي باكدج لمجرد أنها شائعة، ولا Analytics/Tracking.

---

## 7. UI/UX Plan — خطة التصميم

- **الأسلوب:** Minimalist — Modern Finance Dashboard، ألوان هادئة، Cards مدروسة، مساحات بيضاء، Animations خفيفة.
- **التنقّل:** Bottom Navigation (Home / Transactions / Statistics / Budgets / Settings) + زر مركزي بارز لإضافة معاملة + وصول سريع من الـ Dashboard إلى Financial History وStart New Period.
- **الشاشات:** Home Dashboard (رصيد + دخل/مصروف الدورة + صافي + ميزانية + رسم بياني + حسب التصنيف + آخر المعاملات + اسم/تواريخ الدورة)، Transactions (بحث + فلترة نوع/تصنيف/تاريخ/دورة/دفع + ترتيب + تعديل/حذف بتأكيد)، Add/Edit Transaction (شاشة موحدة + Validation + إضافة تصنيف جديد مباشرة)، Categories، Statistics، Budgets، Savings Goals، Recurring، Financial History، Settings.
- **الحالات:** كل Feature تتعامل مع Initial / Loading / Success / Empty / Error / Validation — ولا بيانات وهمية في التطبيق النهائي (Sample Data للـ Seeding في التطوير فقط).
- **اللغة:** عربي/إنجليزي بملفات ARB، ولا نصوص مباشرة داخل Widgets. العملة مرنة (EGP/USD/EUR/GBP…) وتغييرها **لا يحوِّل** قيم المعاملات القديمة.

---

## 8. Risks and Technical Decisions — المخاطر والقرارات

### مخاطر التنفيذ
1. **لا يوجد Flutter SDK على جهاز Muse** — البناء والاختبار هنا يتطلبان تثبيت SDK أولًا؛ وبناء iOS مستحيل على Linux أصلًا (يحتاج Mac). الاختبار النهائي على iOS سيكون على جهاز علي.
2. **Drift مقابل "لا Code Generation":** المواصفة تطلب Drift **و** تمنع الـ Code Generation غير الضروري — وهما متعارضان جزئيًا، لأن Drift يحتاج `build_runner`. البديل `sqflite` بكود يدوي (لا Codegen) لكن كود أطول وأخطاء أكثر.
3. **منطق الدورات:** التداخل، الدورة المغلقة، المعاملة بتاريخ قديم، والرصيد الافتتاحي — أي خطأ هنا يفسد كل الأرقام. لذلك Phase 2 كاملة مخصصة له قبل أي Feature أخرى.
4. **المعاملات المتكررة:** خطر إنشاء نسخ مكررة عند إعادة التشغيل — يُمنع بـ `last_generated_date` + قيد فريد، ويُختبر صراحةً.
5. **Backup/Restore:** الاستيراد يستبدل البيانات — خطر فقدانها إن فشل الاستيراد في المنتصف. الحل: التحقق من الملف + نسخة احتياطية تلقائية قبل الاستبدال، ولا حذف إلا بعد نجاح الاستيراد.
6. **تغيير العملة:** يجب ألا يغيّر معنى القيم القديمة — يُحفظ رمز العملة وقت المعاملة، ولا يُعاد حسابها.

### قرارات تحتاج موافقة علي قبل Phase 1
1. **Drift أم sqflite؟** المقترح: **Drift** (أقوى وأكثر أمانًا، ومواصفتك تسمّيه صراحةً) مع قبول `build_runner` كـ Code Generation ضروري ومحدود به. البديل sqflite إن رفضت الـ Codegen تمامًا.
2. **أين يُنشأ المشروع؟** المقترح: هنا في الـ workspace (`workspace/personal-expense-tracker/`) بعد تثبيت Flutter SDK، ثم تنقله على الـ Mac للبناء على iOS. البديل: تنشئه أنت على الـ Mac وترسله.
3. **الافتراضيات:** العملة **EGP** واللغة **العربية**؟ (قابلة للتغيير من الإعدادات).
4. **معاملة بتاريخ في دورة مغلقة:** المقترح: تُحفظ في دورتها الأصلية مع تنبيه واضح، ولا تُعاد فتح الدورة. البديل: رفض الحفظ.
5. **رصيد بداية أول دورة:** المقترح: يدخله المستخدم عند أول تشغيل (0 افتراضيًا)، ويُوثَّق كتعديل افتتاحي.
6. **الإشعارات والبصمة/PIN:** المقترح: تأجيلهما لـ Phase 6 (اختياري)، لا في الأساس.

---

## 9. Implementation Roadmap — خطة التنفيذ

| المرحلة | المحتوى | بوابة الخروج |
|---|---|---|
| **Phase 1 — Foundation** | إنشاء المشروع، المعمارية، Dependencies، Theme، Localization، DB + DI + Navigation | `flutter analyze` نظيف + التطبيق يعمل فارغًا |
| **Phase 2 — Financial Core** | Financial Periods + التصفير اليدوي + الرصيد الافتتاحي/الختامي + ربط المعاملة بدورتها + اختبارات سلامة العمليات | سيناريو القبول (§5) ينجح كـ Integration Test |
| **Phase 3 — Core Transactions** | Dashboard + Transactions + Add/Edit + Categories + Payment Methods | كل عملية مرتبطة بالـ DB |
| **Phase 4 — Financial Insights** | Statistics + Reports + Budgets | كل الأرقام حسب الدورة المختارة |
| **Phase 5 — Advanced** | Savings Goals + Recurring Transactions (+ Notifications إن أُقرّت) | لا تكرار غير مقصود |
| **Phase 6 — Data Management** | Backup/Restore JSON + CSV Export + Settings (+ Biometric/PIN إن أُقرّ) | استعادة ناجحة من نسخة احتياطية |
| **Phase 7 — QA** | Unit/Widget/Integration Tests + Performance + Android Build + iOS Build (على Mac) | كل بنود Definition of Done الـ 15 |

**قاعدة العمل:** مرحلة واحدة في كل مرة، تقرير بعد كل مرحلة (الملفات + نتائج الاختبارات + القرارات)، ولا انتقال للمرحلة التالية قبل التحقق من الحالية — ومراجعتك قبل أي Submit/نشر، حسب قاعدتك الثابتة.

---

## 10. Definition of Done (المرجعية)

الـ 15 بندًا في المواصفة (§21) — وأهمها: كل الشاشات تعمل ومربوطة بالـ DB، الحسابات صحيحة، البيانات تستمر بعد إعادة التشغيل، لا أزرار شكلية، لا أخطاء Build/Analyzer، Backup/Restore يعملان فعليًا، عربي/إنجليزي + RTL/LTR، تحكم يدوي كامل في بداية كل دورة، التصفير لا يحذف ولا يصفّر الرصيد، والرجوع لأي دورة سابقة ممكن.

---

*أُعدّ هذا التقرير كمرحلة فحص وتحليل فقط — لم يُكتب أو يُعدَّل أي كود.*
