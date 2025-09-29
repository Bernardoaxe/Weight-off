import 'package:flutter/material.dart';

void main() {
  runApp(const WeightOffApp());
}

class WeightOffApp extends StatelessWidget {
  const WeightOffApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Weight Off',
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
    );
  }
}

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF5ED2A0), Color(0xFF58B4AE), Color(0xFF4C89C6)],
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Weight Off',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Bem-vindo! Vamos construir juntos um plano saudável de perda de peso personalizado para ti.',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 18,
                    height: 1.4,
                  ),
                ),
                const Spacer(),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Pronto para começar?',
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2F4858),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Introduz alguns dados e criaremos um plano alinhado com o teu objetivo semanal.',
                        style: TextStyle(
                          color: Colors.grey.shade700,
                          height: 1.5,
                        ),
                      ),
                      const SizedBox(height: 24),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF4C89C6),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 16),
                          ),
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const MetricsFormScreen(),
                              ),
                            );
                          },
                          child: const Text(
                            'Criar plano',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

enum WeeklyGoal {
  halfKilo,
  oneKilo,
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

    final String name = _nameController.text.trim();
    final int age = int.parse(_ageController.text);
    final double heightCm = double.parse(_heightController.text.replaceAll(',', '.'));
    final double weightKg = double.parse(_weightController.text.replaceAll(',', '.'));
    final WeeklyGoal goal = _goal ?? WeeklyGoal.halfKilo;

    final planner = WeightPlanner(
      name: name,
      age: age,
      heightCm: heightCm,
      weightKg: weightKg,
      goal: goal,
    );

    final plan = planner.generatePlan();

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PlanSummaryScreen(plan: plan),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF2F4858),
        elevation: 0,
        title: const Text('Os teus dados'),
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
                title: 'Informações pessoais',
                children: [
                  _buildTextField(
                    controller: _nameController,
                    label: 'Nome',
                    keyboardType: TextInputType.name,
                    validator: (value) => value == null || value.trim().isEmpty
                        ? 'Por favor, escreve o teu nome'
                        : null,
                  ),
                  _buildTextField(
                    controller: _ageController,
                    label: 'Idade',
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Indica a tua idade';
                      final age = int.tryParse(value);
                      if (age == null || age < 16 || age > 90) {
                        return 'Insere uma idade entre 16 e 90 anos';
                      }
                      return null;
                    },
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _InputSection(
                title: 'Medidas corporais',
                children: [
                  _buildTextField(
                    controller: _heightController,
                    label: 'Altura (cm)',
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Indica a tua altura';
                      final height = double.tryParse(value.replaceAll(',', '.'));
                      if (height == null || height < 120 || height > 220) {
                        return 'Insere uma altura entre 120 e 220 cm';
                      }
                      return null;
                    },
                  ),
                  _buildTextField(
                    controller: _weightController,
                    label: 'Peso atual (kg)',
                    keyboardType: const TextInputType.numberWithOptions(decimal: true),
                    validator: (value) {
                      if (value == null || value.isEmpty) return 'Indica o teu peso';
                      final weight = double.tryParse(value.replaceAll(',', '.'));
                      if (weight == null || weight < 40 || weight > 220) {
                        return 'Insere um peso entre 40 e 220 kg';
                      }
                      return null;
                    },
                  ),
                ],
              ),
              const SizedBox(height: 24),
              _InputSection(
                title: 'Objetivo semanal',
                children: [
                  _GoalSelector(
                    goal: _goal ?? WeeklyGoal.halfKilo,
                    onChanged: (value) {
                      setState(() => _goal = value);
                    },
                  ),
                ],
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF4C89C6),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                  onPressed: _submit,
                  child: const Text(
                    'Ver plano personalizado',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    String? Function(String?)? validator,
    TextInputType? keyboardType,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: controller,
        validator: validator,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          filled: true,
          fillColor: Colors.white,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }
}

class _InputSection extends StatelessWidget {
  const _InputSection({
    required this.title,
    required this.children,
  });

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF2F4858),
            ),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }
}

class _GoalSelector extends StatelessWidget {
  const _GoalSelector({
    required this.goal,
    required this.onChanged,
  });

