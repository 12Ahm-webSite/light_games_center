import 'dart:math';
import 'package:flutter/material.dart';

class RandomDecisionScreen extends StatefulWidget {
  const RandomDecisionScreen({super.key});

  @override
  State<RandomDecisionScreen> createState() => _RandomDecisionScreenState();
}

class _RandomDecisionScreenState extends State<RandomDecisionScreen> {
  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('القرار العشوائي'),
          centerTitle: true,
          bottom: const TabBar(
            tabs: [
              Tab(text: 'عجلة الحظ'),
              Tab(text: 'اقتباسات عشوائية'),
            ],
          ),
        ),
        body: const TabBarView(
          children: [
            // عجلة الحظ
            WheelOfFortuneTab(),

            // الاقتباسات العشوائية
            RandomQuotesTab(),
          ],
        ),
      ),
    );
  }
}

// عجلة الحظ
class WheelOfFortuneTab extends StatefulWidget {
  const WheelOfFortuneTab({super.key});

  @override
  State<WheelOfFortuneTab> createState() => _WheelOfFortuneTabState();
}

class _WheelOfFortuneTabState extends State<WheelOfFortuneTab>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  double _angle = 0;
  final List<String> _options = [
    'نعم',
    'أسأل مرة أخرى',
    'ربما',
    'حاول لاحقاً',
    'أكيد',
    'مستحيل',
    'لا ',
  ];
  String _result = '';

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 3),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _spinWheel() {
    if (_controller.isAnimating) return;

    setState(() {
      _result = '';
    });

    final random = DateTime.now().millisecondsSinceEpoch;
    final rotations = 5 + random % 3; // عدد الدورات بين 5 و 7
    final extraAngle = (random % 360) * (pi / 180); // زاوية إضافية عشوائية

    final animation = Tween<double>(
      begin: _angle,
      end: _angle + (2 * pi * rotations) + extraAngle,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.decelerate));

    _controller.reset();
    _controller.forward().then((_) {
      // حساب النتيجة بعد توقف العجلة
      final stoppedAngle = _angle % (2 * pi);
      final sectorAngle = 2 * pi / _options.length;
      final index =
          (_options.length - (stoppedAngle / sectorAngle).floor() - 1) %
          _options.length;

      setState(() {
        _result = _options[index];
      });
    });

    animation.addListener(() {
      setState(() {
        _angle = animation.value;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // عجلة الحظ
            Stack(
              alignment: Alignment.center,
              children: [
                Transform.rotate(
                  angle: _angle,
                  child: CustomPaint(
                    size: const Size(250, 250),
                    painter: WheelPainter(options: _options),
                  ),
                ),
                // مؤشر
                const Positioned(
                  top: 0,
                  child: Icon(
                    Icons.arrow_drop_down,
                    size: 40,
                    color: Colors.red,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 30),

            // نتيجة الدوران
            if (_result.isNotEmpty)
              Text(
                'النتيجة: $_result',
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.green,
                ),
              ),

            const SizedBox(height: 20),

            // زر الدوران
            ElevatedButton(
              onPressed: _spinWheel,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 30,
                  vertical: 15,
                ),
                textStyle: const TextStyle(fontSize: 18),
              ),
              child: Text(
                _controller.isAnimating ? 'جاري الدوران...' : 'ادر العجلة',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// رسم عجلة الحظ
class WheelPainter extends CustomPainter {
  final List<String> options;

  WheelPainter({required this.options});

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final sectorAngle = 2 * pi / options.length;

    final paint = Paint()..style = PaintingStyle.fill;
    final textStyle = const TextStyle(
      color: Colors.white,
      fontSize: 14,
      fontWeight: FontWeight.bold,
    );

    for (int i = 0; i < options.length; i++) {
      // تلوين القطاعات بشكل متناوب
      final color = i % 2 == 0 ? Colors.blue : Colors.orange;
      paint.color = color;

      // رسم القطاع
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        i * sectorAngle,
        sectorAngle,
        true,
        paint,
      );

      // كتابة النص
      final textAngle = i * sectorAngle + sectorAngle / 2;
      final textOffset = Offset(
        center.dx + (radius * 0.6) * cos(textAngle),
        center.dy + (radius * 0.6) * sin(textAngle),
      );

      final textPainter = TextPainter(
        text: TextSpan(text: options[i], style: textStyle),
        textDirection: TextDirection.rtl,
      )..layout();

      textPainter.paint(
        canvas,
        Offset(
          textOffset.dx - textPainter.width / 2,
          textOffset.dy - textPainter.height / 2,
        ),
      );
    }

    // رسم دائرة مركزية
    canvas.drawCircle(center, radius * 0.1, Paint()..color = Colors.white);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// الاقتباسات العشوائية
class RandomQuotesTab extends StatefulWidget {
  const RandomQuotesTab({super.key});

  @override
  State<RandomQuotesTab> createState() => _RandomQuotesTabState();
}

class _RandomQuotesTabState extends State<RandomQuotesTab> {
  final List<Map<String, String>> _quotes = [
    {'text': 'اعمل بصمت، نجاحك سيتحدث.', 'author': 'مجهول'},
    {
      'text': 'اعطِ الإنسان سمكة تطعمه يوماً، علمه الصيد تطعمه عمراً.',
      'author': 'مثل صيني',
    },
    {'text': 'كن أنت التغيير الذي تريد أن تراه في العالم.', 'author': 'غاندي'},
    {'text': 'رحم الله امرءاً عرف قدر نفسه.', 'author': 'عمر بن عبدالعزيز'},
    {
      'text': 'الحكمة الحقيقية تكمن في معرفة أنك لا تعرف شيئاً.',
      'author': 'سقراط',
    },
    {
      'text': 'اعمل لدنياك كأنك تعيش أبداً، واعمل لآخرتك كأنك تموت غداً.',
      'author': 'علي بن أبي طالب',
    },
    {'text': 'كل يوم فرصة جديدة.', 'author': 'مجهول'},
    {
      'text': 'ما نيل المطالب بالتمني ولكن تؤخذ الدنيا غلاباً.',
      'author': 'المتنبي',
    },
    {
      'text': 'التعليم هو أقوى سلاح يمكنك استخدامه لتغيير العالم.',
      'author': 'نيلسون مانديلا',
    },
    {'text': 'من حفر حفرة لأخيه وقع فيها.', 'author': 'مثل عربي'},
    {'text': 'الجمال جمال الروح.', 'author': 'مجهول'},
    {'text': 'العقل السليم في الجسم السليم.', 'author': 'مثل يوناني'},
    {
      'text': 'الحياة ليست انتظار العاصفة أن تمر، بل تعلم الرقص تحت المطر.',
      'author': 'فيفيان غرين',
    },
    {'text': 'العدل أساس الملك.', 'author': 'مثل عربي'},
    {'text': 'الطموح بلا عمل حلم فقط.', 'author': 'مجهول'},
    {'text': 'اعمل على صمتك، فهو أقوى من ضجيجك.', 'author': 'مجهول'},
    {'text': 'من جد وجد، ومن زرع حصد.', 'author': 'مثل عربي'},
    {'text': 'رحم الله امرءاً أهدى إلي عيوبي.', 'author': 'عمر بن الخطاب'},
    {
      'text': 'التجربة هي المدرسة الوحيدة التي يُصغي إليها الناس.',
      'author': 'إميرسون',
    },
    {'text': 'لا يُلدغ المؤمن من جحر مرتين.', 'author': 'النبي محمد ﷺ'},
    {'text': 'كن قدوة لا ناقداً.', 'author': 'مجهول'},
    {'text': 'من عرف قدره سلم.', 'author': 'مجهول'},
    {'text': 'الحكمة هي معرفة متى تتجاهل.', 'author': 'ويليام جيمس'},
    {'text': 'القوة في الاستمرار رغم التعب.', 'author': 'مجهول'},
    {'text': 'اعرف نفسك، كن نفسك، عبر عن نفسك.', 'author': 'أرسطو'},
    {'text': 'العقل البشري يمتد بقدر ما يمتد خياله.', 'author': 'وليام بليك'},
    {'text': 'المؤمن مرآة أخيه.', 'author': 'النبي محمد ﷺ'},
    {'text': 'الفن يغسل من الروح غبار الحياة اليومية.', 'author': 'بيكاسو'},
    {'text': 'كل ما يمكنك تخيله فهو حقيقي.', 'author': 'بابلو بيكاسو'},
    {'text': 'العزيمة تصنع المستحيل.', 'author': 'مجهول'},
    {'text': 'الصبر مفتاح الفرج.', 'author': 'مثل عربي'},
    {'text': 'من لا يخطط، يخطط للفشل.', 'author': 'بنجامين فرانكلين'},
    {'text': 'كن النسخة الأفضل من نفسك.', 'author': 'مجهول'},
    {'text': 'لا تنتظر الظروف المثالية، اصنعها.', 'author': 'مجهول'},
    {'text': 'اعقلها وتوكل.', 'author': 'النبي محمد ﷺ'},
    {
      'text': 'كل إنسان هو المهندس الحقيقي لحياته.',
      'author': 'هنري ديفيد ثورو',
    },
    {'text': 'القناعة كنز لا يفنى.', 'author': 'مثل عربي'},
    {'text': 'الماضي درس وليس سجناً.', 'author': 'مجهول'},
    {'text': 'رحم الله امرءاً كف لسانه.', 'author': 'عمر بن الخطاب'},
    {
      'text':
          'العقل العظيم يناقش الأفكار؛ العادي يناقش الأحداث؛ الصغير يناقش الأشخاص.',
      'author': 'إلينور روزفلت',
    },
    {'text': 'من جدّ في طلب العلم نال.', 'author': 'مجهول'},
    {'text': 'الجهل عدو الإنسان.', 'author': 'علي بن أبي طالب'},
    {'text': 'الفشل بداية النجاح.', 'author': 'مجهول'},
    {'text': 'كما تزرع تحصد.', 'author': 'مثل عالمي'},
    {
      'text':
          'اعمل كما لو أنك لا تحتاج المال، أحب كما لو أنك لم تُجرح قط، وارقص كما لو أن لا أحد يراك.',
      'author': 'مارك توين',
    },
    {'text': 'العظمة تبدأ بخطوة صغيرة.', 'author': 'مجهول'},
    {'text': 'خيركم خيركم لأهله.', 'author': 'النبي محمد ﷺ'},
    {'text': 'العلم بلا عمل كالشجر بلا ثمر.', 'author': 'الغزالي'},
    {'text': 'الشجاعة لا تعني غياب الخوف بل مواجهته.', 'author': 'مجهول'},
    {'text': 'العبرة بالخواتيم.', 'author': 'مثل عربي'},
    {'text': 'الحياة تجارب.', 'author': 'مثل عالمي'},
    {'text': 'الحرية لا تُعطى، إنها تُنتزع.', 'author': 'مارتن لوثر كينغ'},
    {'text': 'الحكمة تبدأ بالدهشة.', 'author': 'أفلاطون'},
    {'text': 'من خاف أدلج، ومن أدلج بلغ المنزل.', 'author': 'النبي محمد ﷺ'},
    {'text': 'المعرفة قوة.', 'author': 'فرنسيس بيكون'},
    {'text': 'اعرف الحق تعرف أهله.', 'author': 'علي بن أبي طالب'},
    {'text': 'الصحة تاج على رؤوس الأصحاء.', 'author': 'مثل عربي'},
    {
      'text': 'أكثر الناس قوة هم أولئك الذين يتغلبون على أنفسهم.',
      'author': 'سقراط',
    },
    {
      'text': 'العقل مثل المظلة، لا يعمل إلا إذا فُتح.',
      'author': 'ألبرت أينشتاين',
    },
    {'text': 'الجوع كافر.', 'author': 'مثل عربي'},
    {'text': 'لا راحة لمن تعجل الراحة.', 'author': 'ابن القيم'},
    {'text': 'اعمل الخير وارمه في البحر.', 'author': 'مثل عربي'},
    {
      'text': 'الشجاعة هي المقاومة للخوف وليست غياب الخوف.',
      'author': 'مارك توين',
    },
    {
      'text': 'العلم بلا دين أعرج، والدين بلا علم أعمى.',
      'author': 'ألبرت أينشتاين',
    },
    {'text': 'اطلبوا العلم ولو بالصين.', 'author': 'النبي محمد ﷺ'},
    {'text': 'المعرفة تبدأ بالدهشة.', 'author': 'أفلاطون'},
    {'text': 'اعمل بصمت، نجاحك سيفضحهم.', 'author': 'مجهول'},
    {
      'text': 'السؤال ليس من سيعطيني الفرصة، بل من سيوقفني.',
      'author': 'آين راند',
    },
    {'text': 'العلم فريضة على كل مسلم ومسلمة.', 'author': 'النبي محمد ﷺ'},
    {'text': 'التفاؤل شجاعة.', 'author': 'فولتير'},
    {'text': 'من عمل بما علم ورثه الله علم ما لم يعلم.', 'author': 'مجهول'},
    {'text': 'الحلم سيد الأخلاق.', 'author': 'مجهول'},
    {'text': 'العلم نور.', 'author': 'مثل عربي'},
    {'text': 'الطيور على أشكالها تقع.', 'author': 'مثل عالمي'},
    {'text': 'من عرف نفسه فقد عرف ربه.', 'author': 'مجهول'},
    {'text': 'الحاجة أم الاختراع.', 'author': 'مثل عالمي'},
    {'text': 'إذا عزمت فتوكل على الله.', 'author': 'القرآن الكريم'},
    {'text': 'لا تقل مستحيل، قل سأحاول.', 'author': 'مجهول'},
    {'text': 'الوقت كالسيف إن لم تقطعه قطعك.', 'author': 'مثل عربي'},
    {'text': 'من جدّ في طلب العلم نال.', 'author': 'مجهول'},
    {
      'text': 'الحياة ليست شيئاً جاهزاً، إنها تأتي من أفعالك.',
      'author': 'دالاي لاما',
    },
    {'text': 'العلم فريضة على كل مسلم.', 'author': 'النبي محمد ﷺ'},
    {'text': 'من تواضع لله رفعه.', 'author': 'النبي محمد ﷺ'},
    {'text': 'الماء أهون موجود وأعز مفقود.', 'author': 'مثل عربي'},
    {
      'text': 'الجمال ليس في الوجه، الجمال جمال الروح.',
      'author': 'جبران خليل جبران',
    },
    {'text': 'أطلبوا الموت توهب لكم الحياة.', 'author': 'الإمام الحسين'},
    {'text': 'الموسيقى تعبر عما لا يمكن قوله.', 'author': 'فيكتور هوغو'},
    {'text': 'اعمل بصمت ودع إنجازك يتكلم.', 'author': 'مجهول'},
    {'text': 'الحياة تجارب وليست أوهام.', 'author': 'مجهول'},
    {
      'text': 'السعادة ليست شيئاً جاهزاً، إنها تأتي من أفعالك.',
      'author': 'دالاي لاما',
    },
    {'text': 'العقل زينة.', 'author': 'مثل عربي'},
    {
      'text': 'الوقت هو الشيء الوحيد الذي لا يمكننا استرجاعه.',
      'author': 'ستيف جوبز',
    },
    {'text': 'من لم يشكر الناس لم يشكر الله.', 'author': 'النبي محمد ﷺ'},
    {'text': 'العقل ميزان.', 'author': 'مثل عربي'},
    {'text': 'الرأي قبل شجاعة الشجعان.', 'author': 'المتنبي'},
    {'text': 'التجربة أم العلم.', 'author': 'مثل عربي'},
    {'text': 'إذا كنت ذا رأي فكن ذا عزيمة.', 'author': 'المتنبي'},
    {'text': 'النجاح عادة، وليس صدفة.', 'author': 'مجهول'},
    {'text': 'الدنيا دار ممر وليست دار مقر.', 'author': 'علي بن أبي طالب'},
    {'text': 'العفو عند المقدرة.', 'author': 'مثل عربي'},
  ];

  int _currentQuoteIndex = 0;

  void _getRandomQuote() {
    final random = DateTime.now().millisecondsSinceEpoch % _quotes.length;
    setState(() {
      _currentQuoteIndex = random;
    });
  }

  @override
  void initState() {
    super.initState();
    _getRandomQuote();
  }

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.format_quote, size: 50, color: Colors.grey[600]),
            const SizedBox(height: 20),
            Card(
              elevation: 5,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  children: [
                    Text(
                      _quotes[_currentQuoteIndex]['text']!,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 18,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 15),
                    Text(
                      '- ${_quotes[_currentQuoteIndex]['author']!}',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[700],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: _getRandomQuote,
              child: const Text('اقتباس عشوائي'),
            ),
            const SizedBox(height: 15),
            IconButton(
              icon: const Icon(Icons.share),
              onPressed: () {
                // مشاركة الاقتباس
                final quote = _quotes[_currentQuoteIndex];
                // يمكن تنفيذ مشاركة الاقتباس هنا
              },
              tooltip: 'مشاركة الاقتباس',
            ),
          ],
        ),
      ),
    );
  }
}
