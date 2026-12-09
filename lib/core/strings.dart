import 'brand.dart';

/// All text in the app, in plain Jordanian Arabic. Kept in one place so it is
/// easy to review with real tailors and to translate when the app goes abroad.
abstract final class S {
  // Login
  static const loginTitle = 'أهلاً فيك';
  static const loginHint = 'ادخل رقم تلفونك والرقم السري';
  static const yourPhone = 'رقم التلفون';
  static const pin = 'الرقم السري';
  static const login = 'دخول';
  static const wrongLogin = 'الرقم أو الرقم السري غلط. جرّب مرة ثانية.';
  static const needHelp = 'نسيت الرقم السري؟ اتصل فينا';
  static const demoHint = 'نسخة تجريبية: أي رقم أردني والرقم السري 123456';

  // Navigation
  static const tabOrders = 'الطلبات';
  static const tabSettings = 'الإعدادات';

  // Orders home
  static const newOrder = 'طلب جديد';
  static const search = 'دوّر بالاسم أو الرقم أو التلفون';
  static const inWork = 'بالشغل';
  static const ready = 'جاهزة';
  static const delivery = 'بالتوصيل';
  static const done = 'المنتهية';
  static const emptyInWork = 'ما في طلبات بالشغل.\nاكبس «طلب جديد» لتسجّل قطعة.';
  static const emptyReady = 'لما تخلص قطعة، بتطلع هون\nوبتقدر تطلب لها سائق.';
  static const emptyDelivery = 'الطلبات اللي طلبت لها سائق بتطلع هون.';
  static const emptyDone = 'الطلبات المسلّمة بتطلع هون.';
  static const noResults = 'ما لقينا شي بهالبحث';
  static String readyBanner(int n) =>
      n == 1 ? 'في طلب واحد جاهز للتوصيل' : 'في $n طلبات جاهزة للتوصيل';
  static const requestAll = 'اطلب سائق للكل';
  static const overdue = 'متأخر';
  static const dueToday = 'تسليم اليوم';
  static const dueTomorrow = 'تسليم بكرا';

  static String ago(DateTime t, DateTime now) {
    final d = now.difference(t);
    return switch (d) {
      _ when d.inMinutes < 1 => 'هلّق',
      _ when d.inMinutes < 60 =>
        'قبل ${_count(d.inMinutes, 'دقيقة', 'دقيقتين', 'دقائق')}',
      _ when d.inHours < 24 =>
        'قبل ${_count(d.inHours, 'ساعة', 'ساعتين', 'ساعات')}',
      _ when d.inDays == 1 => 'مبارح',
      _ => 'قبل ${_count(d.inDays, 'يوم', 'يومين', 'أيام')}',
    };
  }

  /// Arabic counting: ساعة، ساعتين، 3 ساعات، 11 ساعة.
  static String _count(int n, String one, String two, String few) =>
      switch (n) {
        1 => one,
        2 => two,
        <= 10 => '$n $few',
        _ => '$n $one',
      };

  // New order steps
  static String stepOf(int step, int total) => 'الخطوة $step من $total';
  static const askName = 'شو اسم الزبون؟';
  static const nameHint = 'مثلاً: أبو أحمد';
  static const askPhone = 'رقم تلفون الزبون';
  static const phoneHint = '07X XXX XXXX';
  static const phoneWhy = 'عشان نبعتله رقم الطلب ونخبّره لما تجهز';
  static const badPhone = 'الرقم لازم يبلّش بـ 077 أو 078 أو 079 ويكون ١٠ أرقام';
  static const askPhoto = 'صوّر القطعة';
  static const photoWhy = 'الصورة بتحميك وبتحمي الزبون إذا صار خلاف';
  static const takePhoto = 'افتح الكاميرا';
  static const retakePhoto = 'صوّر من جديد';
  static const fromGallery = 'اختار من الصور';
  static const askNotes = 'شو بدها القطعة؟';
  static const notesHint = 'تفاصيل زيادة (إذا بدك)';
  static const dueLabel = 'موعد التسليم';
  static const priceLabel = 'السعر (دينار)';
  static const priceHint = 'مثلاً 3';
  static const next = 'التالي';
  static const back = 'رجوع';
  static const send = 'سجّل الطلب';
  static const sending = 'لحظة...';
  static const sendFailed = 'ما زبط. تأكد من الإنترنت وجرّب مرة ثانية.';
  static const leaveAsk = 'بدك تلغي هالطلب؟';
  static const leaveBody = 'المعلومات اللي كتبتها رح تنمسح.';
  static const yes = 'نعم';
  static const no = 'لا';
  static const cancel = 'إلغاء';

  /// Quick notes, so the tailor taps instead of typing.
  static const quickNotes = [
    'تقصير',
    'تطويل',
    'تضييق',
    'توسيع',
    'تقصير أكمام',
    'تبديل سحّاب',
    'تركيب أزرار',
    'ترقيع',
    'تفصيل جديد',
    'كوي',
  ];

  static const dueOptions = ['اليوم', 'بكرا', 'بعد يومين', 'بعد أسبوع'];
  static const dueDays = [0, 1, 2, 7];

  // Done
  static const orderSaved = 'تم تسجيل الطلب';
  static const giveNumber = 'أعطِ هالرقم للزبون';
  static const sendWhatsapp = 'ابعت الرقم للزبون على واتساب';
  static const anotherOrder = 'طلب جديد ثاني';
  static const toOrders = 'رجوع للطلبات';

