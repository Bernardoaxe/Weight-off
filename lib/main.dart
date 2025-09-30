import 'package:flutter/material.dart';

void main() {
  runApp(const WeightOffApp());
}

class WeightOffApp extends StatefulWidget {
  const WeightOffApp({super.key});

  @override
  State<WeightOffApp> createState() => _WeightOffAppState();
}

class _WeightOffAppState extends State<WeightOffApp> {
  late final LanguageController _languageController;

  @override
  void initState() {
    super.initState();
    _languageController = LanguageController();
  }

  @override
  void dispose() {
    _languageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _languageController,
      builder: (context, _) {
        return LanguageScope(
          controller: _languageController,
          child: MaterialApp(
            title: AppStrings(_languageController.language).appTitle,
            debugShowCheckedModeBanner: false,
            theme: ThemeData(
              colorScheme: ColorScheme.fromSeed(
                seedColor: const Color(0xFF4CAF93),
                brightness: Brightness.light,
              ),
              scaffoldBackgroundColor: const Color(0xFFF6F8F9),
              textTheme: Theme.of(context).textTheme.apply(
                    fontFamily: 'Roboto',
                  ),
            ),
            home: const WelcomeScreen(),
          ),
        );
      },
    );
  }
}

enum AppLanguage { portuguese, english }

extension AppLanguageX on AppLanguage {
  Locale get locale => switch (this) {
        AppLanguage.portuguese => const Locale('pt', 'PT'),
        AppLanguage.english => const Locale('en', 'US'),
      };
}

class LanguageController extends ChangeNotifier {
  AppLanguage _language = AppLanguage.portuguese;

  AppLanguage get language => _language;

  void setLanguage(AppLanguage language) {
    if (_language == language) return;
    _language = language;
    notifyListeners();
  }
}

class LanguageScope extends InheritedNotifier<LanguageController> {
  const LanguageScope({
    required LanguageController controller,
    required Widget child,
    super.key,
  }) : super(notifier: controller, child: child);

  static LanguageController of(BuildContext context) {
    final scope =
        context.dependOnInheritedWidgetOfExactType<LanguageScope>();
    assert(scope != null, 'No LanguageScope found in context');
    return scope!.notifier!;
  }
}

class LanguageBuilder extends StatelessWidget {
  const LanguageBuilder({required this.builder, super.key});

  final Widget Function(
    BuildContext context,
    AppStrings strings,
    LanguageController controller,
  ) builder;

  @override
  Widget build(BuildContext context) {
    final controller = LanguageScope.of(context);
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        return builder(context, AppStrings(controller.language), controller);
      },
    );
  }
}

class LanguageMenuButton extends StatelessWidget {
  const LanguageMenuButton({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    final controller = LanguageScope.of(context);
    return AnimatedBuilder(
      animation: controller,
      builder: (context, _) {
        final strings = AppStrings(controller.language);
        final label = strings.languageName(controller.language);
        return PopupMenuButton<AppLanguage>(
          tooltip: strings.languageMenuTooltip,
          onSelected: controller.setLanguage,
          itemBuilder: (context) => AppLanguage.values
              .map(
                (language) => PopupMenuItem<AppLanguage>(
                  value: language,
                  child: Text(strings.languageName(language)),
                ),
              )
              .toList(),
          child: compact
              ? const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8),
                  child: Icon(Icons.language, color: Color(0xFF23405B)),
                )
              : Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFCBD5E1)),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x11000000),
                        blurRadius: 12,
                        offset: Offset(0, 6),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.language,
                          size: 18, color: Color(0xFF23405B)),
                      const SizedBox(width: 8),
                      Text(
                        label,
                        style: const TextStyle(
                          color: Color(0xFF23405B),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Icon(Icons.expand_more,
                          size: 18, color: Color(0xFF23405B)),
                    ],
                  ),
                ),
        );
      },
    );
  }
}

class AppStrings {
  AppStrings(this.language);

  final AppLanguage language;

  bool get isPt => language == AppLanguage.portuguese;

  String get appTitle => 'Weight Off';

  String languageName(AppLanguage target) =>
      target == AppLanguage.portuguese ? 'Português' : 'English';

  String get languageMenuTooltip =>
      isPt ? 'Selecionar idioma' : 'Choose language';

  String get welcomeHeadline => isPt
      ? 'Planeia a tua jornada de perda de peso'
      : 'Plan your weight-loss journey';

  String get welcomeBody => isPt
      ? 'Descobre o teu IMC, recebe recomendações personalizadas e um plano alimentar semanal para manter o foco e a motivação.'
      : 'Discover your BMI, get personalised recommendations and a weekly meal plan to stay focused and motivated.';

  String get welcomeCta => isPt ? 'Começar agora' : 'Start now';

  String get welcomeDisclaimer => isPt
      ? 'Personalizado em segundos, baseado nos teus dados e objetivos.'
      : 'Personalised in seconds, based on your data and goals.';

  String get welcomeFeatureAnalysis =>
      isPt ? 'Análise do teu IMC' : 'BMI insights tailored to you';

  String get welcomeFeatureMeals =>
      isPt ? 'Plano alimentar equilibrado' : 'Balanced weekly meals';

  String get welcomeFeatureGoals =>
      isPt ? 'Metas semanais realistas' : 'Realistic weekly goals';

  String get formTitle => isPt ? 'Os teus dados' : 'Your details';

  String get formPersonalInformation =>
      isPt ? 'Informações pessoais' : 'Personal information';

  String get formNameLabel => isPt ? 'Nome' : 'Name';

  String get formNameError => isPt
      ? 'Por favor, escreve o teu nome'
      : 'Please enter your name';

  String get formAgeLabel => isPt ? 'Idade' : 'Age';

  String get formAgeEmptyError =>
      isPt ? 'Indica a tua idade' : 'Tell us your age';

  String get formAgeRangeError => isPt
      ? 'Insere uma idade entre 16 e 90 anos'
      : 'Enter an age between 16 and 90 years';

  String get formBodyMeasurements =>
      isPt ? 'Medidas corporais' : 'Body measurements';

  String get formHeightLabel => isPt ? 'Altura (cm)' : 'Height (cm)';

  String get formHeightEmptyError =>
      isPt ? 'Indica a tua altura' : 'Tell us your height';

  String get formHeightRangeError => isPt
      ? 'Insere uma altura entre 120 e 220 cm'
      : 'Enter a height between 120 and 220 cm';

  String get formWeightLabel =>
      isPt ? 'Peso atual (kg)' : 'Current weight (kg)';

  String get formWeightEmptyError =>
      isPt ? 'Indica o teu peso' : 'Tell us your weight';

  String get formWeightRangeError => isPt
      ? 'Insere um peso entre 40 e 220 kg'
      : 'Enter a weight between 40 and 220 kg';

  String get formWeeklyGoalLabel =>
      isPt ? 'Objetivo semanal' : 'Weekly goal';

  String get formSubmitButton => isPt
      ? 'Ver plano personalizado'
      : 'See personalised plan';

  String get goalHalfTitle => isPt
      ? 'Perder 0,5 kg/semana'
      : 'Lose 0.5 kg/week';

  String get goalHalfDescription => isPt
      ? 'Défice moderado, sustentável e mais fácil de manter.'
      : 'Moderate deficit, sustainable and easier to maintain.';

  String get goalOneTitle =>
      isPt ? 'Perder 1 kg/semana' : 'Lose 1 kg/week';

  String get goalOneDescription => isPt
      ? 'Défice mais agressivo para resultados rápidos.'
      : 'More aggressive deficit for faster results.';

  String planGreeting(String name) =>
      isPt ? 'Olá, $name! 👋' : 'Hello, $name! 👋';

  String planGuide(String lossLabel) => isPt
      ? 'Este é o teu guia para perder $lossLabel por semana.'
      : 'This is your guide to lose $lossLabel per week.';

  String get planTitle => isPt ? 'O teu plano' : 'Your plan';

  String get planWeeklyMealsTitle =>
      isPt ? 'Plano alimentar da semana' : 'Weekly meal plan';

  String get planHighlightImc => isPt ? 'IMC' : 'BMI';

  String get planHighlightHealthyWeight =>
      isPt ? 'Peso saudável' : 'Healthy weight';

  String get planHighlightHealthyWeightDescription =>
      isPt ? 'Intervalo saudável recomendado' : 'Recommended healthy range';

