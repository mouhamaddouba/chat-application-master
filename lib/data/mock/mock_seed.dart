// Demo content for the demo server. Plain Dart, no Flutter imports.

class SeedUser {
  const SeedUser(this.id, this.first, this.last, this.email, this.role,
      this.roleEn, this.employeeNumber);
  final String id;
  final String first;
  final String last;
  final String email;
  final String role;
  final String roleEn;
  final int employeeNumber;
}

class SeedFile {
  const SeedFile(this.name, this.url, this.size, this.ext);
  final String name;
  final String url;
  final String size;
  final String ext;
  bool get isImage => const {'png', 'jpg', 'jpeg', 'webp'}.contains(ext);
}

class SeedReply {
  const SeedReply(this.author, this.content, this.minutesAgo);
  final String author;
  final String content;
  final int minutesAgo;
}

class SeedDiscussion {
  const SeedDiscussion(
    this.author,
    this.content,
    this.minutesAgo, {
    this.likes = const [],
    this.replies = const [],
    this.status = 'open',
    this.file,
  });
  final String author;
  final String content;
  final int minutesAgo;
  final List<String> likes;
  final List<SeedReply> replies;
  final String status;
  final SeedFile? file;
}

class SeedChat {
  const SeedChat(this.id, this.name, this.description, this.members,
      this.discussions,
      {this.isGroup = true, this.unread = const {}});
  final String id;
  final String name;
  final String description;
  final List<String> members;
  final List<SeedDiscussion> discussions;
  final bool isGroup;

  /// user id -> unread discussions
  final Map<String, int> unread;
}

class MockSeed {
  MockSeed._();

  static const String demoUserId = 'u_me';

  static bool isDemoUser(String id) => id == demoUserId;

  static const users = <SeedUser>[
    SeedUser('u_me', 'يوسف', 'حداد', 'demo@telework.app', 'مطوّر تطبيقات الجوال',
        'Mobile developer', 1042),
    SeedUser('u_layla', 'ليلى', 'منصور', 'layla@telework.app', 'مديرة المنتج',
        'Product manager', 1007),
    SeedUser('u_karim', 'كريم', 'العلي', 'karim@telework.app', 'قائد فريق الخوادم',
        'Backend lead', 1011),
    SeedUser('u_sara', 'سارة', 'حمدان', 'sara@telework.app', 'مصممة واجهات وتجربة',
        'UI/UX designer', 1023),
    SeedUser('u_omar', 'عمر', 'الشامي', 'omar@telework.app', 'مهندس جودة',
        'QA engineer', 1031),
    SeedUser('u_rana', 'رنا', 'خوري', 'rana@telework.app', 'الموارد البشرية',
        'People & culture', 1003),
    SeedUser('u_tarek', 'طارق', 'نجار', 'tarek@telework.app', 'المدير التقني',
        'CTO', 1001),
    SeedUser('u_hiba', 'هبة', 'سليمان', 'hiba@telework.app', 'التسويق',
        'Marketing', 1027),
    SeedUser('u_majed', 'ماجد', 'زين', 'majed@telework.app', 'مهندس عمليات',
        'DevOps engineer', 1015),
    SeedUser('u_nour', 'نور', 'بكري', 'nour@telework.app', 'محللة بيانات',
        'Data analyst', 1036),
  ];

  static const initiallyOnline = {'u_layla', 'u_sara', 'u_karim', 'u_majed'};

  static const _all = [
    'u_me', 'u_layla', 'u_karim', 'u_sara', 'u_omar', 'u_rana', 'u_tarek',
    'u_hiba', 'u_majed', 'u_nour',
  ];

