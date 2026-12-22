/// This file is managed automatically by quiz_category_manager.py
class QuizCategory {
  const QuizCategory({required this.id, required this.arabicName});

  final String id;
  final String arabicName;
}

const activeQuizCategories = <QuizCategory>[
  QuizCategory(id: 'finance', arabicName: 'المالية الشخصية والاستثمار'),
  QuizCategory(id: 'languages', arabicName: 'تحدي اللغات وقواعدها'),
  QuizCategory(
    id: 'psychology',
    arabicName: 'علم النفس والعلوم السلوكية',
  ),
  QuizCategory(
    id: 'ai_computing',
    arabicName: 'الذكاء الاصطناعي والحاسوب',
  ),
  // CATEGORY_REGISTRY
];

/// Sub-sections under the applied psychology category (8 balanced tracks + all).
const psychologyBehaviorSections = <QuizCategory>[
  QuizCategory(
    id: 'psychology',
    arabicName: 'شامل — كل أقسام علم النفس',
  ),
  QuizCategory(
    id: 'psy_behavioral',
    arabicName: 'علم النفس السلوكي',
  ),
  QuizCategory(
    id: 'psy_personality',
    arabicName: 'الشخصية والفروق الفردية',
  ),
  QuizCategory(
    id: 'psy_habits',
    arabicName: 'العادات وتغيير السلوك',
  ),
  QuizCategory(
    id: 'psy_influence',
    arabicName: 'التأثير والإقناع',
  ),
  QuizCategory(
    id: 'psy_dark',
    arabicName: 'علم النفس المظلم والتلاعب',
  ),
  QuizCategory(
    id: 'psy_biases',
    arabicName: 'التحيزات المعرفية واتخاذ القرار',
  ),
  QuizCategory(
    id: 'psy_emotions',
    arabicName: 'المشاعر والدافعية',
  ),
  QuizCategory(
    id: 'psy_social',
    arabicName: 'علم النفس الاجتماعي',
  ),
];

/// Returns true when [id] selects the main psychology bank or any sub-section.
bool isPsychologyCategoryId(String id) =>
    psychologyBehaviorSections.any((section) => section.id == id);

/// Finds category or section metadata by [id], falling back to null if unknown.
QuizCategory? findClashCategoryById(String id) {
  for (final section in psychologyBehaviorSections) {
    if (section.id == id && id != 'psychology') {
      return section;
    }
  }
  for (final category in activeQuizCategories) {
    if (category.id == id) {
      return category;
    }
  }
  return null;
}
