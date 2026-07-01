# SRS تقنية للباك اند المستقل

## مشروع أرى وطن / Tory Taxi Backend

إصدار الوثيقة: 1.0  
تاريخ الإعداد: 2026-04-04  
نوع الوثيقة: Software Requirements Specification  
الغرض: تمكين بناء Backend مستقل اعتمادًا على المشروع الحالي بعد فصل كامل عن Flutter.

## 1. مقدمة

### 1.1 الهدف
هذه الوثيقة تصف المتطلبات التقنية والوظيفية وغير الوظيفية لباك اند مستقل يخدم تطبيق "أرى وطن / Tory Taxi"، اعتمادًا على ما هو ظاهر في المشروع الحالي، مع إعادة تنظيمه ضمن طبقة خدمية مستقلة يمكن أن تخدم:

- تطبيق Flutter الحالي
- لوحات تشغيل مستقبلية
- تطبيق المندوب/السائق
- أي Clients أخرى لاحقًا

### 1.2 نطاق الوثيقة
هذه الوثيقة تغطي:

- حدود النظام الخلفي
- الوحدات الرئيسية
- نموذج البيانات المنطقي
- واجهات API
- قواعد الأعمال
- متطلبات الأمن
- متطلبات الأداء والتشغيل
- خطة الفصل عن الفرونت اند

### 1.3 مصادر التحليل
تم بناء هذه الوثيقة اعتمادًا على:

- المشروع الحالي في [lib](C:\Users\almrs\Desktop\ara_oatan_app-main\lib)
- طبقة Firestore schema في [lib/backend/schema](C:\Users\almrs\Desktop\ara_oatan_app-main\lib\backend\schema)
- Cloud Functions في [firebase/functions](C:\Users\almrs\Desktop\ara_oatan_app-main\firebase\functions)
- Custom Cloud Functions في [firebase/custom_cloud_functions](C:\Users\almrs\Desktop\ara_oatan_app-main\firebase\custom_cloud_functions)
- قواعد Firestore في [firebase/firestore.rules](C:\Users\almrs\Desktop\ara_oatan_app-main\firebase\firestore.rules)

### 1.4 ملاحظات مهمة
- بعض التفاصيل في هذه الوثيقة مستنتجة من الكود الحالي وليست موثقة رسميًا داخل المشروع.
- بعض الشاشات الحالية في FlutterFlow تحمل طابعًا تجريبيًا، لذلك اعتمدت الوثيقة على التدفقات الأقوى والأوضح فقط.
- عند التعارض بين واقع الكود الحالي وما هو مناسب معماريًا، تم اعتماد ما يصلح لبناء Backend مستقل وقابل للتوسع.

## 2. الرؤية المعمارية

### 2.1 وصف عام
الباك اند المطلوب يجب أن يكون `Source of Truth` الوحيد لكل من:

- الهوية والصلاحيات
- بيانات المستخدمين
- المحتوى الجغرافي والسياحي
- الحجوزات
- التسعير
- الدفع
- المحفظة
- التتبع
- المحادثات
- الدعم الفني
- طلبات الشركاء

### 2.2 أسلوب المعمارية المقترح
المعمارية المقترحة:

- `REST API` أساسي
- خدمات domain modular
- jobs/background workers
- webhooks للتكاملات الخارجية
- storage مستقل للملفات
- authorization مركزي

### 2.3 التوصية التقنية
الاختيار المقترح لبناء الباك اند:

- `Node.js + NestJS`

السبب:

- مناسب لميراث JavaScript الحالي
- يسهل بناء وحدات Modules واضحة
- مناسب للـ DTOs والـ validation والـ guards
- جيد للتكامل مع Firebase أو PostgreSQL

## 3. حدود النظام

### 3.1 ما يدخل ضمن الباك اند
- إدارة المستخدمين
- إدارة الأدوار والصلاحيات
- إدارة الدول والمدن والقرى
- إدارة الأماكن السياحية
- اقتراح أماكن جديدة
- إنشاء الحجوزات
- حساب الأسعار
- جدولة الرحلات
- نشر الطلب للمندوبين
- قبول/رفض الطلب
- الدفع الإلكتروني
- المحفظة والمعاملات
- المحادثات
- التتبع
- الدعم الفني
- طلبات الشراكة
- الإشعارات
- المهام المجدولة