  final WeeklyGoal goal;
  final ValueChanged<WeeklyGoal> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _GoalTile(
          title: 'Perder 0.5 kg/semana',
          description: 'Defice moderado, sustentável e mais fácil de manter.',
          value: WeeklyGoal.halfKilo,
          groupValue: goal,
          onChanged: onChanged,
          accentColor: const Color(0xFF5ED2A0),
        ),
        const SizedBox(height: 12),
        _GoalTile(
          title: 'Perder 1 kg/semana',
          description: 'Defice mais agressivo para resultados rápidos.',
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
            color: isSelected ? accentColor : const Color(0xFFE0E4E8),
            width: 2,
          ),
        ),
        child: Row(
          children: [
            Container(
              height: 22,
              width: 22,
              decoration: BoxDecoration(
                color: isSelected ? accentColor : Colors.transparent,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: accentColor, width: 2),
              ),
              child: isSelected
                  ? const Icon(Icons.check, color: Colors.white, size: 16)
                  : null,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2F4858),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: TextStyle(
                      fontSize: 14,
                      height: 1.4,
                      color: Colors.grey.shade700,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class PlanSummaryScreen extends StatelessWidget {
  const PlanSummaryScreen({super.key, required this.plan});

  final WeightPlan plan;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF2F4858),
        elevation: 0,
        title: const Text('O teu plano'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _PlanHeader(plan: plan),
            const SizedBox(height: 24),
            _MetricsHighlights(plan: plan),
            const SizedBox(height: 24),
            Text(
              'Plano alimentar da semana',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: const Color(0xFF2F4858),
                  ),
            ),
            const SizedBox(height: 16),
            ...plan.mealPlan.map((day) => _MealDayCard(day: day)),
          ],
        ),
      ),
    );
  }
}

class _PlanHeader extends StatelessWidget {
  const _PlanHeader({required this.plan});

  final WeightPlan plan;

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
            'Olá, ${plan.name}! 👋',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Este é o teu guia para perder ${plan.weeklyGoal == WeeklyGoal.oneKilo ? '1 kg' : '0.5 kg'} por semana.',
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
  const _MetricsHighlights({required this.plan});

