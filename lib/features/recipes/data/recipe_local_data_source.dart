import '../../../core/localization/localized_text.dart';
import '../domain/recipe_domain.dart';

typedef T = LocalizedText;

/// Starter recipes. Each one features an Areesh product via [Recipe.productId].
abstract final class RecipeLocalDataSource {
  static const recipes = <Recipe>[
    Recipe(
      id: 'dukkah-dip',
      title: T('Sinai Dukkah & Olive Oil Dip', 'دقة سيناء مع زيت الزيتون'),
      summary: T(
        'The Bedouin welcome: warm bread, toasted spices and a pool of green-gold oil.',
        'ترحيب البدو: خبز دافئ وتوابل محمصة وبركة من الزيت الذهبي الأخضر.',
      ),
      minutes: 15,
      servings: 4,
      difficulty: Difficulty.easy,
      ingredients: [
        T('½ cup Areesh Extra Virgin olive oil', '½ كوب زيت العريش البكر الممتاز'),
        T('3 tbsp sesame seeds', '٣ ملاعق كبيرة سمسم'),
        T('2 tbsp coriander seeds', '٢ ملعقة كبيرة كزبرة حب'),
        T('1 tbsp cumin seeds', '١ ملعقة كبيرة كمون حب'),
        T('¼ cup hazelnuts or peanuts', '¼ كوب بندق أو فول سوداني'),
        T('Sea salt and black pepper', 'ملح بحري وفلفل أسود'),
        T('Warm baladi bread', 'عيش بلدي دافئ'),
      ],
      steps: [
        T('Toast the nuts in a dry pan until golden, then set aside.', 'حمّص المكسرات في مقلاة جافة حتى تذهب ثم ارفعها.'),
        T('Toast sesame, coriander and cumin for 1–2 minutes until fragrant.', 'حمّص السمسم والكزبرة والكمون دقيقة أو اثنتين حتى تفوح الرائحة.'),
        T('Crush everything coarsely with salt and pepper in a mortar.', 'اهرس الكل بخشونة مع الملح والفلفل في الهون.'),
        T('Pour the olive oil into a shallow bowl. Dip bread in oil, then in dukkah.', 'صب الزيت في طبق واسع. اغمس الخبز في الزيت ثم في الدقة.'),
      ],
      tip: T(
        'Never heat the oil here — served raw, Areesh Extra Virgin keeps its fresh grassy aroma and all its polyphenols.',
        'لا تسخّن الزيت هنا — زيت العريش البكر نيئًا يحتفظ برائحته العشبية الطازجة وكل البوليفينول.',
      ),
      productId: 'areesh-evoo-500',
      colors: [0xFF8C6A3B, 0xFFC9A227],
      sortOrder: 1,
    ),
    Recipe(
      id: 'lemon-sea-bass',
      title: T('Al-Arish Grilled Sea Bass', 'قاروص مشوي على طريقة العريش'),
      summary: T(
        'Fresh Mediterranean fish, charred and finished with lemon olive oil.',
        'سمك متوسطي طازج، مشوي ومُنهى بزيت الزيتون بالليمون.',
      ),
      minutes: 30,
      servings: 2,
      difficulty: Difficulty.medium,
      ingredients: [
        T('2 whole sea bass, cleaned', '٢ سمكة قاروص كاملة منظفة'),
        T('4 tbsp Areesh Lemon olive oil', '٤ ملاعق كبيرة زيت العريش بالليمون'),
        T('4 garlic cloves, crushed', '٤ فصوص ثوم مهروسة'),
        T('1 tsp cumin, 1 tsp paprika', '١ ملعقة صغيرة كمون، ١ ملعقة صغيرة بابريكا'),
        T('Fresh parsley and lemon slices', 'بقدونس طازج وشرائح ليمون'),
        T('Salt to taste', 'ملح حسب الرغبة'),
      ],
      steps: [
        T('Score the fish on both sides and rub with salt, garlic and spices.', 'شرّح السمك من الجانبين وادهنه بالملح والثوم والتوابل.'),
        T('Stuff with parsley and lemon slices; brush with 2 tbsp of the oil.', 'احشه بالبقدونس وشرائح الليمون وادهنه بملعقتين من الزيت.'),
        T('Grill 6–8 minutes per side until the skin is crisp.', 'اشوه ٦–٨ دقائق لكل جانب حتى يصبح الجلد مقرمشًا.'),
        T('Drizzle the remaining lemon oil over the hot fish and serve.', 'رش باقي زيت الليمون على السمك الساخن وقدّمه.'),
      ],
      tip: T(
        'Areesh Lemon oil is co-pressed with whole Sinai lemons, so it brings brightness without the bitterness of bottled juice.',
        'زيت العريش بالليمون معصور مع ليمون سيناء الكامل، فيمنح انتعاشًا بدون مرارة العصير المعلّب.',
      ),
      productId: 'areesh-lemon-250',
      colors: [0xFF2E6F8E, 0xFFD8C443],
      sortOrder: 2,
    ),
    Recipe(
      id: 'ful-medames',
      title: T('Ful Medames with Early Harvest Oil', 'فول مدمس بزيت الحصاد المبكر'),
      summary: T(
        "Egypt's favourite breakfast, upgraded with a peppery green finish.",
        'فطور مصر المفضل، بلمسة خضراء فلفلية مميزة.',
      ),
      minutes: 15,
      servings: 3,
      difficulty: Difficulty.easy,
      ingredients: [
        T('2 cups cooked fava beans', '٢ كوب فول مدمس مطبوخ'),
        T('3 tbsp Areesh Early Harvest oil', '٣ ملاعق كبيرة زيت العريش حصاد مبكر'),
        T('1 lemon, juiced', 'عصير ليمونة'),
        T('1 garlic clove, crushed', 'فص ثوم مهروس'),
        T('1 tsp cumin, salt', '١ ملعقة صغيرة كمون، ملح'),
        T('Chopped tomato, parsley, chilli', 'طماطم مقطعة، بقدونس، شطة'),
      ],
      steps: [
        T('Warm the beans with a splash of their liquid and mash lightly.', 'سخّن الفول مع قليل من مائه واهرسه هرسًا خفيفًا.'),
        T('Stir in garlic, cumin, lemon juice and salt.', 'أضف الثوم والكمون وعصير الليمون والملح وقلّب.'),
        T('Top with tomato, parsley and chilli.', 'زيّنه بالطماطم والبقدونس والشطة.'),
        T('Finish with a generous swirl of Early Harvest oil just before serving.', 'أنهِه بدوامة سخية من زيت الحصاد المبكر قبل التقديم مباشرة.'),
      ],
      tip: T(
        'The bold pepper of early-harvest oil is the sign of high polyphenols — it turns a humble plate into something special.',
        'اللسعة الفلفلية في زيت الحصاد المبكر علامة على ارتفاع البوليفينول — وتحوّل الطبق البسيط إلى شيء مميز.',
      ),
      productId: 'areesh-early-harvest-250',
      colors: [0xFF6F8F2A, 0xFFB5562F],
      sortOrder: 3,
    ),
    Recipe(
      id: 'fattoush',
      title: T('Crunchy Fattoush Salad', 'سلطة فتوش مقرمشة'),
      summary: T(
        'Crisp vegetables, toasted bread and a tangy sumac olive-oil dressing.',
        'خضار مقرمش وخبز محمص وصوص زيت الزيتون بالسماق.',
      ),
      minutes: 20,
      servings: 4,
      difficulty: Difficulty.easy,
      ingredients: [
        T('2 baladi breads, cut and toasted', '٢ رغيف عيش بلدي مقطع ومحمص'),
        T('Cucumber, tomato, radish, lettuce', 'خيار، طماطم، فجل، خس'),
        T('Fresh mint and parsley', 'نعناع وبقدونس طازج'),
        T('5 tbsp Areesh Extra Virgin oil', '٥ ملاعق كبيرة زيت العريش البكر'),
        T('2 tbsp lemon juice, 1 tbsp pomegranate molasses', '٢ ملعقة عصير ليمون، ١ ملعقة دبس رمان'),
        T('1 tbsp sumac, salt', '١ ملعقة كبيرة سماق، ملح'),
      ],
      steps: [
        T('Toss the bread pieces in 1 tbsp oil and bake until crisp.', 'قلّب الخبز مع ملعقة زيت واخبزه حتى يقرمش.'),
        T('Chop all vegetables and herbs into a large bowl.', 'قطّع الخضار والأعشاب في وعاء كبير.'),
        T('Whisk the remaining oil with lemon, molasses, sumac and salt.', 'اخفق باقي الزيت مع الليمون ودبس الرمان والسماق والملح.'),
        T('Dress the salad and add the bread right before serving.', 'أضف الصوص للسلطة والخبز قبل التقديم مباشرة.'),
      ],
      tip: T(
        'A good dressing is 70% oil — so the oil is the flavour. Areesh Extra Virgin gives a fruity base that balances the sour sumac.',
        'الصوص الجيد ٧٠٪ منه زيت — أي أن الزيت هو النكهة. زيت العريش البكر يمنح قاعدة فاكهية توازن حموضة السماق.',
      ),
      productId: 'areesh-evoo-500',
      colors: [0xFF3E8E41, 0xFFB5562F],
      sortOrder: 4,
    ),
    Recipe(
      id: 'olive-oil-orange-cake',
      title: T('Olive Oil & Orange Cake', 'كيكة زيت الزيتون والبرتقال'),
      summary: T(
        'Moist, fragrant and dairy-light — olive oil makes the best cakes.',
        'طرية وعطرة وخفيفة — زيت الزيتون يصنع أفضل الكيك.',
      ),
      minutes: 55,
      servings: 8,
      difficulty: Difficulty.medium,
      ingredients: [
        T('¾ cup Areesh Extra Virgin oil', '¾ كوب زيت العريش البكر الممتاز'),
        T('3 eggs, 1 cup sugar', '٣ بيضات، ١ كوب سكر'),
        T('Zest and juice of 2 oranges', 'قشر وعصير ٢ برتقالة'),
        T('2 cups flour, 2 tsp baking powder', '٢ كوب دقيق، ٢ ملعقة صغيرة بيكنج بودر'),
        T('½ cup yoghurt, pinch of salt', '½ كوب زبادي، رشة ملح'),
      ],
      steps: [
        T('Heat the oven to 180°C and line a 23 cm tin.', 'سخّن الفرن على ١٨٠ درجة وجهّز قالب ٢٣ سم.'),
        T('Whisk eggs and sugar until pale, then stream in the oil.', 'اخفق البيض والسكر حتى يفتح لونه ثم أضف الزيت تدريجيًا.'),
        T('Add zest, juice and yoghurt; fold in flour, baking powder and salt.', 'أضف القشر والعصير والزبادي ثم قلّب الدقيق والبيكنج بودر والملح.'),
        T('Bake 40–45 minutes. Brush with a little oil and orange juice while warm.', 'اخبزها ٤٠–٤٥ دقيقة. ادهنها بقليل من الزيت وعصير البرتقال وهي دافئة.'),
      ],
      tip: T(
        "Olive oil keeps cakes moist for days. Our extra virgin's fruity notes pair beautifully with citrus.",
        'زيت الزيتون يحافظ على طراوة الكيك لأيام. ونكهات زيتنا الفاكهية تتناغم رائعًا مع الحمضيات.',
      ),
      productId: 'areesh-evoo-1000',
      colors: [0xFFE08A2E, 0xFFC9A227],
      sortOrder: 5,
    ),
    Recipe(
      id: 'hummus',
      title: T('Silky Hummus, Areesh Style', 'حمص ناعم على طريقة العريش'),
      summary: T(
        'Creamy chickpeas crowned with a golden pool of olive oil.',
        'حمص كريمي يتوجه زيت زيتون ذهبي.',
      ),
      minutes: 20,
      servings: 4,
      difficulty: Difficulty.easy,
      ingredients: [
        T('2 cups cooked chickpeas, warm', '٢ كوب حمص مسلوق دافئ'),
        T('⅓ cup tahini', '⅓ كوب طحينة'),
        T('1 lemon, 1 garlic clove', 'ليمونة، فص ثوم'),
        T('Ice-cold water, salt, cumin', 'ماء مثلج، ملح، كمون'),
        T('4 tbsp Areesh Early Harvest oil', '٤ ملاعق كبيرة زيت حصاد مبكر'),
      ],
      steps: [
        T('Blend tahini, lemon, garlic and salt until thick.', 'اخلط الطحينة والليمون والثوم والملح حتى تتماسك.'),
        T('Add the warm chickpeas and blend, adding ice water until silky.', 'أضف الحمص الدافئ واخلط مع إضافة الماء المثلج حتى يصبح ناعمًا.'),
        T('Spread in a plate, make a well and fill it with the oil.', 'افرده في طبق واصنع تجويفًا واملأه بالزيت.'),
        T('Dust with cumin or paprika and serve with bread.', 'رش الكمون أو البابريكا وقدمه مع الخبز.'),
      ],
      tip: T(
        "Hummus is only as good as the oil on top — Areesh Early Harvest's peppery kick cuts through the creamy tahini.",
        'جودة الحمص من جودة الزيت فوقه — ولسعة زيت الحصاد المبكر توازن قوام الطحينة الكريمي.',
      ),
      productId: 'areesh-early-harvest-250',
      colors: [0xFFD9B77E, 0xFF6F8F2A],
      sortOrder: 6,
    ),
  ];
}