  String get bmiUnderweight => isPt ? 'Abaixo do peso' : 'Underweight';

  String get bmiHealthy => isPt ? 'Peso saudável' : 'Healthy weight';

  String get bmiOverweight => isPt ? 'Sobrepeso' : 'Overweight';

  String get bmiObese => isPt ? 'Obesidade' : 'Obesity';

  String get aiCardTitle =>
      isPt ? 'Personalizar plano com IA' : 'Personalise plan with AI';

  String get aiCardDescription => isPt
      ? 'Diz-nos quais alimentos preferes evitar e sugerimos alternativas automaticamente.'
      : 'Tell us which foods you would rather avoid and we will suggest alternatives automatically.';

  String get aiCardButton =>
      isPt ? 'Ajustar preferências' : 'Adjust preferences';

  String get aiActivePreferencesLabel =>
      isPt ? 'Preferências aplicadas' : 'Applied preferences';

  String get aiClearButton =>
      isPt ? 'Remover ajustes' : 'Remove adjustments';

  String get aiSheetTitle =>
      isPt ? 'O que queres ajustar?' : 'What would you like to adjust?';

  String get aiSheetSubtitle => isPt
      ? 'Lista os alimentos, ingredientes ou texturas a evitar. Usa vírgulas para separar cada preferência.'
      : 'List the foods, ingredients or textures you want to avoid. Use commas to separate each preference.';

  String get aiSheetHint =>
      isPt ? 'Ex.: frango, lactose, banana...' : 'Eg: chicken, lactose, banana...';

  String get aiSheetCategoriesTitle =>
      isPt ? 'Categorias rápidas' : 'Quick categories';

  String get aiSheetCategoriesSubtitle => isPt
      ? 'Seleciona categorias comuns para evitar rapidamente.'
      : 'Select common categories to avoid instantly.';

  String get aiCategoryFruits => isPt ? 'Frutas' : 'Fruits';

  String get aiCancelButton => isPt ? 'Cancelar' : 'Cancel';

  String get aiApplyButton => isPt ? 'Aplicar' : 'Apply';

  String get aiInputValidation => isPt
      ? 'Adiciona pelo menos uma preferência ou categoria para continuar.'
      : 'Add at least one preference or category to continue.';

  String aiSnackApplied(Set<String> matched) => isPt
      ? 'Plano atualizado para evitar: ${_formatList(matched)}.'
      : 'Plan updated to avoid: ${_formatList(matched)}.';

  String get aiSnackNoChanges => isPt
      ? 'Mantivemos o plano original; não encontrámos substituições para os pedidos.'
      : 'We kept the original plan; no matching substitutions were found.';

  String get aiSnackCleared => isPt
      ? 'Reverteste para o plano original.'
      : 'Reverted to the original plan.';

  String get surveyTitle => isPt
      ? 'Personaliza o teu plano alimentar'
      : 'Personalise your meal plan';

  String get surveySubtitle => isPt
      ? 'Responde a três perguntas rápidas para ajustarmos o plano aos teus hábitos.'
      : 'Answer three quick questions so we can adapt the plan to your habits.';

  String get surveyPantryQuestion => isPt
      ? 'O que descreve melhor a tua despensa?'
      : 'What best describes your pantry?';

  String get surveyPantryStaples => isPt
      ? 'Básicos do dia a dia (arroz, massa, enlatados)'
      : 'Everyday staples (rice, pasta, canned goods)';

  String get surveyPantryFresh => isPt
      ? 'Produtos frescos e proteínas magras'
      : 'Fresh produce and lean proteins';

  String get surveyPantryPlant => isPt
      ? 'Opções à base de plantas e integrais'
      : 'Plant-based and wholefood options';

  String get surveyProteinQuestion => isPt
      ? 'Qual é a tua preferência principal de proteína?'
      : 'What is your main protein preference?';

  String get surveyProteinPoultry => isPt
      ? 'Frango e peru'
      : 'Chicken and turkey';

  String get surveyProteinFish => isPt
      ? 'Peixe e marisco'
      : 'Fish and seafood';

  String get surveyProteinVegetarian => isPt
      ? 'Vegetariano/sem carne'
      : 'Vegetarian / meat-free';

  String get surveyExtrasQuestion => isPt
      ? 'Há algo que queres evitar?'
      : 'Anything else you would like to avoid?';

  String get surveyExtrasHint => isPt
      ? 'Escolhe as categorias que não queres ver no plano.'
      : 'Pick any categories you would rather leave out.';

  String get surveyFreeTextLabel => isPt
      ? 'Lista extra de alimentos a evitar (opcional)'
      : 'Extra foods to avoid (optional)';

  String get surveyContinueButton => isPt
      ? 'Continuar para o plano'
      : 'Continue to plan';

  String _formatList(Iterable<String> items) {
    final list = items.toList();
    if (list.isEmpty) return '';
    if (list.length == 1) return list.first;
    final head = list.sublist(0, list.length - 1).join(', ');
    final tail = list.last;
    return isPt ? '$head e $tail' : '$head and $tail';
  }
}

class LocalizedText {
  const LocalizedText({required this.pt, required this.en});

  final String pt;
  final String en;

  String resolve(AppLanguage language) =>
      language == AppLanguage.portuguese ? pt : en;

  LocalizedText copyWith({String? pt, String? en}) =>
      LocalizedText(pt: pt ?? this.pt, en: en ?? this.en);
}


class PreferenceSelection {
  const PreferenceSelection({required this.freeText, required this.categoryIds});

  final String freeText;
  final Set<String> categoryIds;
}

class PreferenceCategory {
  const PreferenceCategory({
    required this.id,
    required this.label,
    required this.tokens,
  });

  final String id;
  final LocalizedText label;
  final List<String> tokens;

  String labelFor(AppLanguage language) => label.resolve(language);
}

PreferenceCategory? _findPreferenceCategory(String id) {
  for (final category in _preferenceCategories) {
    if (category.id == id) return category;
  }
  return null;
}

const List<PreferenceCategory> _preferenceCategories = [
  PreferenceCategory(
    id: 'fruits',
    label: LocalizedText(pt: 'Frutas', en: 'Fruits'),
    tokens: [
      'fruta',
      'frutas',
      'fruit',
      'fruits',
      'banana',
      'maçã',
      'maca',
      'apple',
      'pera',
      'pêra',
      'pear',
      'manga',
      'mango',
      'morango',
      'morangos',
      'berries',
      'berry',
      'uva',
      'uvas',
      'grape',
      'grapes',
    ],
  ),
  PreferenceCategory(
    id: 'dairy',
    label: LocalizedText(pt: 'Laticínios', en: 'Dairy'),
    tokens: [
      'lactose',
      'dairy',
      'leite',
      'milk',
      'queijo',
      'cheese',
      'iogurte',
      'yogurt',
      'quark',
      'lactose free',
    ],
  ),
  PreferenceCategory(
    id: 'fish',
    label: LocalizedText(pt: 'Peixe e marisco', en: 'Fish & seafood'),
    tokens: [
      'peixe',
      'fish',
      'salmão',
      'salmao',
      'tilapia',
      'tilápia',
      'marisco',
      'seafood',
    ],
  ),
  PreferenceCategory(
    id: 'white_meat',
    label: LocalizedText(pt: 'Carnes brancas', en: 'White meats'),
    tokens: [
      'frango',
      'chicken',
      'peru',
      'turkey',
      'carne branca',
      'white meat',
    ],
  ),
  PreferenceCategory(
    id: 'nuts',
    label: LocalizedText(pt: 'Frutos de casca rija', en: 'Nuts & peanuts'),
    tokens: [
      'amendoim',
      'peanut',
      'noz',
      'nozes',
      'nuts',
      'amêndoa',
      'amendoa',
      'almond',
      'avelã',
      'avela',
      'hazelnut',
    ],
  ),
  PreferenceCategory(
    id: 'greens',
    label: LocalizedText(pt: 'Verdes folhosos', en: 'Leafy greens'),
    tokens: [
      'espinafres',
      'spinach',
    ],
  ),
  PreferenceCategory(
    id: 'crunchy_veg',
    label: LocalizedText(pt: 'Legumes crocantes', en: 'Crunchy vegetables'),
    tokens: [
      'cenoura',
      'carrot',
      'pepino',
      'cucumber',
    ],
  ),
  PreferenceCategory(
    id: 'plant_protein',
    label: LocalizedText(pt: 'Proteínas vegetais', en: 'Plant proteins'),
    tokens: [
      'tofu',
    ],
  ),
  PreferenceCategory(
    id: 'seeds',
    label: LocalizedText(pt: 'Sementes e superalimentos', en: 'Seeds & superfoods'),
    tokens: [
      'chia',
    ],
  ),
  PreferenceCategory(
    id: 'whole_grains_special',
    label: LocalizedText(pt: 'Grãos integrais especiais', en: 'Special whole grains'),
    tokens: [
      'quinoa',
    ],
  ),
];