### 3.2 ما لا يدخل ضمن الباك اند
- تصميم الواجهة
- التنقل بين صفحات العميل
- التخزين المحلي غير الحرج
- التحقق الشكلي البسيط داخل الواجهة

## 4. أصحاب المصلحة والأدوار

### 4.1 الأدوار الرئيسية
- `Customer`: العميل/السائح
- `DriverGuide`: المندوب أو السائق أو المرشد
- `PartnerApplicant`: مقدم طلب شراكة
- `Operator`: فريق التشغيل
- `Admin`: الإدارة العليا
- `SupportAgent`: الدعم الفني

### 4.2 صلاحيات عالية المستوى
- العميل: حجز، دفع، عناوين، محفظة، دعم، محادثة
- المندوب: استلام الطلب، القبول، تتبع التنفيذ، المحادثة
- فريق التشغيل: مراجعة، تفعيل، توزيع، متابعة
- الإدارة: كامل الصلاحيات

## 5. حالات الاستخدام الأساسية

### UC-01 تسجيل مستخدم جديد
1. يدخل المستخدم بيانات التسجيل.
2. ينشئ النظام الحساب.
3. ينشئ ملف مستخدم افتراضي.
4. يعيد access token وبيانات المستخدم.

### UC-02 استعراض الوجهات والأماكن
1. يطلب العميل قائمة الدول/المناطق/الأماكن.
2. يعيد الباك اند البيانات مع الفلاتر والتصنيفات.

### UC-03 إنشاء عرض سعر للحجز
1. يرسل العميل بيانات الرحلة.
2. يتحقق الباك اند من صحة المدخلات.
3. يحسب:
   - مدة الحجز
   - نوع السيارة
   - رسوم السائق
   - رسوم التطبيق
   - الضريبة
4. يعيد quote رسمي.

### UC-04 إنشاء حجز
1. يرسل العميل quote أو booking request.
2. ينشئ الباك اند الحجز.
3. يحدد حالته الأولية.
4. يربطه بالعنوان والموعد وطريقة الدفع.

### UC-05 دفع الحجز
1. يطلب العميل بدء الدفع.
2. ينشئ الباك اند payment session أو intent.
3. يتحقق لاحقًا من النتيجة عبر webhook أو polling.
4. يحدث حالة الدفع والحجز.

### UC-06 تعيين مندوب
1. ينشر النظام الطلب للمندوبين المطابقين.
2. يقبل أحدهم الطلب.
3. يثبت النظام التعيين.
4. يغلق فرصة القبول على الآخرين.

### UC-07 إرسال رسالة داخل الطلب
1. يرسل أحد الطرفين رسالة.
2. يحفظها الباك اند.
3. يولد إشعارًا للطرف الآخر.

### UC-08 شحن المحفظة
1. يبدأ المستخدم عملية شحن.
2. ينفذ الباك اند الدفع.
3. ينشئ Transaction Ledger.
4. يحدث الرصيد.

### UC-09 إنشاء تذكرة دعم
1. يرسل المستخدم وصفًا وتصنيفًا ورسالة.
2. ينشئ الباك اند التذكرة.
3. يحدد الحالة `OPEN`.

### UC-10 تقديم طلب شريك نجاح
1. يرسل مقدم الطلب بيانات الجهة والموقع والمرفقات.
2. ينشئ الباك اند طلب شراكة قيد المراجعة.
3. يرسل إشعارًا داخليًا لفريق التشغيل.

## 6. المتطلبات الوظيفية

## 6.1 Auth Module

### FR-AUTH-01
يجب أن يدعم النظام:

- البريد الإلكتروني وكلمة المرور
- Google Sign-In
- Apple Sign-In عند الحاجة
- refresh tokens أو session tokens

### FR-AUTH-02
يجب أن يربط كل مستخدم بدور واحد على الأقل.

