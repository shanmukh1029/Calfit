import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:calfit/core/date.dart';
import 'package:calfit/data/models/models.dart';
import 'package:calfit/data/repo/log_repo.dart';
import 'package:calfit/data/dao/macro_goals_dao.dart';
import 'package:calfit/services/auth_service.dart';

class HomeState {
  final String date;
  final DateTime selectedDate;
  final List<DailyEntry> entries;
  final double caloriesTotal;
  final double proteinTotal;
  final double carbsTotal;
  final double fatTotal;
  final MacroGoals? macroGoals;
  final Map<String, bool> daysWithData;

  const HomeState({
    required this.date,
    required this.selectedDate,
    required this.entries,
    required this.caloriesTotal,
    required this.proteinTotal,
    required this.carbsTotal,
    required this.fatTotal,
    this.macroGoals,
    this.daysWithData = const {},
  });

  HomeState copyWith({
    String? date,
    DateTime? selectedDate,
    List<DailyEntry>? entries,
    double? caloriesTotal,
    double? proteinTotal,
    double? carbsTotal,
    double? fatTotal,
    MacroGoals? macroGoals,
    Map<String, bool>? daysWithData,
  }) {
    return HomeState(
      date: date ?? this.date,
      selectedDate: selectedDate ?? this.selectedDate,
      entries: entries ?? this.entries,
      caloriesTotal: caloriesTotal ?? this.caloriesTotal,
      proteinTotal: proteinTotal ?? this.proteinTotal,
      carbsTotal: carbsTotal ?? this.carbsTotal,
      fatTotal: fatTotal ?? this.fatTotal,
      macroGoals: macroGoals ?? this.macroGoals,
      daysWithData: daysWithData ?? this.daysWithData,
    );
  }
}

final homeControllerProvider =
    AsyncNotifierProvider<HomeController, HomeState>(HomeController.new);

class HomeController extends AsyncNotifier<HomeState> {
  String _date = '';
  DateTime _selectedDate = DateTime.now();

  @override
  Future<HomeState> build() async {
    _date = todayIso();
    _selectedDate = DateTime.now();
    return _load();
  }

  Future<HomeState> _load() async {
    final repo = ref.read(logRepositoryProvider);
    
    // Ensure _date is initialized
    if (_date.isEmpty) {
      _date = todayIso();
    }
    
    // Get current user's entries only
    final authService = ref.read(authServiceProvider);
    final userId = await authService.getCurrentUserId();
    
    final entries = await repo.entriesForDate(_date, userId: userId);
    final calories = entries.fold<double>(0, (a, b) => a + b.caloriesTotal);
    final protein = entries.fold<double>(0, (a, b) => a + (b.proteinG ?? 0));
    final carbs = entries.fold<double>(0, (a, b) => a + (b.carbsG ?? 0));
    final fat = entries.fold<double>(0, (a, b) => a + (b.fatG ?? 0));
    
    // Get macro goals
    final macroGoalsDao = ref.read(macroGoalsDaoProvider);
    final macroGoals = await macroGoalsDao.getMacroGoals(userId ?? 'demo_user');
    
    // Get days with data for calendar
    final daysWithData = await _getDaysWithData(userId ?? 'demo_user');
    
    return HomeState(
      date: _date,
      selectedDate: _selectedDate,
      entries: entries, 
      caloriesTotal: calories,
      proteinTotal: protein,
      carbsTotal: carbs,
      fatTotal: fat,
      macroGoals: macroGoals,
      daysWithData: daysWithData,
    );
  }

  Future<void> deleteEntry(String id) async {
    // Get userId from auth service
    final authService = ref.read(authServiceProvider);
    final userId = await authService.getCurrentUserId() ?? 'demo_user';
    
    // Ensure _date is initialized
    if (_date.isEmpty) {
      _date = todayIso();
    }
    
    await ref.read(logRepositoryProvider).deleteEntry(id, _date, userId);
    state = AsyncValue.data(await _load());
  }

  Future<void> selectDate(DateTime date) async {
    _selectedDate = date;
    _date = DateFormat('yyyy-MM-dd').format(date);
    state = AsyncValue.data(await _load());
  }

  Future<Map<String, bool>> _getDaysWithData(String userId) async {
    final repo = ref.read(logRepositoryProvider);
    final daysWithData = <String, bool>{};
    
    // Check the current week and surrounding weeks for data
    final startDate = _selectedDate.subtract(const Duration(days: 14));
    final endDate = _selectedDate.add(const Duration(days: 14));
    
    for (var date = startDate; date.isBefore(endDate); date = date.add(const Duration(days: 1))) {
      final dateStr = DateFormat('yyyy-MM-dd').format(date);
      final entries = await repo.entriesForDate(dateStr, userId: userId);
      daysWithData[dateStr] = entries.isNotEmpty;
    }
    
    return daysWithData;
  }

  Future<void> refresh() async {
    state = AsyncValue.data(await _load());
  }
}