String normalizeText(String input) {
  var normalized = input.toLowerCase().trim();
  if (normalized.isEmpty) {
    return '';
  }
  const replacements = {
    'á': 'a',
    'à': 'a',
    'ã': 'a',
    'â': 'a',
    'ä': 'a',
    'é': 'e',
    'ê': 'e',
    'è': 'e',
    'ë': 'e',
    'í': 'i',
    'ï': 'i',
    'î': 'i',
    'ì': 'i',
    'ó': 'o',
    'õ': 'o',
    'ô': 'o',
    'ò': 'o',
    'ö': 'o',
    'ú': 'u',
    'ù': 'u',
    'û': 'u',
    'ü': 'u',
    'ç': 'c',
  };
  replacements.forEach((from, to) {
    normalized = normalized.replaceAll(from, to);
  });
  normalized = normalized.replaceAll(RegExp(r"[^a-z0-9\s]"), ' ');
  normalized = normalized.replaceAll(RegExp(r"\s+"), ' ').trim();
  return normalized;
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return LanguageBuilder(
      builder: (context, strings, controller) {
        Widget buildHero() {
          return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(32),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x1A2563EB),
                  blurRadius: 32,
                  offset: Offset(0, 22),
                ),
              ],
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(32),
              child: AspectRatio(
                aspectRatio: 4 / 3,
                child: Image.asset(
                  'flutter_01.png',
                  fit: BoxFit.cover,
                ),
              ),
            ),
          );
        }

        Widget featureChip(IconData icon, String label) {
          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF2563EB).withOpacity(0.08),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.check_circle_outline,
                    size: 18, color: Color(0xFF2563EB)),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                        color: const Color(0xFF23405B),
                      ),
                ),
              ],
            ),
          );
        }

        Widget buildCopy() {
          final theme = Theme.of(context);
          final features = [
            strings.welcomeFeatureAnalysis,
            strings.welcomeFeatureMeals,
            strings.welcomeFeatureGoals,
          ];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                strings.welcomeHeadline,
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF142D4C),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                strings.welcomeBody,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: const Color(0xFF54657A),
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 24),
              Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  for (final label in features)
                    featureChip(Icons.analytics_outlined, label),
                ],
              ),
              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const MetricsFormScreen(),
                    ),
                  );
                },
                icon: const Icon(Icons.arrow_forward),
                label: Text(strings.welcomeCta),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(18),
                  ),
                  textStyle: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                strings.welcomeDisclaimer,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: const Color(0xFF7A8A9B),
                ),
              ),
            ],
          );
        }

        return Scaffold(
          body: SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final isWide = constraints.maxWidth >= 820;
                if (isWide) {
                  return Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 1100),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 32,
                          vertical: 40,
                        ),
                        child: Column(
                          children: [
                            const Align(
                              alignment: Alignment.topRight,
                              child: LanguageMenuButton(),
                            ),
                            const SizedBox(height: 32),
                            Expanded(
                              child: Row(
                                children: [
                                  Expanded(child: buildCopy()),
                                  const SizedBox(width: 48),
                                  Expanded(
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 8),
                                      child: buildHero(),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }

                return SingleChildScrollView(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Align(
                        alignment: Alignment.centerRight,
                        child: LanguageMenuButton(),
                      ),
                      const SizedBox(height: 24),
                      buildHero(),
                      const SizedBox(height: 32),
                      buildCopy(),
                    ],
                  ),
                );
              },
            ),
          ),
        );
      },
    );
  }
}

enum WeeklyGoal { halfKilo, oneKilo }

extension WeeklyGoalDetails on WeeklyGoal {
  double get weeklyLossKg => this == WeeklyGoal.oneKilo ? 1.0 : 0.5;

  double get dailyCalorieDeficit => this == WeeklyGoal.oneKilo ? 1000.0 : 500.0;

  String get weeklyLossLabel => weeklyLossKg == 1.0 ? '1 kg' : '0.5 kg';
}

class MetricsFormScreen extends StatefulWidget {
  const MetricsFormScreen({super.key});

  @override
  State<MetricsFormScreen> createState() => _MetricsFormScreenState();
}

class _MetricsFormScreenState extends State<MetricsFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _heightController = TextEditingController();
  final _weightController = TextEditingController();
  WeeklyGoal? _goal = WeeklyGoal.halfKilo;

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _heightController.dispose();
    _weightController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final language = LanguageScope.of(context).language;

    final String name = _nameController.text.trim();
    final int age = int.parse(_ageController.text);
    final double heightCm =
        double.parse(_heightController.text.replaceAll(',', '.'));
    final double weightKg =
        double.parse(_weightController.text.replaceAll(',', '.'));
    final WeeklyGoal goal = _goal ?? WeeklyGoal.halfKilo;

    final planner = WeightPlanner(
      name: name,
      age: age,
      heightCm: heightCm,
      weightKg: weightKg,
      goal: goal,
    );

    final plan = planner.generatePlan(language: language);

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PreferenceSurveyScreen(
          planner: planner,
          basePlan: plan,
          initialLanguage: language,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LanguageBuilder(
      builder: (context, strings, controller) {
        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFF2F4858),
            elevation: 0,
            title: Text(strings.formTitle),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 16),
                  _InputSection(
                    title: strings.formPersonalInformation,
                    children: [
                      _buildTextField(
                        controller: _nameController,
                        label: strings.formNameLabel,
                        keyboardType: TextInputType.name,
                        validator: (value) =>
                            value == null || value.trim().isEmpty
                                ? strings.formNameError
                                : null,
                      ),
                      _buildTextField(
                        controller: _ageController,
                        label: strings.formAgeLabel,
                        keyboardType: TextInputType.number,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return strings.formAgeEmptyError;
                          }
                          final age = int.tryParse(value);
                          if (age == null || age < 16 || age > 90) {
                            return strings.formAgeRangeError;
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _InputSection(
                    title: strings.formBodyMeasurements,
                    children: [
                      _buildTextField(
                        controller: _heightController,
                        label: strings.formHeightLabel,
                        keyboardType:
                            const TextInputType.numberWithOptions(decimal: true),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return strings.formHeightEmptyError;
                          }
                          final height =
                              double.tryParse(value.replaceAll(',', '.'));
                          if (height == null || height < 120 || height > 220) {
                            return strings.formHeightRangeError;
                          }
                          return null;
                        },
                      ),
                      _buildTextField(
                        controller: _weightController,
                        label: strings.formWeightLabel,
                        keyboardType:
                            const TextInputType.numberWithOptions(decimal: true),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return strings.formWeightEmptyError;
                          }
                          final weight =
                              double.tryParse(value.replaceAll(',', '.'));
                          if (weight == null || weight < 40 || weight > 220) {
                            return strings.formWeightRangeError;
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  _InputSection(
                    title: strings.formWeeklyGoalLabel,
                    children: [
                      _GoalSelector(
                        goal: _goal ?? WeeklyGoal.halfKilo,
                        onChanged: (value) {
                          setState(() => _goal = value);
                        },
                        strings: strings,
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF4C89C6),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      onPressed: _submit,
                      child: Text(
                        strings.formSubmitButton,
                        style: const TextStyle(
                            fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required TextInputType keyboardType,
    required String? Function(String?) validator,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
        ),
      ),
      keyboardType: keyboardType,
      validator: validator,
    );
  }
}

class _InputSection extends StatelessWidget {
  const _InputSection({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
                color: const Color(0xFF2F4858),
              ),
        ),
        const SizedBox(height: 12),
        for (var i = 0; i < children.length; i++) ...[
          children[i],
          if (i != children.length - 1) const SizedBox(height: 16),
        ],
      ],
    );
  }
}

class _GoalSelector extends StatelessWidget {
  const _GoalSelector({
    required this.goal,
    required this.onChanged,
    required this.strings,
  });

  final WeeklyGoal goal;
  final ValueChanged<WeeklyGoal> onChanged;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _GoalTile(
          title: strings.goalHalfTitle,
          description: strings.goalHalfDescription,
          value: WeeklyGoal.halfKilo,
          groupValue: goal,
          onChanged: onChanged,
          accentColor: const Color(0xFF5ED2A0),
        ),
        const SizedBox(height: 12),
        _GoalTile(
          title: strings.goalOneTitle,
          description: strings.goalOneDescription,
          value: WeeklyGoal.oneKilo,
          groupValue: goal,
          onChanged: onChanged,
          accentColor: const Color(0xFF4C89C6),
        ),
      ],
    );
  }
}