### FR-AUTH-03
يجب أن يوفر endpoint لاسترجاع المستخدم الحالي وصلاحياته.

## 6.2 Users Module

### FR-USER-01
يجب أن يحتفظ النظام بالبيانات التالية على الأقل:

- id
- الاسم
- البريد
- رقم الجوال
- الصورة
- اللغة
- الحالة
- الدور

### FR-USER-02
يجب أن يتيح النظام تحديث الملف الشخصي.

### FR-USER-03
يجب أن يدعم إدارة العناوين:

- إنشاء
- تعديل
- حذف
- تفعيل عنوان افتراضي

### FR-USER-04
يجب أن يدعم طلب حذف الحساب كعملية workflow وليس حذفًا مباشرًا فقط.

## 6.3 Geography Module

### FR-GEO-01
يجب أن يدير النظام:

- الدول
- المدن/المناطق
- القرى/الأحياء

### FR-GEO-02
يجب أن تدعم هذه البيانات:

- التفعيل
- الترتيب
- البحث
- الترجمة إن أمكن

## 6.4 Places Module

### FR-PLACE-01
يجب أن يدعم النظام إدارة الأماكن السياحية.

### FR-PLACE-02
كل مكان يجب أن يدعم على الأقل:

- الاسم
- الوصف
- الصور
- الموقع الجغرافي
- العنوان النصي
- التصنيف
- المدينة/المنطقة
- حالة التفعيل

### FR-PLACE-03
يجب أن يدعم النظام اقتراح أماكن جديدة من قبل المستخدمين.

### FR-PLACE-04
يجب أن تمر الأماكن المقترحة بمراجعة قبل النشر.

## 6.5 Vehicle Module

### FR-CAR-01
يجب أن يدعم النظام أنواع السيارات.

### FR-CAR-02
لكل نوع سيارة يجب أن يدعم:

- الاسم
- السعر الأساسي أو الأجرة
- الحد الأدنى للساعات
- القرى/المناطق المدعومة
- صورة
- حالة التفعيل
- أي قواعد خصم/عمولة

## 6.6 Booking Module

### FR-BOOK-01
يجب أن يدعم النظام نوعي الحجز:

- حجز بمسار يحدده العميل
- حجز مع سائق/مرشد يحدد الجولة

### FR-BOOK-02
يجب أن يقبل النظام بيانات الحجز التالية على الأقل:

- customerId
- bookingType
- currentLocation
- addressId أو pickup address
- village/city
- selected places
- scheduledAt أو immediate
- vehicleTypeId
- extraHours
- paymentMethod

### FR-BOOK-03
يجب أن يولد النظام Quote رسمي قبل إنشاء الحجز النهائي.

### FR-BOOK-04
يجب أن ينشئ النظام Booking برقم مرجعي فريد.

### FR-BOOK-05
يجب أن يحتفظ النظام بتاريخ تغيّر حالة الحجز.

### FR-BOOK-06
يجب أن يدعم النظام:

- عرض قائمة الحجوزات
- عرض التفاصيل
- الإلغاء
- استرجاع الحالة

## 6.7 Pricing Module

### FR-PRICE-01
يجب أن تكون التسعيرة محسوبة داخل الباك اند فقط.

### FR-PRICE-02
عناصر التسعير:

- تكلفة السيارة/الساعة
- تكلفة المندوب/المرشد
- رسوم التطبيق
- الضريبة
- الساعات الإضافية
- أي خصومات أو عمولات

### FR-PRICE-03
يجب أن تعيد خدمة التسعير breakdown واضحًا.

## 6.8 Dispatch Module

### FR-DISPATCH-01
يجب أن يرشح النظام المندوبين اعتمادًا على:

- المنطقة/القرية
- نوع السيارة
- التفعيل
- حالة التوفر

### FR-DISPATCH-02
يجب أن يسمح للمندوب بـ:

- قبول الطلب
- رفض الطلب
- تحديث الموقع
- تحديث حالة التنفيذ