  final WeightPlan plan;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _HighlightCard(
            title: 'IMC',
            value: plan.bmi.toStringAsFixed(1),
            description: plan.bmiStatus,
            color: const Color(0xFF4C89C6),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _HighlightCard(
            title: 'Peso saudável',
            value: '${plan.healthyWeight.toStringAsFixed(1)} kg',
            description: 'Peso alvo recomendado',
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
            style: TextStyle(
              fontSize: 14,
              height: 1.4,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }
}

class _MealDayCard extends StatelessWidget {
  const _MealDayCard({required this.day});

  final MealPlanDay day;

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
            day.dayLabel,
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
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          meal.title,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF2F4858),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          meal.description,
                          style: TextStyle(
                            fontSize: 14,
                            height: 1.4,
                            color: Colors.grey.shade600,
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

  WeightPlan generatePlan() {
    final bmi = _calculateBmi(weightKg, heightCm);
    final healthyWeight = _calculateHealthyWeight(heightCm);
    final weightToLose = (weightKg - healthyWeight).clamp(0, weightKg).toDouble();
    final bmiStatus = _classifyBmi(bmi);

    final maintenanceCalories = _estimateMaintenanceCalories(weightKg, heightCm, age);
    final double deficit = goal == WeeklyGoal.oneKilo ? 1000.0 : 500.0;
    final double rawTarget = maintenanceCalories - deficit;
    final double maxCalories = (maintenanceCalories - 200).clamp(0, maintenanceCalories).toDouble();
    final double minCalories = maxCalories < 1200.0 ? maxCalories : 1200.0;
    final double clampUpper = maxCalories > minCalories ? maxCalories : minCalories;
    final targetCalories = rawTarget.clamp(minCalories, clampUpper).toDouble();

    final mealPlan = MealPlanGenerator(targetCalories: targetCalories).generateWeeklyPlan();

    return WeightPlan(
      name: name,
      weeklyGoal: goal,
      bmi: bmi,
      bmiStatus: bmiStatus,
      healthyWeight: healthyWeight,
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

  double _calculateHealthyWeight(double heightCm) {
    final heightM = heightCm / 100;
    const targetBmi = 22.0;
    return targetBmi * heightM * heightM;
  }

  String _classifyBmi(double bmi) {
    if (bmi < 18.5) return 'Abaixo do peso';
    if (bmi < 25) return 'Peso saudável';
    if (bmi < 30) return 'Sobrepeso';
    return 'Obesidade';
  }

  double _estimateMaintenanceCalories(double weightKg, double heightCm, int age) {
    // Fórmula Mifflin-St Jeor considerando atividade leve.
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
  final double weightToLose;
  final double maintenanceCalories;
  final double targetCalories;
  final List<MealPlanDay> mealPlan;
}

class MealPlanGenerator {
  MealPlanGenerator({required this.targetCalories});

  final double targetCalories;

  List<MealPlanDay> generateWeeklyPlan() {
    final days = [
      'Segunda-feira',
      'Terça-feira',
      'Quarta-feira',
      'Quinta-feira',
      'Sexta-feira',
      'Sábado',
      'Domingo',
    ];

    final templates = _balancedTemplates();

    return List.generate(days.length, (index) {
      final template = templates[index % templates.length];
      return MealPlanDay(dayLabel: days[index], meals: template);
    });
  }

  List<List<Meal>> _balancedTemplates() {
    final calories = targetCalories.round();
    final breakfastCalories = (calories * 0.25).round();
    final lunchCalories = (calories * 0.35).round();
    final dinnerCalories = (calories * 0.25).round();
    final snacksCalories = calories - breakfastCalories - lunchCalories - dinnerCalories;

    return [
      [
        Meal(
          title: 'Pequeno-almoço ~${breakfastCalories} kcal',
          description:
              'Iogurte grego natural com granola integral, frutos vermelhos frescos e sementes de chia.',
        ),
        Meal(
          title: 'Snack ~${(snacksCalories / 2).round()} kcal',
          description: 'Maçã com manteiga de amendoim natural e chá sem açúcar.',
        ),
        Meal(
          title: 'Almoço ~${lunchCalories} kcal',
          description: 'Salada de quinoa com peito de frango grelhado, abacate, rúcula e tomate cherry.',
        ),
        Meal(
          title: 'Lanche ~${(snacksCalories / 2).round()} kcal',
          description: 'Batido de proteína com espinafres, banana e bebida vegetal sem açúcar.',
        ),
        Meal(
          title: 'Jantar ~${dinnerCalories} kcal',
          description: 'Salmão assado com legumes salteados e puré de couve-flor.',
        ),
      ],
      [
        Meal(
          title: 'Pequeno-almoço ~${breakfastCalories} kcal',
          description: 'Overnight oats com leite magro, sementes de linhaça, morangos e noz.',
        ),
        Meal(
          title: 'Snack ~${(snacksCalories / 2).round()} kcal',
          description: 'Palitos de cenoura e pepino com húmus.',
        ),
        Meal(
          title: 'Almoço ~${lunchCalories} kcal',
          description: 'Wrap integral com peru, queijo fresco, espinafres e tomate.',
        ),
        Meal(
          title: 'Lanche ~${(snacksCalories / 2).round()} kcal',
          description: 'Pudim de chia com manga e coco ralado sem açúcar.',
        ),
        Meal(
          title: 'Jantar ~${dinnerCalories} kcal',
          description: 'Tilápia grelhada com arroz integral e salada de feijão verde.',
        ),
      ],
      [
        Meal(
          title: 'Pequeno-almoço ~${breakfastCalories} kcal',
          description: 'Omelete de claras com espinafres, cogumelos e pão integral.',
        ),
        Meal(
          title: 'Snack ~${(snacksCalories / 2).round()} kcal',
          description: 'Iogurte natural com frutos secos e mel.',
        ),
        Meal(
          title: 'Almoço ~${lunchCalories} kcal',
          description: 'Tigela buda com tofu, batata-doce assada, couve roxa e molho tahini.',
        ),
        Meal(
          title: 'Lanche ~${(snacksCalories / 2).round()} kcal',
          description: 'Pêra com queijo quark magro e canela.',
        ),
        Meal(
          title: 'Jantar ~${dinnerCalories} kcal',
          description: 'Peito de peru assado com couscous integral e salada mediterrânica.',
        ),
      ],
    ];
  }
}

class MealPlanDay {
  MealPlanDay({required this.dayLabel, required this.meals});

  final String dayLabel;
  final List<Meal> meals;
}

class Meal {
  Meal({required this.title, required this.description});

  final String title;
  final String description;
}
