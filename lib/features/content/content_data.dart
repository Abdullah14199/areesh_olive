import 'package:flutter/material.dart';

import '../../core/localization/localized_text.dart';

typedef T = LocalizedText;

class ContentItem {
  const ContentItem({required this.icon, required this.title, required this.body, this.stat});
  final IconData icon;
  final LocalizedText title;
  final LocalizedText body;

  /// Optional short highlight shown big on the card, e.g. "73%".
  final LocalizedText? stat;
}

/// Editorial copy for the "Benefits" and "Our story" corners.
/// Brand-story text is a draft — edit it to match your real story.
abstract final class ContentData {
  // ---------------- Benefits ----------------
  static const benefits = <ContentItem>[
    ContentItem(
      icon: Icons.favorite_rounded,
      stat: T('~73%', '~73%'),
      title: T('Kind to your heart', 'صديق لقلبك'),
      body: T(
        'Olive oil is mostly oleic acid, a monounsaturated fat. Using it in place of butter and saturated fats is linked to healthier cholesterol levels.',
        'معظم زيت الزيتون حمض الأوليك، وهو دهون أحادية غير مشبعة. استخدامه بدل الزبدة والدهون المشبعة يرتبط بمستويات كوليسترول أفضل.',
      ),
    ),
    ContentItem(
      icon: Icons.shield_rounded,
      stat: T('30+', '+30'),
      title: T('Packed with polyphenols', 'غني بالبوليفينول'),
      body: T(
        'Extra virgin oil keeps over thirty natural antioxidant compounds, like hydroxytyrosol, that help protect blood lipids from oxidative stress.',
        'يحتفظ الزيت البكر بأكثر من ثلاثين مركبًا طبيعيًا مضادًا للأكسدة مثل الهيدروكسي تيروسول، تساعد على حماية دهون الدم من الإجهاد التأكسدي.',
      ),
    ),
    ContentItem(
      icon: Icons.local_fire_department_rounded,
      title: T('That peppery sting is good news', 'اللسعة في الحلق خبر سار'),
      body: T(
        'The tickle at the back of your throat comes from oleocanthal, a natural compound with gentle anti-inflammatory properties. Fresh, early-harvest oils have the most.',
        'اللسعة في آخر الحلق مصدرها الأوليوكانثال، مركب طبيعي بخصائص مضادة للالتهاب. الزيوت الطازجة من الحصاد المبكر هي الأغنى به.',
      ),
    ),
    ContentItem(
      icon: Icons.public_rounded,
      title: T('Heart of the Mediterranean diet', 'قلب النظام الغذائي المتوسطي'),
      body: T(
        'Large studies of the Mediterranean diet — rich in extra virgin olive oil, vegetables and fish — found fewer heart attacks and strokes in people who followed it.',
        'دراسات كبيرة على النظام المتوسطي — الغني بزيت الزيتون البكر والخضار والسمك — وجدت نوبات قلبية وجلطات أقل لدى من اتبعوه.',
      ),
    ),
    ContentItem(
      icon: Icons.psychology_rounded,
      title: T('Good for healthy ageing', 'رفيق الشيخوخة الصحية'),
      body: T(
        'Diets rich in olive oil are associated with better memory and healthy ageing — one more reason it has been a staple for thousands of years.',
        'الأنظمة الغنية بزيت الزيتون ترتبط بذاكرة أفضل وشيخوخة صحية — سبب آخر لكونه أساس المائدة منذ آلاف السنين.',
      ),
    ),
    ContentItem(
      icon: Icons.spa_rounded,
      title: T('Vitamins E & K, skin and hair', 'فيتامين هـ وك، للبشرة والشعر'),
      body: T(
        'A natural source of vitamin E and K. Grandmothers in Sinai have always used a few drops to soften skin and nourish hair.',
        'مصدر طبيعي لفيتاميني هـ وك. وجداتنا في سيناء استخدمن دائمًا بضع قطرات لتنعيم البشرة وتغذية الشعر.',
      ),
    ),
    ContentItem(
      icon: Icons.soup_kitchen_rounded,
      stat: T('190°C+', '+190°م'),
      title: T('Yes, you can cook with it', 'نعم، يمكنك الطهي به'),
      body: T(
        'Quality extra virgin oil is stable for everyday sautéing and roasting thanks to its antioxidants. Save the freshest bottles for drizzling raw.',
        'الزيت البكر الجيد ثابت عند التشويح والتحمير اليومي بفضل مضادات الأكسدة. واحتفظ بأطزج زجاجة للاستخدام نيئًا.',
      ),
    ),
  ];

  static const storageTitle = T('How to choose & store your oil', 'كيف تختار زيتك وتحفظه');