### FR-DISPATCH-03
لا يجوز قبول نفس الحجز من أكثر من مندوب.

## 6.9 Payment Module

### FR-PAY-01
يجب أن يدعم النظام طرق دفع مثل:

- Cash
- Online Payment
- Apple Pay عند توفر المزود
- STC Pay عند تكاملها الفعلي

### FR-PAY-02
يجب ألا يخزن النظام:

- رقم البطاقة الكامل
- CVV

### FR-PAY-03
يجب أن يحتفظ النظام فقط بـ:

- token من مزود الدفع
- last4
- brand
- expiry masked data

### FR-PAY-04
يجب أن يدعم:

- payment intent/session
- payment verification
- refund/void
- payment history

## 6.10 Wallet Module

### FR-WALLET-01
يجب أن ينشئ النظام محفظة لكل مستخدم عند الحاجة.

### FR-WALLET-02
يجب أن يدعم:

- عرض الرصيد
- شحن الرصيد
- الخصم
- الاسترداد
- سجل المعاملات

### FR-WALLET-03
يجب أن يكون تحديث الرصيد مبنيًا على ledger وليس على تعديل عشوائي فقط.

## 6.11 Chat Module

### FR-CHAT-01
يجب أن يدعم النظام المحادثة داخل سياق الحجز.

### FR-CHAT-02
كل رسالة يجب أن ترتبط على الأقل بـ:

- bookingId
- senderId
- message
- createdAt
- messageType

### FR-CHAT-03
يجب أن يولد النظام إشعارًا عند وجود رسالة جديدة.

## 6.12 Tracking Module

### FR-TRACK-01
يجب أن يدعم النظام تحديث موقع المندوب أثناء الرحلة.

### FR-TRACK-02
يجب أن يتيح للعميل عرض آخر موقع معروف أو مسار الرحلة.

## 6.13 Support Module

### FR-SUPPORT-01
يجب أن يدعم النظام إنشاء تذاكر دعم.

### FR-SUPPORT-02
بيانات التذكرة:

- subject أو description
- category
- message
- status
- userId
- timestamps

### FR-SUPPORT-03
الحالات الأساسية:

- OPEN
- IN_PROGRESS
- RESOLVED
- CLOSED

## 6.14 Partner Module

### FR-PARTNER-01
يجب أن يدعم طلبات الشركاء من أنواع:

- جهة حكومية
- شركة/منظمة
- فرد

### FR-PARTNER-02
بيانات الطلب:

- بيانات الجهة
- رقم التواصل
- الموقع
- وصف النشاط
- الصور
- المستندات
- الحالة

### FR-PARTNER-03
الحالات الأساسية:

- SUBMITTED
- UNDER_REVIEW
- APPROVED
- REJECTED

## 6.15 Notification Module

### FR-NOTIFY-01
يجب أن يدعم النظام:

- Push notifications
- notifications داخلية
- WhatsApp في بعض السيناريوهات
- Email عند الحاجة

### FR-NOTIFY-02
يجب أن تكون الإشعارات مبنية على events وليست مبعثرة داخل الواجهة.

## 7. حالات الحجز والحالة التشغيلية

### 7.1 حالات الحجز المقترحة
- `DRAFT`
- `QUOTED`
- `PENDING_PAYMENT`
- `PAID`
- `PENDING_DRIVER_ACCEPTANCE`
- `ASSIGNED`
- `IN_PROGRESS`
- `COMPLETED`
- `CANCELLED`
- `EXPIRED`
- `REFUNDED`

### 7.2 انتقالات الحالة

```text
DRAFT -> QUOTED -> PENDING_PAYMENT -> PAID -> PENDING_DRIVER_ACCEPTANCE
PENDING_DRIVER_ACCEPTANCE -> ASSIGNED
ASSIGNED -> IN_PROGRESS
IN_PROGRESS -> COMPLETED
أي حالة مناسبة -> CANCELLED
PENDING_DRIVER_ACCEPTANCE -> EXPIRED
PAID/CANCELLED -> REFUNDED (عند تحقق شروط الاسترداد)
```

## 8. نموذج البيانات المنطقي