class _GoalTile extends StatelessWidget {
  const _GoalTile({
    required this.title,
    required this.description,
    required this.value,
    required this.groupValue,
    required this.onChanged,
    required this.accentColor,
  });

  final String title;
  final String description;
  final WeeklyGoal value;
  final WeeklyGoal groupValue;
  final ValueChanged<WeeklyGoal> onChanged;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final isSelected = value == groupValue;
    return InkWell(
      onTap: () => onChanged(value),
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: isSelected ? accentColor.withOpacity(0.12) : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? accentColor
                : Colors.black.withOpacity(0.08),
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: accentColor.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isSelected ? Icons.check : Icons.flag,
                color: accentColor,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF2F4858),
                        ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    description,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: const Color(0xFF52606D),
                          height: 1.4,
                        ),
                  ),
                ],
              ),
            ),
            Radio<WeeklyGoal>(
              value: value,
              groupValue: groupValue,
              onChanged: (_) => onChanged(value),
              activeColor: accentColor,
            ),
          ],
        ),
      ),
    );
  }
}

enum PantryProfile { staples, fresh, plantBased }

enum ProteinStyle { poultry, seafood, vegetarian }

class PreferenceSurveyScreen extends StatefulWidget {
  const PreferenceSurveyScreen({
    super.key,
    required this.planner,
    required this.basePlan,
    required this.initialLanguage,
  });

  final WeightPlanner planner;
  final WeightPlan basePlan;
  final AppLanguage initialLanguage;

  @override
  State<PreferenceSurveyScreen> createState() => _PreferenceSurveyScreenState();
}

class _PreferenceSurveyScreenState extends State<PreferenceSurveyScreen> {
  PantryProfile _pantry = PantryProfile.fresh;
  ProteinStyle _protein = ProteinStyle.poultry;
  final Set<String> _selectedExtras = <String>{};
  late final TextEditingController _extraController;

  @override
  void initState() {
    super.initState();
    _extraController = TextEditingController();
  }

  @override
  void dispose() {
    _extraController.dispose();
    super.dispose();
  }

  void _toggleExtra(String id) {
    setState(() {
      if (_selectedExtras.contains(id)) {
        _selectedExtras.remove(id);
      } else {
        _selectedExtras.add(id);
      }
    });
  }

  Set<String> _categoriesFromAnswers() {
    final categories = <String>{..._selectedExtras};
    switch (_pantry) {
      case PantryProfile.staples:
        categories.addAll({'plant_protein', 'seeds', 'whole_grains_special'});
        break;
      case PantryProfile.fresh:
        break;
      case PantryProfile.plantBased:
        categories.addAll({'white_meat', 'fish', 'dairy'});
        break;
    }
    switch (_protein) {
      case ProteinStyle.poultry:
        categories.add('fish');
        break;
      case ProteinStyle.seafood:
        categories.add('white_meat');
        break;
      case ProteinStyle.vegetarian:
        categories.addAll({'white_meat', 'fish'});
        break;
    }
    return categories;
  }

  Map<String, String> _mapForCategories(
    Set<String> categories,
    AppLanguage language,
  ) {
    final map = <String, String>{};
    for (final categoryId in categories) {
      final category = _findPreferenceCategory(categoryId);
      if (category == null) continue;
      final label = category.labelFor(language);
      for (final token in category.tokens) {
        final normalized = normalizeText(token);
        if (normalized.isEmpty) continue;
        map.putIfAbsent(normalized, () => label);
      }
    }
    return map;
  }

  Map<String, String> _mapForFreeText(String input) {
    final tokens = input
        .split(RegExp(r'[;,\n]'))
        .map((token) => token.trim())
        .where((token) => token.isNotEmpty);
    final map = <String, String>{};
    for (final token in tokens) {
      final normalized = normalizeText(token);
      if (normalized.isEmpty) continue;
      map[normalized] = token;
    }
    return map;
  }

