import '../../../../core/localization/localized_text.dart';
import '../../domain/entities/product.dart';

/// Starter catalogue. Used when Firestore is empty or unreachable, and as
/// the source for `tool/seed_firestore.mjs`. Edit prices here or in Firestore.
abstract final class ProductLocalDataSource {
  static const _extraVirgin = LocalizedText('Extra virgin', 'بكر ممتاز');
  static const _gifts = LocalizedText('Gift sets', 'هدايا');
  static const _infused = LocalizedText('Infused', 'منكّه');

  static const products = <Product>[
    Product(
      id: 'areesh-evoo-500',
      name: LocalizedText('Areesh Extra Virgin', 'زيت العريش البكر الممتاز'),
      shortDescription: LocalizedText(
        'Our signature first cold press from Sinai olives.',
        'عصرتنا الأولى على البارد من زيتون سيناء.',
      ),
      description: LocalizedText(
        'Pressed within six hours of harvest from olives grown in the sandy soils of Al-Arish. '
            'Low acidity, rich in polyphenols and bursting with fresh green flavour — the everyday bottle for salads, dips and finishing.',
        'يُعصر خلال ست ساعات من القطف من زيتون مزروع في تربة العريش الرملية. '
            'حموضة منخفضة وغني بالبوليفينول ونكهة خضراء طازجة — زجاجة كل يوم للسلطات والغموس واللمسة الأخيرة.',
      ),
      tastingNotes: LocalizedText(
        'Green apple, fresh-cut grass, a gentle peppery finish.',
        'تفاح أخضر، عشب طازج، ونهاية خفيفة فلفلية.',
      ),
      highlights: [
        LocalizedText('Acidity below 0.4%', 'حموضة أقل من ٠٫٤٪'),
        LocalizedText('First cold press', 'عصرة أولى على البارد'),
        LocalizedText('Single-origin Al-Arish', 'مصدر واحد: العريش'),
      ],
      category: _extraVirgin,
      categoryId: 'extra-virgin',
      price: 420,
      volumeMl: 500,
      accentColor: 0xFF9AA33A,
      featured: true,
      sortOrder: 1,
    ),
    Product(
      id: 'areesh-evoo-1000',
      name: LocalizedText('Areesh Extra Virgin — Family', 'زيت العريش البكر الممتاز — عائلي'),
      shortDescription: LocalizedText(
        'The same signature oil in a generous family size.',
        'نفس الزيت المميز بحجم عائلي.',
      ),
      description: LocalizedText(
        'Our best-selling extra virgin olive oil in a one-litre bottle for kitchens that cook with olive oil every day.',
        'زيتنا البكر الممتاز الأكثر مبيعًا في زجاجة لتر للمطابخ التي تطبخ بزيت الزيتون كل يوم.',
      ),
      tastingNotes: LocalizedText(
        'Green apple, fresh-cut grass, a gentle peppery finish.',
        'تفاح أخضر، عشب طازج، ونهاية خفيفة فلفلية.',
      ),
      highlights: [
        LocalizedText('Best value per litre', 'أفضل قيمة للتر'),
        LocalizedText('Dark glass protects freshness', 'زجاج داكن يحافظ على النضارة'),
      ],
      category: _extraVirgin,
      categoryId: 'extra-virgin',
      price: 790,
      compareAtPrice: 840,
      volumeMl: 1000,
      accentColor: 0xFF8C9A2E,
      featured: true,
      sortOrder: 2,
    ),
    Product(
      id: 'areesh-early-harvest-250',
      name: LocalizedText('Early Harvest Reserve', 'حصاد مبكر — إصدار خاص'),
      shortDescription: LocalizedText(
        'Green olives picked in October. Intense and peppery.',
        'زيتون أخضر يُقطف في أكتوبر. نكهة قوية وفلفلية.',
      ),
      description: LocalizedText(
        'A limited reserve from the very first days of harvest, when olives are still green and polyphenols are at their peak. '
            'A drizzle transforms bread, soups and grilled vegetables.',
        'إصدار محدود من أول أيام الحصاد، حين يكون الزيتون أخضر والبوليفينول في ذروته. '
            'رشة منه تحوّل الخبز والشوربة والخضار المشوية.',
      ),
      tastingNotes: LocalizedText(
        'Artichoke, green tomato leaf, bold pepper kick.',
        'خرشوف، ورق طماطم أخضر، ولسعة فلفل جريئة.',
      ),
      highlights: [
        LocalizedText('Highest polyphenol content', 'أعلى نسبة بوليفينول'),
        LocalizedText('Limited batch', 'كمية محدودة'),
      ],
      category: _extraVirgin,
      categoryId: 'extra-virgin',
      price: 360,
      volumeMl: 250,
      accentColor: 0xFF6F8F2A,
      featured: true,
      sortOrder: 3,
    ),
    Product(
      id: 'areesh-lemon-250',
      name: LocalizedText('Lemon Infused Olive Oil', 'زيت زيتون بالليمون'),
      shortDescription: LocalizedText(
        'Extra virgin oil pressed with fresh Sinai lemons.',
        'زيت بكر ممتاز معصور مع ليمون سيناء الطازج.',
      ),
      description: LocalizedText(
        'Whole lemons are crushed together with our olives for a bright, natural citrus aroma — perfect over fish, salads and grilled chicken.',
        'يُهرس الليمون كاملًا مع الزيتون ليمنح رائحة حمضية طبيعية منعشة — مثالي مع السمك والسلطات والدجاج المشوي.',
      ),
      tastingNotes: LocalizedText('Zesty lemon, mellow and smooth.', 'ليمون منعش، ناعم ومتوازن.'),
      highlights: [
        LocalizedText('No artificial flavours', 'بدون نكهات صناعية'),
        LocalizedText('Co-pressed, not mixed', 'معصور معًا وليس مخلوطًا'),
      ],
      category: _infused,
      categoryId: 'infused',
      price: 290,
      volumeMl: 250,
      accentColor: 0xFFD8C443,
      sortOrder: 4,
    ),
    Product(
      id: 'areesh-gift-box',
      name: LocalizedText('Sinai Gift Box', 'صندوق هدايا سيناء'),
      shortDescription: LocalizedText(
        'Three 250 ml bottles in a handcrafted box.',
        'ثلاث زجاجات ٢٥٠ مل في صندوق مصنوع يدويًا.',
      ),
      description: LocalizedText(
        'Extra Virgin, Early Harvest and Lemon — the perfect taste of Al-Arish for someone you love, wrapped with a Bedouin-embroidered ribbon.',
        'البكر الممتاز والحصاد المبكر والليمون — طعم العريش لمن تحب، مغلف بشريط مطرّز بتطريز سيناوي.',
      ),
      tastingNotes: LocalizedText('A tasting journey in three bottles.', 'رحلة تذوق في ثلاث زجاجات.'),
      highlights: [
        LocalizedText('Ready to gift', 'جاهز للإهداء'),
        LocalizedText('Handmade Sinai embroidery', 'تطريز سيناوي يدوي'),
      ],
      category: _gifts,
      categoryId: 'gifts',
      price: 950,
      compareAtPrice: 1040,
      volumeMl: 750,
      accentColor: 0xFFC9A227,
      featured: true,
      sortOrder: 5,
    ),
  ];
}