## 8.1 User
الحقول الأساسية:

- id
- fullName
- email
- phone
- photoUrl
- language
- role
- isActive
- createdAt
- updatedAt

## 8.2 Address
- id
- userId
- title
- fullAddress
- lat
- lng
- villageId
- isDefault
- isActive

## 8.3 Country
- id
- name
- code
- currency
- currencySymbol
- vatRate
- isVatEnabled
- isActive

## 8.4 City / Village
- id
- countryId
- cityId اختياري للقرية
- name
- isActive

## 8.5 Place
- id
- name
- description
- categoryId
- countryId
- cityId
- villageId
- lat
- lng
- address
- images[]
- features[]
- rating
- isSuggested
- isApproved
- createdBy

## 8.6 VehicleType
- id
- name
- code
- baseRate
- minimumHours
- imageUrl
- supportedVillageIds[]
- isActive

## 8.7 Booking
- id
- bookingNumber
- customerId
- assignedDriverId
- bookingType
- pickupAddressId
- pickupLat
- pickupLng
- currentVillageId
- scheduledAt
- startAt
- endAt
- status
- paymentStatus
- paymentMethod
- vehicleTypeId
- quoteId
- totals
- notes
- createdAt
- updatedAt

## 8.8 BookingItem
- id
- bookingId
- placeId
- orderIndex
- nameSnapshot
- locationSnapshot

## 8.9 Quote
- id
- customerId
- requestPayload
- vehicleCost
- driverCost
- appFee
- vat
- discount
- total
- currency
- expiresAt

## 8.10 PaymentMethod
- id
- userId
- provider
- token
- brand
- last4
- expMonth
- expYear
- isDefault
- isActive

## 8.11 PaymentTransaction
- id
- bookingId
- walletId اختياري
- userId
- provider
- providerRef
- amount
- currency
- type
- status
- rawCallbackHash
- createdAt
- updatedAt

## 8.12 Wallet
- id
- userId
- currency
- balance
- isActive
- updatedAt

## 8.13 WalletLedger
- id
- walletId
- userId
- amount
- direction
- sourceType
- sourceId
- status
- description
- createdAt

## 8.14 ChatMessage
- id
- bookingId
- senderId
- senderRole
- message
- messageType
- createdAt

## 8.15 DriverLocation
- id
- bookingId
- driverId
- lat
- lng
- heading
- speed
- capturedAt

## 8.16 SupportTicket
- id
- userId
- subject
- category
- message
- status
- priority
- createdAt
- updatedAt

## 8.17 PartnerApplication
- id
- applicantUserId
- entityType
- companyName
- phone
- countryId
- cityId
- villageId
- lat
- lng
- businessDescription
- servicesDescription
- mediaFiles[]
- documentFiles[]
- status
- createdAt
- updatedAt

## 9. واجهات API

## 9.1 Auth APIs
- `POST /v1/auth/register`
- `POST /v1/auth/login`
- `POST /v1/auth/logout`
- `POST /v1/auth/refresh`
- `GET /v1/auth/me`

## 9.2 User APIs
- `GET /v1/users/me`
- `PATCH /v1/users/me`
- `POST /v1/users/me/photo`
- `GET /v1/users/me/addresses`
- `POST /v1/users/me/addresses`
- `PATCH /v1/users/me/addresses/:id`
- `DELETE /v1/users/me/addresses/:id`
- `POST /v1/users/me/delete-request`

## 9.3 Geography APIs
- `GET /v1/countries`
- `GET /v1/countries/:id/cities`
- `GET /v1/cities/:id/villages`

## 9.4 Places APIs
- `GET /v1/places`
- `GET /v1/places/:id`
- `POST /v1/place-suggestions`

## 9.5 Vehicle APIs
- `GET /v1/vehicle-types`
- `GET /v1/vehicle-types/:id`

## 9.6 Booking APIs
- `POST /v1/quotes`
- `POST /v1/bookings`
- `GET /v1/bookings`
- `GET /v1/bookings/:id`
- `POST /v1/bookings/:id/cancel`
- `POST /v1/bookings/:id/confirm-schedule`
- `GET /v1/bookings/:id/tracking`

