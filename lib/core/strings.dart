import 'brand.dart';

/// All text in the app, in plain Jordanian Arabic. Kept in one place so it is
/// easy to review with real tailors and to translate later.
abstract final class S {
  // Login
  static const welcome = 'أهلاً وسهلاً';
  static const loginHint = 'ادخل رقم تلفونك والرقم السري';
  static const yourPhone = 'رقم تلفونك';
  static const pin = 'الرقم السري (٦ أرقام)';
  static const login = 'دخول';
  static const wrongLogin = 'الرقم أو الرقم السري غلط. جرّب مرة ثانية.';
  static const demoHint = 'نسخة تجريبية: أي رقم أردني والرقم السري 123456';
  static const needHelp = 'إذا نسيت الرقم السري، اتصل فينا';

  // Home
  static String greeting(DateTime now) =>
      now.hour < 12 ? 'صباح الخير' : 'مساء الخير';
  static const newOrderSub = 'سجّل قطعة الزبون بدقيقة';
  static const inShop = 'بالمحل';
  static const readyCount = 'جاهزة';
  static const today = 'اليوم';
  static const all = 'الكل';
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

  static const newOrder = 'طلب جديد';
  static const myOrders = 'طلباتي';
  static const search = 'دوّر بالاسم أو الرقم';
  static const noOrders = 'ما في طلبات لسا.\nاكبس «طلب جديد» لتبلّش.';
  static const noResults = 'ما لقينا شي';
  static const logout = 'خروج';
  static const logoutAsk = 'بدك تطلع من التطبيق؟';
  static const yes = 'نعم';
  static const no = 'لا';

  // New order steps
  static String stepOf(int step, int total) => 'الخطوة $step من $total';
  static const askName = 'شو اسم الزبون؟';
  static const nameHint = 'مثلاً: أبو أحمد';
  static const askPhone = 'شو رقم تلفون الزبون؟';
  static const phoneHint = '07X XXX XXXX';
  static const badPhone =
      'الرقم لازم يبلّش بـ 077 أو 078 أو 079 ويكون ١٠ أرقام';
  static const askPhoto = 'صوّر القطعة';
  static const takePhoto = 'افتح الكاميرا';
  static const retakePhoto = 'صوّر من جديد';
  static const fromGallery = 'من الصور';
  static const askNotes = 'شو بدها القطعة؟';
  static const notesHint = 'اكتب ملاحظة (إذا بدك)';
  static const next = 'التالي';
  static const back = 'رجوع';
  static const send = 'تمام، سجّل الطلب';
  static const sending = 'لحظة...';
  static const sendFailed = 'ما زبط. تأكد من الإنترنت وجرّب مرة ثانية.';
  static const leaveAsk = 'بدك تلغي هالطلب؟';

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

  // Done
  static const orderSaved = 'تم تسجيل الطلب';
  static const giveNumber = 'أعطِ هالرقم للزبون';
  static const sendWhatsapp = 'ابعت الرقم للزبون على واتساب';
  static const anotherOrder = 'طلب جديد ثاني';
  static const home = 'الرئيسية';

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
  static const call = 'اتصل';
  static const whatsapp = 'واتساب';
  static const tellReady = 'خبّر الزبون إنها جاهزة';
  static const statusNow = 'الحالة الآن';
  static const progress = 'مراحل الطلب';
  static const shareNumber = 'شارك الرقم';
  static const undo = 'تراجع';
}