  static const chats = <SeedChat>[
    SeedChat(
      'g_mobile',
      'فريق تطبيق الجوال',
      'كل ما يخص إصدار 2.0 من التطبيق: المهام والاختبار والإطلاق.',
      ['u_me', 'u_layla', 'u_karim', 'u_sara', 'u_omar', 'u_majed'],
      [
        SeedDiscussion(
          'u_layla',
          'بدنا نثبّت موعد إطلاق النسخة 2.0. اقتراحي يوم الخميس الجاي الساعة 10 الصبح، في حدا عنده مانع؟',
          22,
          likes: ['u_karim', 'u_sara'],
          replies: [
            SeedReply('u_karim',
                'من جهة الخوادم كل شي جاهز، بس خلينا نراقب الضغط أول ساعتين.', 18),
            SeedReply('u_omar',
                'باقي عندي 3 حالات اختبار على شاشة الدفع، بخلصهن بكرا الصبح.', 14),
            SeedReply('u_sara', 'تمام، رح جهّز صور المتجر قبل الأربعاء.', 9),
          ],
        ),
        SeedDiscussion(
          'u_omar',
          'تقرير الاختبار لليوم: 42 حالة نجحت و3 فشلت، كلهن بشاشة تسجيل الدخول على أندرويد 14.',
          130,
          likes: ['u_layla'],
          file: SeedFile('تقرير-الاختبار.pdf', 'demo://report', '1240000', 'pdf'),
          replies: [
            SeedReply('u_me',
                'شفتهن، المشكلة من حقل كلمة السر. رفعت إصلاح وعم يمرّ عالمراجعة.', 95),
          ],
        ),
        SeedDiscussion(
          'u_sara',
          'النسخة الأخيرة من شاشة المحادثات. لاحظوا الحركة الجديدة بين التبويبات.',
          320,
          likes: ['u_me', 'u_layla', 'u_omar'],
          file: SeedFile('شاشة-المحادثات.png', 'demo://board', '820000', 'png'),
        ),
        SeedDiscussion(
          'u_karim',
          'خلصنا نقل قاعدة البيانات للخادم الجديد. زمن الاستجابة نزل من 480ms لـ 120ms.',
          1500,
          status: 'close',
          likes: ['u_layla', 'u_me', 'u_majed'],
          replies: [
            SeedReply('u_majed', 'شغل نظيف 👏 المراقبة كلها خضرا.', 1460),
          ],
        ),
        SeedDiscussion(
          'u_majed',
          'رح يكون في صيانة للخوادم يوم السبت من الساعة 2 لـ 4 الفجر.',
          3000,
          status: 'close',
          likes: ['u_karim'],
        ),
        SeedDiscussion(
          'u_layla',
          'ملاحظات اجتماع التخطيط للربع الماضي.',
          9000,
          status: 'archive',
          file: SeedFile('ملاحظات-التخطيط.docx', 'demo://notes', '96000', 'docx'),
        ),
        SeedDiscussion(
          'u_omar',
          'قائمة الأجهزة اللي منختبر عليها هالشهر.',
          12000,
          status: 'archive',
        ),
      ],
      unread: {'u_me': 2},
    ),
    SeedChat(
      'g_design',
      'التصميم والتجربة',
      'الهوية والواجهات والأفكار الجديدة.',
      ['u_me', 'u_sara', 'u_layla', 'u_hiba'],
      [
        SeedDiscussion(
          'u_sara',
          'شو رأيكم نعتمد خط IBM Plex Sans Arabic للواجهة؟ مريح بالقراءة وأرقامه واضحة.',
          55,
          likes: ['u_me', 'u_layla'],
          replies: [
            SeedReply('u_hiba', 'بحبه، وبيمشي حلو مع الإنجليزي كمان.', 40),
            SeedReply('u_me', 'جربته عالتطبيق وبيظهر ممتاز حتى بالأحجام الصغيرة.', 31),
          ],
        ),
        SeedDiscussion(
          'u_hiba',
          'حملة الإطلاق: محتاجين 3 صور للمتجر وفيديو قصير 15 ثانية.',
          600,
          likes: ['u_sara'],
        ),
        SeedDiscussion(
          'u_sara',
          'الأيقونات الجديدة للتبويبات، رأيكم؟',
          2000,
          file: SeedFile('أيقونات.png', 'demo://icons', '310000', 'png'),
          likes: ['u_layla', 'u_hiba', 'u_me'],
          status: 'close',
        ),
      ],
      unread: {'u_me': 1},
    ),
    SeedChat(
      'g_news',
      'الإعلانات العامة',
      'أخبار الشركة والمواعيد المهمة.',
      _all,
      [
        SeedDiscussion(
          'u_rana',
          'تذكير: الدوام يوم الأحد بيبلش الساعة 10 بسبب أعمال الصيانة بالمبنى.',
          240,
          likes: ['u_tarek', 'u_layla', 'u_omar', 'u_nour'],
        ),
        SeedDiscussion(
          'u_tarek',
          'مبروك للفريق على إطلاق لوحة التحكم الجديدة 🎉 شغل رائع من الكل.',
          2900,
          likes: ['u_me', 'u_layla', 'u_karim', 'u_sara', 'u_omar', 'u_rana', 'u_hiba'],
          replies: [
            SeedReply('u_layla', 'شكراً طارق! الفضل للفريق كله.', 2880),
            SeedReply('u_hiba', 'الأرقام بأول أسبوع كانت أحلى من المتوقع.', 2850),
          ],
        ),
        SeedDiscussion(
          'u_rana',
          'تم تحديث سياسة العمل عن بعد، الملف مرفق.',
          5000,
          file: SeedFile('سياسة-العمل-عن-بعد.pdf', 'demo://policy', '450000', 'pdf'),
          status: 'close',
        ),
      ],
    ),
    SeedChat(
      'g_ops',
      'غرفة الخوادم',
      'تنبيهات الخوادم والنشر.',
      ['u_me', 'u_karim', 'u_majed', 'u_tarek'],
      [
        SeedDiscussion(
          'u_majed',
          'استهلاك المعالج على الخادم الثاني وصل 85%، عم راقبه.',
          75,
          replies: [
            SeedReply('u_karim', 'غالباً من مهمة التقارير الليلية، رح أأجلها.', 60),
          ],
        ),
        SeedDiscussion(
          'u_karim',
          'نشرت إصدار الـ API رقم 3.4 على بيئة التجربة.',
          900,
          likes: ['u_me'],
          status: 'close',
        ),
      ],
    ),
    // Personal chats -------------------------------------------------------
    SeedChat('p_layla', '', '', ['u_me', 'u_layla'], [
      SeedDiscussion('u_layla',
          'يوسف، فيك تبعتلي تقدير وقت لميزة الإشعارات؟', 35,
          replies: [
            SeedReply('u_me', 'بتاخد تقريباً 3 أيام شغل، ببعتلك التفاصيل اليوم.', 28),
          ]),
    ], isGroup: false, unread: {'u_me': 1}),
    SeedChat('p_karim', '', '', ['u_me', 'u_karim'], [
      SeedDiscussion('u_karim',
          'الـ API الجديد للأرشيف صار جاهز على بيئة التجربة، جربه وقلي.', 140,
          likes: ['u_me']),
    ], isGroup: false),
    SeedChat('p_sara', '', '', ['u_me', 'u_sara'], [
      SeedDiscussion('u_sara', 'هي ألوان الحالات الجديدة: مفتوح، مغلق، مؤرشف.', 400,
          file: SeedFile('ألوان-الحالات.png', 'demo://palette', '210000', 'png'),
          likes: ['u_me']),
    ], isGroup: false),
    SeedChat('p_omar', '', '', ['u_me', 'u_omar'], [
      SeedDiscussion('u_omar',
          'في مشكلة صغيرة: لما نكبّر الخط من الإعدادات، زر الإرسال بيطلع عن الشاشة.',
          700,
          replies: [
            SeedReply('u_me', 'تمام، رح ظبطها ضمن التصميم الجديد.', 690),
          ]),
    ], isGroup: false),
    SeedChat('p_rana', '', '', ['u_me', 'u_rana'], [
      SeedDiscussion('u_rana',
          'رح نعمل جلسة تعريف للموظفين الجدد يوم الثلاثاء، بتقدر تحضر؟', 1300),
    ], isGroup: false),
    SeedChat('p_tarek', '', '', ['u_me', 'u_tarek'], [
      SeedDiscussion('u_tarek',
          'ممكن نحكي بكرا الساعة 11 عن خطة الربع الجاي؟', 2600,
          status: 'close'),
    ], isGroup: false),
    SeedChat('p_nour', '', '', ['u_me', 'u_nour'], [
      SeedDiscussion('u_nour', 'خلصت لوحة أرقام استخدام التطبيق، الأرقام مبشّرة 📈',
          4300,
          file: SeedFile('استخدام-التطبيق.xlsx', 'demo://sheet', '180000', 'xlsx')),
    ], isGroup: false),
  ];