## 9.7 Dispatch APIs
- `GET /v1/driver/bookings/offers`
- `POST /v1/driver/bookings/:id/accept`
- `POST /v1/driver/bookings/:id/reject`
- `POST /v1/driver/bookings/:id/status`
- `POST /v1/driver/bookings/:id/location`

## 9.8 Payment APIs
- `POST /v1/payment-methods`
- `GET /v1/payment-methods`
- `DELETE /v1/payment-methods/:id`
- `POST /v1/payments/booking/:bookingId/intent`
- `POST /v1/payments/webhooks/:provider`
- `GET /v1/payments/:id`
- `POST /v1/payments/:id/refund`

## 9.9 Wallet APIs
- `GET /v1/wallet`
- `GET /v1/wallet/ledger`
- `POST /v1/wallet/top-up/intent`
- `POST /v1/wallet/withdraw/request`

## 9.10 Chat APIs
- `GET /v1/bookings/:id/messages`
- `POST /v1/bookings/:id/messages`

## 9.11 Support APIs
- `GET /v1/support/tickets`
- `POST /v1/support/tickets`
- `GET /v1/support/tickets/:id`
- `POST /v1/support/tickets/:id/reply`

## 9.12 Partner APIs
- `POST /v1/partner-applications`
- `GET /v1/partner-applications/:id`

## 10. المتطلبات غير الوظيفية

## 10.1 الأمان
- يجب حماية كل endpoint بالـ authentication المناسب.
- يجب تطبيق authorization حسب الدور والملكية.
- يجب تخزين الأسرار في secret manager فقط.
- يجب تشفير الاتصال عبر HTTPS.
- يجب منع تخزين بيانات البطاقة الخام وCVV.
- يجب تسجيل audit logs للأحداث الحساسة.

## 10.2 الأداء
- زمن استجابة endpoints القراءة الشائعة أقل من 500ms في المتوسط قدر الإمكان.
- زمن إنشاء quote أقل من 1 ثانية في الوضع الطبيعي.
- النظام يجب أن يدعم زيادة المستخدمين والمندوبين تدريجيًا.

## 10.3 الاعتمادية
- لا يجوز فقدان سجل الدفع أو ledger.
- كل عملية مالية يجب أن تكون idempotent.
- Webhooks يجب أن تدعم retries دون تكرار الأثر المالي.

## 10.4 التوسع
- يجب أن تكون الوحدات مستقلة نسبيًا.
- يجب أن يكون بالإمكان إضافة مزود دفع جديد دون تعديل جذري.
- يجب دعم تعدد الدول والعملات مستقبلًا.

## 10.5 القابلية للصيانة
- كل module يجب أن يحتوي:
  - controller
  - service
  - repository
  - DTOs
  - validators
  - tests

## 10.6 الرصد والمراقبة
- يجب توفير structured logging.
- يجب توفير metrics أساسية.
- يجب تتبع أخطاء الدفع والتكاملات الخارجية.

## 11. الأمن والامتثال

### 11.1 بيانات الدفع
من واقع المشروع الحالي، يوجد تعامل غير مناسب مع بيانات البطاقة في الواجهة الحالية. في الباك اند الجديد يجب اعتماد:

- tokenization فقط
- PCI-safe provider integration
- last4 + brand فقط للتخزين

### 11.2 حماية الموارد
- يجب عدم السماح بوصول مباشر من العميل إلى قاعدة البيانات الحرجة.
- قاعدة البيانات يجب أن تكون خلف API فقط للعمليات الحساسة.

### 11.3 التتبع والمراجعة
يجب تسجيل:

- من أنشأ الحجز
- من غيّر الحالة
- من نفذ الاسترداد
- من عدّل الدعم
- من فعّل الشريك أو المكان

## 12. التكاملات الخارجية

### 12.1 الخرائط والموقع
- Google Maps APIs
- OpenCage أو مزود reverse geocoding
- OSRM أو مزود routing لحساب الوقت/المسافة