  void _submit(AppStrings strings, AppLanguage language) {
    final categories = _categoriesFromAnswers();
    final freeText = _extraController.text.trim();
    final preferences = _mapForCategories(categories, language);
    preferences.addAll(_mapForFreeText(freeText));
    final plan = language == widget.initialLanguage
        ? widget.basePlan
        : widget.planner.generatePlan(language: language);
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => PlanSummaryScreen(
          planner: widget.planner,
          initialPlan: plan,
          initialPreferences: preferences,
          initialCategories: categories,
          initialFreeText: freeText,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LanguageBuilder(
      builder: (context, strings, controller) {
        final language = controller.language;
        final theme = Theme.of(context);
        final surveyCategories = [
          'fruits',
          'dairy',
          'fish',
          'white_meat',
          'nuts',
          'greens',
          'crunchy_veg',
          'plant_protein',
          'seeds',
          'whole_grains_special',
        ];
        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFF2F4858),
            elevation: 0,
            title: Text(strings.surveyTitle),
            actions: const [
              Padding(
                padding: EdgeInsets.only(right: 12),
                child: LanguageMenuButton(compact: true),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  strings.surveySubtitle,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: const Color(0xFF52606D),
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                _QuestionCard(
                  title: strings.surveyPantryQuestion,
                  child: Column(
                    children: [
                      RadioListTile<PantryProfile>(
                        value: PantryProfile.staples,
                        groupValue: _pantry,
                        onChanged: (value) =>
                            setState(() => _pantry = value ?? PantryProfile.staples),
                        title: Text(strings.surveyPantryStaples),
                      ),
                      RadioListTile<PantryProfile>(
                        value: PantryProfile.fresh,
                        groupValue: _pantry,
                        onChanged: (value) =>
                            setState(() => _pantry = value ?? PantryProfile.fresh),
                        title: Text(strings.surveyPantryFresh),
                      ),
                      RadioListTile<PantryProfile>(
                        value: PantryProfile.plantBased,
                        groupValue: _pantry,
                        onChanged: (value) => setState(
                            () => _pantry = value ?? PantryProfile.plantBased),
                        title: Text(strings.surveyPantryPlant),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _QuestionCard(
                  title: strings.surveyProteinQuestion,
                  child: Column(
                    children: [
                      RadioListTile<ProteinStyle>(
                        value: ProteinStyle.poultry,
                        groupValue: _protein,
                        onChanged: (value) => setState(
                            () => _protein = value ?? ProteinStyle.poultry),
                        title: Text(strings.surveyProteinPoultry),
                      ),
                      RadioListTile<ProteinStyle>(
                        value: ProteinStyle.seafood,
                        groupValue: _protein,
                        onChanged: (value) => setState(
                            () => _protein = value ?? ProteinStyle.seafood),
                        title: Text(strings.surveyProteinFish),
                      ),
                      RadioListTile<ProteinStyle>(
                        value: ProteinStyle.vegetarian,
                        groupValue: _protein,
                        onChanged: (value) => setState(
                            () => _protein = value ?? ProteinStyle.vegetarian),
                        title: Text(strings.surveyProteinVegetarian),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                _QuestionCard(
                  title: strings.surveyExtrasQuestion,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.surveyExtrasHint,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: const Color(0xFF52606D),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final id in surveyCategories)
                            Builder(
                              builder: (context) {
                                final category = _findPreferenceCategory(id);
                                if (category == null) {
                                  return const SizedBox.shrink();
                                }
                                final selected = _selectedExtras.contains(id);
                                return FilterChip(
                                  label: Text(category.labelFor(language)),
                                  selected: selected,
                                  onSelected: (_) => _toggleExtra(id),
                                );
                              },
                            ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _extraController,
                        decoration: InputDecoration(
                          labelText: strings.surveyFreeTextLabel,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        minLines: 1,
                        maxLines: 3,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () => _submit(strings, language),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                    ),
                    child: Text(
                      strings.surveyContinueButton,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _QuestionCard extends StatelessWidget {
  const _QuestionCard({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 12,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: const Color(0xFF2F4858),
                ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}


class PlanSummaryScreen extends StatefulWidget {
  const PlanSummaryScreen({
    super.key,
    required this.planner,
    required this.initialPlan,
    this.initialPreferences = const {},
    this.initialCategories = const <String>{},
    this.initialFreeText = '',
  });

  final WeightPlanner planner;
  final WeightPlan initialPlan;
  final Map<String, String> initialPreferences;
  final Set<String> initialCategories;
  final String initialFreeText;

  @override
  State<PlanSummaryScreen> createState() => _PlanSummaryScreenState();
}

class _PlanSummaryScreenState extends State<PlanSummaryScreen> {
  late WeightPlan _basePlan;
  late WeightPlan _currentPlan;
  Map<String, String> _preferences = const {};
  Set<String> _matchedPreferences = const {};
  String _lastFeedback = '';
  Set<String> _lastCategories = <String>{};
  AppLanguage? _currentLanguage;

  @override
  void initState() {
    super.initState();
    _basePlan = widget.initialPlan;
    _currentPlan = widget.initialPlan;
    if (widget.initialPreferences.isNotEmpty ||
        widget.initialCategories.isNotEmpty ||
        widget.initialFreeText.isNotEmpty) {
      _preferences = Map<String, String>.from(widget.initialPreferences);
      _lastCategories = Set<String>.from(widget.initialCategories);
      _lastFeedback = widget.initialFreeText;
      final result = MealPreferenceAdapter.apply(
        basePlan: _basePlan.mealPlan,
        preferences: _preferences,
      );
      _currentPlan = _basePlan.copyWith(mealPlan: result.mealPlan);
      _matchedPreferences = result.matched;
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final controller = LanguageScope.of(context);
    if (_currentLanguage != controller.language) {
      _currentLanguage = controller.language;
      final plan = widget.planner.generatePlan(language: controller.language);
      final preferences = _buildPreferenceMap(
        _lastFeedback,
        _lastCategories,
        controller.language,
      );
      final result = MealPreferenceAdapter.apply(
        basePlan: plan.mealPlan,
        preferences: preferences,
      );
      setState(() {
        _basePlan = plan;
        _preferences = preferences;
        _currentPlan = plan.copyWith(mealPlan: result.mealPlan);
        _matchedPreferences = result.matched;
      });
    }
  }

  void _applyPreferences(Map<String, String> preferences,
      {bool showFeedback = false, Set<String>? categories}) {
    final basePlan = _basePlan;
    final result = MealPreferenceAdapter.apply(
      basePlan: basePlan.mealPlan,
      preferences: preferences,
    );
    setState(() {
      _preferences = preferences;
      _currentPlan = basePlan.copyWith(mealPlan: result.mealPlan);
      _matchedPreferences = result.matched;
      if (categories != null) {
        _lastCategories = Set<String>.from(categories);
      } else if (preferences.isEmpty) {
        _lastCategories = <String>{};
      }
    });

    if (showFeedback) {
      final strings = AppStrings(LanguageScope.of(context).language);
      final messenger = ScaffoldMessenger.of(context);
      final message = result.matched.isNotEmpty
          ? strings.aiSnackApplied(result.matched)
          : strings.aiSnackNoChanges;
      messenger.showSnackBar(SnackBar(content: Text(message)));
    }
  }

  Map<String, String> _parsePreferences(String input) {
    final tokens = input
        .split(RegExp(r'[;,\n\r]'))
        .map((token) => token.trim())
        .where((token) => token.isNotEmpty)
        .toList();

    final Map<String, String> map = {};
    for (final token in tokens) {
      final normalized = normalizeText(token);
      if (normalized.isEmpty) continue;
      map[normalized] = token;
    }
    return map;
  }

  Map<String, String> _buildPreferenceMap(
    String freeText,
    Set<String> categoryIds,
    AppLanguage language,
  ) {
    final parsed = _parsePreferences(freeText);
    final expanded = Map<String, String>.from(parsed);
    for (final categoryId in categoryIds) {
      final category = _findPreferenceCategory(categoryId);
      if (category == null) continue;
      final label = category.labelFor(language);
      for (final token in category.tokens) {
        final normalized = normalizeText(token);
        if (normalized.isEmpty) continue;
        expanded.putIfAbsent(normalized, () => label);
      }
    }
    return expanded;
  }

  Future<void> _openAiCustomization() async {
    final controller = LanguageScope.of(context);
    final strings = AppStrings(controller.language);
    final selection = await showModalBottomSheet<PreferenceSelection>(
      context: context,
      isScrollControlled: true,
      builder: (context) => _AiPreferencesSheet(
        initialValue: _lastFeedback,
        initialCategories: _lastCategories,
        strings: strings,
      ),
    );

    if (!mounted || selection == null) {
      return;
    }

    final expanded = _buildPreferenceMap(
      selection.freeText,
      selection.categoryIds,
      controller.language,
    );

    if (expanded.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(strings.aiInputValidation)));
      return;
    }

    _lastFeedback = selection.freeText.trim();
    _applyPreferences(expanded,
        showFeedback: true, categories: Set<String>.from(selection.categoryIds));
  }

  void _clearPreferences() {
    if (_preferences.isEmpty) {
      return;
    }
    _lastFeedback = '';
    _applyPreferences(const {}, categories: const <String>{});
    final strings = AppStrings(LanguageScope.of(context).language);
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(strings.aiSnackCleared)));
  }

  @override
  Widget build(BuildContext context) {
    return LanguageBuilder(
      builder: (context, strings, controller) {
        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.white,
            foregroundColor: const Color(0xFF2F4858),
            elevation: 0,
            title: Text(strings.planTitle),
            actions: const [
              Padding(
                padding: EdgeInsets.only(right: 12),
                child: LanguageMenuButton(compact: true),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _PlanHeader(plan: _currentPlan, strings: strings),
                const SizedBox(height: 24),
                _AiAdjustmentCard(
                  strings: strings,
                  hasPreferences: _preferences.isNotEmpty,
                  matchedPreferences: _matchedPreferences,
                  orderedPreferences: _preferences.values.toSet().toList(),
                  onCustomize: _openAiCustomization,
                  onClear: _preferences.isEmpty ? null : _clearPreferences,
                ),
                const SizedBox(height: 24),
                _MetricsHighlights(plan: _currentPlan, strings: strings),
                const SizedBox(height: 24),
                Text(
                  strings.planWeeklyMealsTitle,
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: const Color(0xFF2F4858),
                      ),
                ),
                const SizedBox(height: 16),
                ..._currentPlan.mealPlan
                    .map(
                      (day) => _MealDayCard(
                        day: day,
                        language: controller.language,
                      ),
                    )
                    .toList(),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _PlanHeader extends StatelessWidget {
  const _PlanHeader({required this.plan, required this.strings});

  final WeightPlan plan;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF5ED2A0), Color(0xFF58B4AE)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.planGreeting(plan.name),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            strings.planGuide(plan.weeklyGoal.weeklyLossLabel),
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricsHighlights extends StatelessWidget {
  const _MetricsHighlights({required this.plan, required this.strings});

  final WeightPlan plan;
  final AppStrings strings;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _HighlightCard(
            title: strings.planHighlightImc,
            value: plan.bmi.toStringAsFixed(1),
            description: plan.bmiStatus,
            color: const Color(0xFF4C89C6),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _HighlightCard(
            title: strings.planHighlightHealthyWeight,
            value: '${plan.healthyWeightMin.toStringAsFixed(1)} - ${plan.healthyWeightMax.toStringAsFixed(1)} kg',
            description: strings.planHighlightHealthyWeightDescription,
            color: const Color(0xFF5ED2A0),
          ),
        ),
      ],
    );
  }
}

class _HighlightCard extends StatelessWidget {
  const _HighlightCard({
    required this.title,
    required this.value,
    required this.description,
    required this.color,
  });

  final String title;
  final String value;
  final String description;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 18,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 14,
              color: color,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2F4858),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            description,
            style: const TextStyle(
              fontSize: 14,
              height: 1.4,
              color: Color(0xFF52606D),
            ),
          ),
        ],
      ),
    );
  }
}

class _MealDayCard extends StatelessWidget {
  const _MealDayCard({required this.day, required this.language});

  final MealPlanDay day;
  final AppLanguage language;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 14,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            day.dayLabel.resolve(language),
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2F4858),
            ),
          ),
          const SizedBox(height: 12),
          ...day.meals.map(
            (meal) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: const Color(0xFFEEF6FF),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.restaurant,
                      color: Color(0xFF4C89C6),
                      size: 20,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          meal.title.resolve(language),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF2F4858),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          meal.description.resolve(language),
                          style: const TextStyle(
                            fontSize: 14,
                            height: 1.5,
                            color: Color(0xFF52606D),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _AiAdjustmentCard extends StatelessWidget {
  const _AiAdjustmentCard({
    required this.strings,
    required this.hasPreferences,
    required this.matchedPreferences,
    required this.orderedPreferences,
    required this.onCustomize,
    this.onClear,
  });

  final AppStrings strings;
  final bool hasPreferences;
  final Set<String> matchedPreferences;
  final List<String> orderedPreferences;
  final VoidCallback onCustomize;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFFF0F9FF),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFB6E0FE)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: const Color(0xFF2563EB).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.auto_awesome,
                  color: Color(0xFF2563EB),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  strings.aiCardTitle,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1E3A8A),
                      ),
                ),
              ),
              if (hasPreferences && onClear != null)
                TextButton(
                  onPressed: onClear,
                  child: Text(strings.aiClearButton),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            strings.aiCardDescription,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: const Color(0xFF1F2937),
                  height: 1.45,
                ),
          ),
          if (matchedPreferences.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(
              strings.aiActivePreferencesLabel,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1E3A8A),
                  ),
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final preference in orderedPreferences)
                  if (matchedPreferences.contains(preference))
                    Chip(
                      label: Text(preference),
                      backgroundColor: const Color(0xFFE0F2FE),
                      labelStyle: const TextStyle(color: Color(0xFF1E3A8A)),
                    ),
              ],
            ),
          ],
          const SizedBox(height: 16),
          ElevatedButton.icon(
            onPressed: onCustomize,
            icon: const Icon(Icons.tune),
            label: Text(strings.aiCardButton),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2563EB),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
            ),
          ),
        ],
      ),
    );
  }
}