  static const storageTips = <ContentItem>[
    ContentItem(
      icon: Icons.wb_sunny_outlined,
      title: T('Keep it from light and heat', 'احفظه بعيدًا عن الضوء والحرارة'),
      body: T('Store in a cupboard, not next to the stove.', 'في الدولاب وليس بجوار البوتاجاز.'),
    ),
    ContentItem(
      icon: Icons.event_available_outlined,
      title: T('Check the harvest date', 'انظر لتاريخ الحصاد'),
      body: T('Fresher oil means more flavour and more polyphenols.', 'الزيت الأطزج يعني نكهة أقوى وبوليفينول أكثر.'),
    ),
    ContentItem(
      icon: Icons.timer_outlined,
      title: T('Enjoy within 3 months of opening', 'استمتع به خلال ٣ أشهر من الفتح'),
      body: T('Close the cap tightly after every use.', 'أغلق الغطاء جيدًا بعد كل استخدام.'),
    ),
    ContentItem(
      icon: Icons.restaurant_outlined,
      title: T('1–2 tablespoons a day', '١–٢ ملعقة يوميًا'),
      body: T('Over salad, bread, ful or soup — the easiest healthy habit.', 'على السلطة أو الخبز أو الفول أو الشوربة — أسهل عادة صحية.'),
    ),
  ];

  // ---------------- About ----------------
  static const storyTitle = T(
    'Born in the groves of Al-Arish',
    'وُلدنا في بساتين العريش',
  );

  static const storyBody = <LocalizedText>[
    T(
      'On the northern coast of Sinai, where the desert meets the Mediterranean, olive trees have grown for centuries in sandy soil, sea breeze and endless sun. These harsh conditions give Al-Arish olives a character you cannot find anywhere else.',
      'على الساحل الشمالي لسيناء، حيث تلتقي الصحراء بالبحر المتوسط، تنمو أشجار الزيتون منذ قرون في التربة الرملية ونسيم البحر والشمس الدائمة. هذه الظروف القاسية تمنح زيتون العريش طابعًا لا تجده في مكان آخر.',
    ),
    T(
      'Areesh Olive was founded to bring that character to every Egyptian table — honest, fresh, single-origin oil, with nothing added and nothing hidden. We work hand in hand with local farming families and pay them fairly for every harvest.',
      'تأسست زيتون العريش لتوصل هذا الطابع إلى كل مائدة مصرية — زيت صادق وطازج من مصدر واحد، بلا إضافات وبلا أسرار. نعمل يدًا بيد مع العائلات المزارعة المحلية وندفع لها بعدل عن كل حصاد.',
    ),
  ];

  static const values = <ContentItem>[
    ContentItem(
      icon: Icons.verified_rounded,
      title: T('Purity, always', 'النقاء دائمًا'),
      body: T('100% olive oil from Sinai olives. Never blended, never refined.', 'زيت زيتون ١٠٠٪ من زيتون سيناء. لا خلط ولا تكرير أبدًا.'),
    ),
    ContentItem(
      icon: Icons.diversity_3_rounded,
      title: T('Rooted in community', 'جذورنا في المجتمع'),
      body: T('We buy directly from local families and invest in the people of Al-Arish.', 'نشتري مباشرة من العائلات المحلية ونستثمر في أهل العريش.'),
    ),
    ContentItem(
      icon: Icons.eco_rounded,
      title: T('Respect for the land', 'احترام الأرض'),
      body: T('Low-water farming, no harsh chemicals, and pomace returned to the soil.', 'زراعة بمياه قليلة، بلا كيماويات قاسية، وتفل الزيتون يعود للأرض.'),
    ),
    ContentItem(
      icon: Icons.visibility_rounded,
      title: T('Radical transparency', 'شفافية كاملة'),
      body: T('Harvest date and acidity on every bottle. Ask us anything.', 'تاريخ الحصاد ونسبة الحموضة على كل زجاجة. اسألنا عن أي شيء.'),
    ),
    ContentItem(
      icon: Icons.handshake_rounded,
      title: T('Trust before payment', 'الثقة قبل الدفع'),
      body: T('Cash on delivery — see it, smell it, then pay.', 'الدفع عند الاستلام — شاهده وشمّه ثم ادفع.'),
    ),
  ];

  static const journey = <ContentItem>[
    ContentItem(
      icon: Icons.park_rounded,
      title: T('Hand-picked', 'قطف يدوي'),
      body: T('Olives are picked by hand to avoid bruising.', 'يُقطف الزيتون يدويًا حتى لا يتضرر.'),
    ),
    ContentItem(
      icon: Icons.schedule_rounded,
      title: T('Pressed within hours', 'يُعصر خلال ساعات'),
      body: T('From tree to press the same day to lock in freshness.', 'من الشجرة إلى المعصرة في نفس اليوم للحفاظ على النضارة.'),
    ),
    ContentItem(
      icon: Icons.ac_unit_rounded,
      title: T('Cold extraction', 'استخلاص على البارد'),
      body: T('Below 27°C, so nutrients and aroma stay intact.', 'أقل من ٢٧ درجة، لتبقى العناصر الغذائية والرائحة كما هي.'),
    ),
    ContentItem(
      icon: Icons.science_rounded,
      title: T('Lab tested', 'مُختبر معمليًا'),
      body: T('Every batch is tested for acidity and quality.', 'كل دفعة تُختبر للحموضة والجودة.'),
    ),
    ContentItem(
      icon: Icons.local_shipping_rounded,
      title: T('To your door', 'حتى باب بيتك'),
      body: T('Bottled in dark glass and delivered — pay on arrival.', 'يُعبأ في زجاج داكن ويُوصل إليك — ادفع عند الاستلام.'),
    ),
  ];
}