### 12.2 الدفع
- Moyasar
- Braintree
- Webhooks provider-specific

### 12.3 الإشعارات
- Firebase Cloud Messaging
- WhatsApp gateway

### 12.4 أنظمة النقل والتنظيم
- Wasl / ELM إن كانت مطلوبة تشغيليًا في النطاق الفعلي

## 13. قواعد الأعمال

### BR-01
لا يجوز إنشاء حجز نهائي دون quote صالح.

### BR-02
لا يجوز تثبيت الدفع دون تحقق نهائي من مزود الدفع.

### BR-03
لا يجوز قبول الحجز من أكثر من مندوب واحد.

### BR-04
إلغاء الحجز التلقائي يجب أن يتم بعد مهلة محددة إذا لم يتم قبول الحجز.

### BR-05
العميل لا يمكنه تعديل بيانات حجز في حالات متقدمة مثل `IN_PROGRESS` إلا حسب السياسة.

### BR-06
كل حركة مالية يجب أن تنتج ledger entry.

### BR-07
أي refund يجب أن يرتبط بمعاملة أصلية.

### BR-08
طلب الشريك لا يصبح نشطًا دون اعتماد إداري.

## 14. الأخطاء والاستجابات القياسية

صيغة الاستجابة المقترحة:

```json
{
  "success": false,
  "code": "BOOKING_NOT_FOUND",
  "message": "Booking not found",
  "details": {}
}
```

أمثلة لأكواد الأخطاء:

- `UNAUTHORIZED`
- `FORBIDDEN`
- `VALIDATION_ERROR`
- `BOOKING_NOT_FOUND`
- `QUOTE_EXPIRED`
- `PAYMENT_FAILED`
- `INSUFFICIENT_BALANCE`
- `DRIVER_ALREADY_ASSIGNED`
- `INVALID_STATE_TRANSITION`

## 15. الترحيل من النظام الحالي

### 15.1 المرحلة الأولى
- بناء backend جديد.
- ربط auth.
- بناء APIs للقراءة الأساسية.

### 15.2 المرحلة الثانية
- نقل bookings + pricing + quotes.
- منع Flutter من الإنشاء المباشر للحجز.

### 15.3 المرحلة الثالثة
- نقل payments + wallet.
- حذف المنطق المالي من Flutter.

### 15.4 المرحلة الرابعة
- نقل chat + tracking + support.
- تقليل اعتماد Flutter على Firestore المباشر.

### 15.5 المرحلة الخامسة
- تشديد Firestore rules أو استبدالها بهيكل جديد.

## 16. معايير القبول

يعد الباك اند مقبولًا عندما:

1. يتمكن العميل من التسجيل وتسجيل الدخول واسترجاع ملفه.
2. يتمكن العميل من الحصول على Quote رسمي للحجز.
3. يتمكن العميل من إنشاء Booking عبر API فقط.
4. يتم التحقق من الدفع عبر backend/webhook وليس من Flutter مباشرة.
5. يتمكن المندوب من قبول الحجز دون race conditions.
6. يتم تحديث رصيد المحفظة عبر ledger موثق.
7. يتم إنشاء تذاكر الدعم عبر backend.
8. يمكن للفرونت اند العمل دون كتابة مباشرة على Firestore للعمليات الحساسة.

## 17. مخرجات التنفيذ المتوقعة

هذه الوثيقة يجب أن تكفي لإنتاج:

- مشروع backend جديد
- ERD
- OpenAPI spec
- Postman collection
- خطة migration
- backlog تقني للتنفيذ

## 18. الخلاصة

الباك اند المطلوب ليس مجرد طبقة CRUD فوق قاعدة البيانات، بل منصة تشغيل كاملة تدير:

- الحجز
- التسعير
- الدفع
- التوزيع التشغيلي
- المحفظة
- الإشعارات
- الدعم
- الشراكات

وبناء هذا الباك اند بشكل منفصل سيحوّل Flutter من تطبيق يحمل منطقًا حساسًا إلى Client نظيف يستهلك API واضحة ومستقرة.