  static const cannedReplies = [
    'تمام، واضح 👍',
    'منيح، رح شوفها هلق',
    'فكرة حلوة، خلينا نجربها',
    'متفق معك تماماً',
    'بعطيك خبر بعد الاجتماع',
    'شكراً عالتحديث!',
    'عندي ملاحظة صغيرة، بكتبها بعد شوي',
    'ممتاز 👏',
  ];

  static const cannedFollowUps = [
    'تمام، اتفقنا 👌',
    'حلو، خلينا نمشي هيك',
    'شكراً، وصلت',
    'رح نتابعها بكرا',
  ];

  static const spontaneous = [
    'حدا عنده وقت نراجع تصميم شاشة الإعدادات اليوم؟',
    'رفعت نسخة تجريبية جديدة، جربوها وقولولي رأيكم.',
    'تذكير بالاجتماع الأسبوعي بعد ساعة.',
    'عم نجمع أفكار لميزات الربع الجاي، شاركونا اقتراحاتكم.',
    'تحديث صغير: الأداء صار أسرع بحوالي 20%.',
    'مين جاهز لجلسة اختبار جماعية بعد الظهر؟',
    'خلصت توثيق الواجهات البرمجية الجديدة.',
    'في حدا لاحظ بطء بتحميل الصور اليوم؟',
  ];
}