  static String whatsappNew(String name, String shop, String code) =>
      'أهلاً $name 👋\n'
      'استلمنا قطعتك عند $shop.\n'
      'رقم طلبك: $code\n'
      'تقدر تتابع حالة طلبك من تطبيق ${Brand.appName}.';

  static String whatsappReady(String name, String shop, String code) =>
      'أهلاً $name 👋\n'
      'قطعتك جاهزة عند $shop ✅\n'
      'رقم طلبك: $code';

  // Order details
  static const orderNumber = 'رقم الطلب';
  static const customer = 'الزبون';
  static const notes = 'المطلوب';
  static const price = 'السعر';
  static String jod(String v) => '$v د.أ';
  static const call = 'اتصل';
  static const whatsapp = 'واتساب';
  static const progress = 'مراحل الطلب';
  static const undo = 'تراجع خطوة';
  static const startWork = 'بلّشت الشغل';
  static const markReady = 'خلصت، القطعة جاهزة';
  static const requestRider = 'اطلب سائق للتوصيل';
  static const handedInShop = 'الزبون استلمها من المحل';
  static const waitingRider = 'بانتظار السائق';
  static const waitingRiderBody = 'رح يوصلك سائق قريباً. جهّز القطعة مغلّفة.';
  static const cancelRider = 'إلغاء طلب السائق';
  static const withRiderBody = 'السائق استلم القطعة وهو بالطريق للزبون.';
  static const deliveredBody = 'وصلت القطعة للزبون.';
  static const riderRequested = 'تم طلب سائق';
  static String ridersRequested(int n) =>
      n == 1 ? 'تم طلب سائق لطلب واحد' : 'تم طلب سائق لـ $n طلبات';
  static const needLocation = 'حدّد موقع محلك أول، عشان يعرف السائق وين ييجي';
  static const setLocation = 'حدّد الموقع';

  // Settings
  static const settings = 'الإعدادات';
  static const account = 'الحساب';
  static const ownerName = 'اسم صاحب المحل';
  static const phone = 'رقم التلفون';
  static const phoneLocked = 'لتغيير الرقم اتصل بالدعم';
  static const workshop = 'المحل';
  static const workshopHint = 'هالمعلومات بشوفها السائق والزبائن';
  static const shopName = 'اسم المحل';
  static const location = 'الموقع';
  static const addressHint = 'مثلاً: عمّان، جبل الحسين، شارع خالد بن الوليد، بجانب مخبز...';
  static const useMyLocation = 'استخدم موقعي الحالي';
  static const locationSaved = 'تم حفظ الموقع';
  static const locationFailed = 'ما قدرنا نعرف موقعك. تأكد إنك سامح للتطبيق بالموقع.';
  static const locationPinned = 'الموقع محدّد على الخريطة';
  static const locationMissing = 'الموقع مش محدّد';
  static const photos = 'صور المحل';
  static const photosHint = 'صوّر واجهة المحل من برّا، عشان يعرفه السائق';
  static const addPhoto = 'أضف صورة';
  static String photoCount(int n) => n == 0 ? 'ما في صور' : '$n صور';
  static const hours = 'أوقات الدوام';
  static const opens = 'بفتح';
  static const closes = 'بسكّر';
  static const about = 'نبذة عن المحل';
  static const aboutHint = 'مثلاً: خبرة ٢٠ سنة بتفصيل البدلات والفساتين';
  static const notSet = 'مش محدّد';
  static const rating = 'التقييم';
  static const noRatings = 'لسا ما في تقييمات';
  static const app = 'التطبيق';
  static const textSize = 'حجم الخط';
  static const textSizes = ['عادي', 'كبير', 'أكبر'];
  static const notifications = 'الإشعارات';
  static const notificationsHint = 'لما ييجي السائق أو يكتب زبون تقييم';
  static const language = 'اللغة';
  static const arabic = 'العربية';
  static const help = 'المساعدة';
  static const callSupport = 'اتصل بالدعم';
  static const aboutApp = 'عن التطبيق';
  static const version = 'الإصدار 1.0';
  static const save = 'حفظ';
  static const saved = 'تم الحفظ';

  /// Keeps numbers like "079 123 4567" left to right inside Arabic text.
  static String ltr(String s) => '\u2066$s\u2069';

  static const _months = [
    'كانون الثاني', 'شباط', 'آذار', 'نيسان', 'أيار', 'حزيران',
    'تموز', 'آب', 'أيلول', 'تشرين الأول', 'تشرين الثاني', 'كانون الأول',
  ];
  static const _weekdays = ['الإثنين', 'الثلاثاء', 'الأربعاء', 'الخميس', 'الجمعة', 'السبت', 'الأحد'];

  /// "الأربعاء ٩ كانون الأول", the way dates are said in Jordan.
  static String date(DateTime d) => '${_weekdays[d.weekday - 1]} ${d.day} ${_months[d.month - 1]}';
  static const saveFailed = 'ما انحفظ. تأكد من الإنترنت وجرّب كمان مرة.';
  static const addressLabel = 'العنوان بالتفصيل';
  static const edit = 'تعديل';
  static const removePhoto = 'احذف الصورة';
  static const maxPhotos = 'بتقدر تضيف لحد ٦ صور';
  static const uploading = 'عم نرفع الصورة...';
  static const supportHint = 'لأي مشكلة بالتطبيق أو بالحساب';
  static const reviews = 'تقييم';
  static const logout = 'تسجيل الخروج';
  static const logoutAsk = 'بدك تطلع من حسابك؟';
  static const logoutBody = 'بتقدر ترجع تدخل برقمك والرقم السري.';
}