class _AiPreferencesSheet extends StatefulWidget {
  const _AiPreferencesSheet({
    required this.initialValue,
    required this.initialCategories,
    required this.strings,
  });

  final String initialValue;
  final Set<String> initialCategories;
  final AppStrings strings;

  @override
  State<_AiPreferencesSheet> createState() => _AiPreferencesSheetState();
}

class _AiPreferencesSheetState extends State<_AiPreferencesSheet> {
  late final TextEditingController _controller;
  late Set<String> _selectedCategoryIds;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue);
    _selectedCategoryIds = Set<String>.from(widget.initialCategories);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final language = LanguageScope.of(context).language;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 24,
              offset: const Offset(0, -6),
            ),
          ],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.strings.aiSheetTitle,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFF1E3A8A),
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              widget.strings.aiSheetSubtitle,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF566074),
                    height: 1.5,
                  ),
            ),
            const SizedBox(height: 16),
            Text(
              widget.strings.aiSheetCategoriesTitle,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1E3A8A),
                  ),
            ),
            const SizedBox(height: 6),
            Text(
              widget.strings.aiSheetCategoriesSubtitle,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: const Color(0xFF52606D),
                    height: 1.4,
                  ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final category in _preferenceCategories)
                  FilterChip(
                    label: Text(category.labelFor(language)),
                    selected: _selectedCategoryIds.contains(category.id),
                    onSelected: (selected) {
                      setState(() {
                        if (selected) {
                          _selectedCategoryIds.add(category.id);
                        } else {
                          _selectedCategoryIds.remove(category.id);
                        }
                      });
                    },
                  ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _controller,
              autofocus: true,
              maxLines: 4,
              decoration: InputDecoration(
                hintText: widget.strings.aiSheetHint,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              textInputAction: TextInputAction.done,
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(widget.strings.aiCancelButton),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pop(
                      context,
                      PreferenceSelection(
                        freeText: _controller.text.trim(),
                        categoryIds: Set<String>.from(_selectedCategoryIds),
                      ),
                    ),
                    child: Text(widget.strings.aiApplyButton),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class WeightPlanner {
  WeightPlanner({
    required this.name,
    required this.age,
    required this.heightCm,
    required this.weightKg,
    required this.goal,
  });

  final String name;
  final int age;
  final double heightCm;
  final double weightKg;
  final WeeklyGoal goal;

  WeightPlan generatePlan({required AppLanguage language}) {
    final strings = AppStrings(language);
    final bmi = _calculateBmi(weightKg, heightCm);
    final heightM = heightCm / 100;
    final heightSquared = heightM * heightM;
    final healthyWeightMin = 18.5 * heightSquared;
    final healthyWeightMax = 24.9 * heightSquared;
    final healthyWeight = (healthyWeightMin + healthyWeightMax) / 2;
    final weightToLose =
        (weightKg - healthyWeight).clamp(0, weightKg).toDouble();
    final bmiStatus = _classifyBmi(bmi, strings);

    final maintenanceCalories =
        _estimateMaintenanceCalories(weightKg, heightCm, age);
    final double deficit = goal.dailyCalorieDeficit;
    final double rawTarget = maintenanceCalories - deficit;
    final double maxCalories =
        (maintenanceCalories - 200).clamp(0, maintenanceCalories).toDouble();
    final double minCalories = maxCalories < 1200.0 ? maxCalories : 1200.0;
    final double clampUpper =
        maxCalories > minCalories ? maxCalories : minCalories;
    final targetCalories = rawTarget.clamp(minCalories, clampUpper).toDouble();

    final mealPlan =
        MealPlanGenerator(targetCalories: targetCalories).generateWeeklyPlan();

    return WeightPlan(
      name: name,
      weeklyGoal: goal,
      bmi: bmi,
      bmiStatus: bmiStatus,
      healthyWeight: healthyWeight,
      healthyWeightMin: healthyWeightMin,
      healthyWeightMax: healthyWeightMax,
      weightToLose: weightToLose,
      maintenanceCalories: maintenanceCalories,
      targetCalories: targetCalories,
      mealPlan: mealPlan,
    );
  }

  double _calculateBmi(double weightKg, double heightCm) {
    final heightM = heightCm / 100;
    return weightKg / (heightM * heightM);
  }

  String _classifyBmi(double bmi, AppStrings strings) {
    if (bmi < 18.5) return strings.bmiUnderweight;
    if (bmi < 25) return strings.bmiHealthy;
    if (bmi < 30) return strings.bmiOverweight;
    return strings.bmiObese;
  }

  double _estimateMaintenanceCalories(
      double weightKg, double heightCm, int age) {
    final bmr = 10 * weightKg + 6.25 * heightCm - 5 * age + 5;
    const activityFactor = 1.375;
    return bmr * activityFactor;
  }
}

class WeightPlan {
  WeightPlan({
    required this.name,
    required this.weeklyGoal,
    required this.bmi,
    required this.bmiStatus,
    required this.healthyWeight,
    required this.healthyWeightMin,
    required this.healthyWeightMax,
    required this.weightToLose,
    required this.maintenanceCalories,
    required this.targetCalories,
    required this.mealPlan,
  });

  final String name;
  final WeeklyGoal weeklyGoal;
  final double bmi;
  final String bmiStatus;
  final double healthyWeight;
  final double healthyWeightMin;
  final double healthyWeightMax;
  final double weightToLose;
  final double maintenanceCalories;
  final double targetCalories;
  final List<MealPlanDay> mealPlan;

  WeightPlan copyWith({List<MealPlanDay>? mealPlan}) => WeightPlan(
        name: name,
        weeklyGoal: weeklyGoal,
        bmi: bmi,
        bmiStatus: bmiStatus,
        healthyWeight: healthyWeight,
        healthyWeightMin: healthyWeightMin,
        healthyWeightMax: healthyWeightMax,
        weightToLose: weightToLose,
        maintenanceCalories: maintenanceCalories,
        targetCalories: targetCalories,
        mealPlan: mealPlan ?? this.mealPlan,
      );
}

enum MealTime { breakfast, snack, lunch, afternoonSnack, dinner }

class MealPlanGenerator {
  MealPlanGenerator({required this.targetCalories});

  final double targetCalories;

  List<MealPlanDay> generateWeeklyPlan() {
    const days = [
      LocalizedText(pt: 'Segunda-feira', en: 'Monday'),
      LocalizedText(pt: 'Terça-feira', en: 'Tuesday'),
      LocalizedText(pt: 'Quarta-feira', en: 'Wednesday'),
      LocalizedText(pt: 'Quinta-feira', en: 'Thursday'),
      LocalizedText(pt: 'Sexta-feira', en: 'Friday'),
      LocalizedText(pt: 'Sábado', en: 'Saturday'),
      LocalizedText(pt: 'Domingo', en: 'Sunday'),
    ];

    final calories = targetCalories.round();
    final breakfastCalories = (calories * 0.25).round();
    final lunchCalories = (calories * 0.35).round();
    final dinnerCalories = (calories * 0.25).round();
    final snacksCalories =
        calories - breakfastCalories - lunchCalories - dinnerCalories;
    final snackCaloriesEach = (snacksCalories / 2).round();

    List<Meal> templateOne() => [
          Meal(
            type: MealTime.breakfast,
            title: LocalizedText(
              pt: 'Pequeno-almoço ~${breakfastCalories} kcal',
              en: 'Breakfast ~${breakfastCalories} kcal',
            ),
            description: const LocalizedText(
              pt:
                  'Iogurte grego natural com granola integral, frutos vermelhos frescos e sementes de chia.',
              en:
                  'Plain Greek yogurt with whole-grain granola, fresh berries and chia seeds.',
            ),
          ),
          Meal(
            type: MealTime.snack,
            title: LocalizedText(
              pt: 'Snack ~${snackCaloriesEach} kcal',
              en: 'Snack ~${snackCaloriesEach} kcal',
            ),
            description: const LocalizedText(
              pt:
                  'Maçã com manteiga de amendoim natural e chá sem açúcar.',
              en: 'Apple with natural peanut butter and unsweetened tea.',
            ),
          ),
          Meal(
            type: MealTime.lunch,
            title: LocalizedText(
              pt: 'Almoço ~${lunchCalories} kcal',
              en: 'Lunch ~${lunchCalories} kcal',
            ),
            description: const LocalizedText(
              pt:
                  'Salada de quinoa com peito de frango grelhado, abacate, rúcula e tomate cherry.',
              en:
                  'Quinoa salad with grilled chicken breast, avocado, rocket and cherry tomatoes.',
            ),
          ),
          Meal(
            type: MealTime.afternoonSnack,
            title: LocalizedText(
              pt: 'Lanche ~${snackCaloriesEach} kcal',
              en: 'Afternoon snack ~${snackCaloriesEach} kcal',
            ),
            description: const LocalizedText(
              pt:
                  'Batido de proteína com espinafres, banana e bebida vegetal sem açúcar.',
              en:
                  'Protein smoothie with spinach, banana and unsweetened plant-based milk.',
            ),
          ),
          Meal(
            type: MealTime.dinner,
            title: LocalizedText(
              pt: 'Jantar ~${dinnerCalories} kcal',
              en: 'Dinner ~${dinnerCalories} kcal',
            ),
            description: const LocalizedText(
              pt:
                  'Salmão assado com legumes salteados e puré de couve-flor.',
              en:
                  'Baked salmon with sautéed vegetables and cauliflower mash.',
            ),
          ),
        ];

    List<Meal> templateTwo() => [
          Meal(
            type: MealTime.breakfast,
            title: LocalizedText(
              pt: 'Pequeno-almoço ~${breakfastCalories} kcal',
              en: 'Breakfast ~${breakfastCalories} kcal',
            ),
            description: const LocalizedText(
              pt:
                  'Overnight oats com leite magro, sementes de linhaça, morangos e noz.',
              en:
                  'Overnight oats with skimmed milk, flax seeds, strawberries and walnuts.',
            ),
          ),
          Meal(
            type: MealTime.snack,
            title: LocalizedText(
              pt: 'Snack ~${snackCaloriesEach} kcal',
              en: 'Snack ~${snackCaloriesEach} kcal',
            ),
            description: const LocalizedText(
              pt: 'Palitos de cenoura e pepino com húmus.',
              en: 'Carrot and cucumber sticks with hummus.',
            ),
          ),
          Meal(
            type: MealTime.lunch,
            title: LocalizedText(
              pt: 'Almoço ~${lunchCalories} kcal',
              en: 'Lunch ~${lunchCalories} kcal',
            ),
            description: const LocalizedText(
              pt:
                  'Wrap integral com peru, queijo fresco, espinafres e tomate.',
              en:
                  'Whole-wheat wrap with turkey, fresh cheese, spinach and tomato.',
            ),
          ),
          Meal(
            type: MealTime.afternoonSnack,
            title: LocalizedText(
              pt: 'Lanche ~${snackCaloriesEach} kcal',
              en: 'Afternoon snack ~${snackCaloriesEach} kcal',
            ),
            description: const LocalizedText(
              pt: 'Pudim de chia com manga e coco ralado sem açúcar.',
              en: 'Chia pudding with mango and unsweetened shredded coconut.',
            ),
          ),
          Meal(
            type: MealTime.dinner,
            title: LocalizedText(
              pt: 'Jantar ~${dinnerCalories} kcal',
              en: 'Dinner ~${dinnerCalories} kcal',
            ),
            description: const LocalizedText(
              pt:
                  'Tilápia grelhada com arroz integral e salada de feijão verde.',
              en:
                  'Grilled tilapia with brown rice and green bean salad.',
            ),
          ),
        ];

    List<Meal> templateThree() => [
          Meal(
            type: MealTime.breakfast,
            title: LocalizedText(
              pt: 'Pequeno-almoço ~${breakfastCalories} kcal',
              en: 'Breakfast ~${breakfastCalories} kcal',
            ),
            description: const LocalizedText(
              pt:
                  'Omelete de claras com espinafres, cogumelos e pão integral.',
              en:
                  'Egg-white omelette with spinach, mushrooms and whole-grain bread.',
            ),
          ),
          Meal(
            type: MealTime.snack,
            title: LocalizedText(
              pt: 'Snack ~${snackCaloriesEach} kcal',
              en: 'Snack ~${snackCaloriesEach} kcal',
            ),
            description: const LocalizedText(
              pt: 'Iogurte natural com frutos secos e mel.',
              en: 'Natural yogurt with nuts and honey.',
            ),
          ),
          Meal(
            type: MealTime.lunch,
            title: LocalizedText(
              pt: 'Almoço ~${lunchCalories} kcal',
              en: 'Lunch ~${lunchCalories} kcal',
            ),
            description: const LocalizedText(
              pt:
                  'Tigela buda com tofu, batata-doce assada, couve roxa e molho tahini.',
              en:
                  'Buddha bowl with tofu, roasted sweet potato, red cabbage and tahini dressing.',
            ),
          ),
          Meal(
            type: MealTime.afternoonSnack,
            title: LocalizedText(
              pt: 'Lanche ~${snackCaloriesEach} kcal',
              en: 'Afternoon snack ~${snackCaloriesEach} kcal',
            ),
            description: const LocalizedText(
              pt: 'Pêra com queijo quark magro e canela.',
              en: 'Pear with low-fat quark cheese and cinnamon.',
            ),
          ),
          Meal(
            type: MealTime.dinner,
            title: LocalizedText(
              pt: 'Jantar ~${dinnerCalories} kcal',
              en: 'Dinner ~${dinnerCalories} kcal',
            ),
            description: const LocalizedText(
              pt:
                  'Peito de peru assado com couscous integral e salada mediterrânica.',
              en:
                  'Roasted turkey breast with whole-grain couscous and Mediterranean salad.',
            ),
          ),
        ];

    final templates = [templateOne, templateTwo, templateThree];

    return List.generate(days.length, (index) {
      final meals = templates[index % templates.length]();
      return MealPlanDay(dayLabel: days[index], meals: meals);
    });
  }
}

class MealPlanDay {
  MealPlanDay({required this.dayLabel, required this.meals});

  final LocalizedText dayLabel;
  final List<Meal> meals;

  MealPlanDay copyWith({LocalizedText? dayLabel, List<Meal>? meals}) =>
      MealPlanDay(
        dayLabel: dayLabel ?? this.dayLabel,
        meals: meals ?? this.meals,
      );
}

class Meal {
  Meal({required this.title, required this.description, required this.type});

  final LocalizedText title;
  final LocalizedText description;
  final MealTime type;

  Meal copyWith({LocalizedText? title, LocalizedText? description}) => Meal(
        title: title ?? this.title,
        description: description ?? this.description,
        type: type,
      );
}

class MealPreferenceResult {
  const MealPreferenceResult({required this.mealPlan, required this.matched});

  final List<MealPlanDay> mealPlan;
  final Set<String> matched;

  bool get applied => matched.isNotEmpty;
}

class MealSwap {
  const MealSwap({
    required this.triggers,
    required this.mealTimes,
    required this.matchingKeywords,
    required this.replacementPt,
    required this.replacementEn,
  });

  final List<String> triggers;
  final Set<MealTime> mealTimes;
  final List<String> matchingKeywords;
  final String replacementPt;
  final String replacementEn;

  bool matchesMeal(Meal meal) {
    final descriptionPt = normalizeText(meal.description.pt);
    final descriptionEn = normalizeText(meal.description.en);
    return matchingKeywords.any(
      (keyword) =>
          descriptionPt.contains(keyword) || descriptionEn.contains(keyword),
    );
  }
}

class MealPreferenceAdapter {
  static MealPreferenceResult apply({
    required List<MealPlanDay> basePlan,
    required Map<String, String> preferences,
  }) {
    if (preferences.isEmpty) {
      return MealPreferenceResult(mealPlan: basePlan, matched: const {});
    }

    final entries = preferences.entries.toList();
    final List<MealPlanDay> updatedDays = [];
    final matched = <String>{};
    var changed = false;

    for (final day in basePlan) {
      final List<Meal> updatedMeals = [];
      for (final meal in day.meals) {
        Meal? replacement;
        for (final entry in entries) {
          final swap = _findSwap(entry.key);
          if (swap == null) continue;
          if (!swap.mealTimes.contains(meal.type)) continue;
          if (!swap.matchesMeal(meal)) continue;

          replacement = meal.copyWith(
            description: LocalizedText(
              pt: '${swap.replacementPt} (ajustado para evitar ${entry.value}).',
              en: '${swap.replacementEn} (adjusted to avoid ${entry.value}).',
            ),
          );
          matched.add(entry.value);
          changed = true;
          break;
        }
        updatedMeals.add(replacement ?? meal);
      }
      updatedDays.add(day.copyWith(meals: updatedMeals));
    }

    return MealPreferenceResult(
      mealPlan: changed ? updatedDays : basePlan,
      matched: matched,
    );
  }

  static MealSwap? _findSwap(String normalizedPreference) {
    for (final swap in _swaps) {
      if (swap.triggers.contains(normalizedPreference)) {
        return swap;
      }
    }
    return null;
  }

  static final List<MealSwap> _swaps = [
    MealSwap(
      triggers: [
        'frango',
        'chicken',
        'peru',
        'turkey',
        'carne branca',
        'white meat',
      ],
      mealTimes: {MealTime.lunch, MealTime.dinner},
      matchingKeywords: ['frango', 'chicken', 'peru', 'turkey'],
      replacementPt:
          'Salada mediterrânica de grão-de-bico com legumes grelhados e molho de limão.',
      replacementEn:
          'Mediterranean chickpea salad with grilled vegetables and lemon dressing.',
    ),
    MealSwap(
      triggers: [
        'peixe',
        'fish',
        'salmão',
        'salmao',
        'tilapia',
        'tilápia',
        'marisco',
        'seafood',
      ],
      mealTimes: {MealTime.dinner},
      matchingKeywords: ['salm', 'peixe', 'fish', 'tilapia', 'seafood'],
      replacementPt:
          'Tacos de feijão preto com milho grelhado e guacamole fresco.',
      replacementEn:
          'Black bean tacos with grilled corn and fresh guacamole.',
    ),
    MealSwap(
      triggers: [
        'lactose',
        'dairy',
        'leite',
        'milk',
        'queijo',
        'cheese',
        'iogurte',
        'yogurt',
        'quark',
        'lactose free',
      ],
      mealTimes: {
        MealTime.breakfast,
        MealTime.snack,
        MealTime.afternoonSnack,
      },
      matchingKeywords: [
        'iogurte',
        'yogurt',
        'leite',
        'milk',
        'queijo',
        'cheese',
        'quark',
        'lactose',
        'dairy',
      ],
      replacementPt:
          'Tigela de aveia com bebida vegetal quente, sementes de abóbora e frutos vermelhos.',
      replacementEn:
          'Warm oats with plant-based milk, pumpkin seeds and berries.',
    ),
    MealSwap(
      triggers: [
        'banana',
        'bananas',
        'fruta',
        'frutas',
        'fruit',
        'fruits',
        'maçã',
        'maca',
        'apple',
        'pera',
        'pêra',
        'pear',
        'manga',
        'mango',
        'morango',
        'morangos',
        'berries',
        'berry',
        'uva',
        'uvas',
        'grape',
        'grapes',
      ],
      mealTimes: {
        MealTime.breakfast,
        MealTime.snack,
        MealTime.afternoonSnack,
      },
      matchingKeywords: [
        'banana',
        'fruta',
        'frutas',
        'fruit',
        'fruits',
        'maçã',
        'maca',
        'apple',
        'pera',
        'pêra',
        'pear',
        'manga',
        'mango',
        'morango',
        'morangos',
        'berries',
        'berry',
        'uva',
        'uvas',
        'grape',
        'grapes',
      ],
      replacementPt:
          'Torrada integral com húmus de grão-de-bico e legumes crocantes.',
      replacementEn:
          'Whole-grain toast with chickpea hummus and crisp vegetables.',
    ),
    MealSwap(
      triggers: ['quinoa'],
      mealTimes: {MealTime.lunch, MealTime.dinner},
      matchingKeywords: ['quinoa'],
      replacementPt:
          'Salada de bulgur integral com grão-de-bico, pepino e ervas frescas.',
      replacementEn:
          'Whole-grain bulgur salad with chickpeas, cucumber and fresh herbs.',
    ),
    MealSwap(
      triggers: ['tofu'],
      mealTimes: {MealTime.lunch, MealTime.dinner},
      matchingKeywords: ['tofu'],
      replacementPt:
          'Estufado de grão-de-bico com legumes mediterrânicos e molho de tomate leve.',
      replacementEn:
          'Chickpea stew with Mediterranean vegetables and light tomato sauce.',
    ),
    MealSwap(
      triggers: ['chia'],
      mealTimes: {
        MealTime.breakfast,
        MealTime.snack,
        MealTime.afternoonSnack,
      },
      matchingKeywords: ['chia'],
      replacementPt:
          'Granola crocante com bebida vegetal e frutos secos tostados.',
      replacementEn:
          'Crunchy granola with plant-based milk and toasted dried fruit.',
    ),
    MealSwap(
      triggers: [
        'amendoim',
        'peanut',
        'noz',
        'nozes',
        'nuts',
        'amêndoa',
        'amendoa',
        'almond',
        'avelã',
        'avela',
        'hazelnut',
      ],
      mealTimes: {MealTime.breakfast, MealTime.snack},
      matchingKeywords: [
        'amendoim',
        'peanut',
        'noz',
        'nozes',
        'nuts',
        'amendoa',
        'almond',
        'avela',
        'hazelnut',
      ],
      replacementPt:
          'Bolachas de arroz integral com geleia de frutos vermelhos sem açúcar.',
      replacementEn:
          'Brown rice cakes with sugar-free berry jam.',
    ),
    MealSwap(
      triggers: ['espinafres', 'spinach'],
      mealTimes: {MealTime.afternoonSnack, MealTime.lunch},
      matchingKeywords: ['espinafre', 'spinach', 'espinafres'],
      replacementPt:
          'Salada de alface romana com edamame, tomate e vinagrete de sésamo.',
      replacementEn:
          'Romaine salad with edamame, tomato and sesame vinaigrette.',
    ),
    MealSwap(
      triggers: ['cenoura', 'carrot', 'pepino', 'cucumber'],
      mealTimes: {MealTime.snack},
      matchingKeywords: ['cenoura', 'carrot', 'pepino', 'cucumber'],
      replacementPt:
          'Palitos de pimento e aipo com guacamole leve de ervas.',
      replacementEn:
          'Bell pepper and celery sticks with light herb guacamole.',
    ),
  ];
}
