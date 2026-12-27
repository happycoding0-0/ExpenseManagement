import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'expense_form.dart';
import 'expense_repository.dart';
import 'scheduled_expense.dart';
import 'scheduled_expense_card.dart';
import 'widgets/app_header.dart';
import 'widgets/app_navigation_bar.dart';

void main() => runApp(const ScheduledExpenseApp());

const appBackground = Color(0xFFF5F5F5);
const appText = Color(0xFF191919);

class ScheduledExpenseApp extends StatefulWidget {
  const ScheduledExpenseApp({super.key, this.repository});

  final ExpenseStore? repository;

  @override
  State<ScheduledExpenseApp> createState() => _ScheduledExpenseAppState();
}

class _ScheduledExpenseAppState extends State<ScheduledExpenseApp> {
  late final ExpenseStore _repository =
      widget.repository ?? ExpenseRepository();
  final ValueNotifier<List<ScheduledExpense>> _expenses = ValueNotifier([]);
  bool _loading = true;
  String? _loadError;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _loadError = null;
    });
    try {
      final loaded = await _repository.load();
      if (!mounted) return;
      _expenses.value = loaded;
      setState(() => _loading = false);
    } catch (_) {
      if (mounted) {
        setState(() {
          _loading = false;
          _loadError = '저장된 지출을 불러오지 못했습니다.';
        });
      }
    }
  }

  Future<bool> _saveExpense(ScheduledExpense item) async {
    final next = [..._expenses.value];
    final index = next.indexWhere((expense) => expense.id == item.id);
    if (index == -1) {
      next.add(item);
    } else {
      next[index] = item;
    }
    return _persist(next);
  }

  Future<bool> _deleteExpense(String id) =>
      _persist(_expenses.value.where((item) => item.id != id).toList());

  Future<bool> _persist(List<ScheduledExpense> next) async {
    try {
      await _repository.save(next);
      _expenses.value = next;
      return true;
    } catch (_) {
      return false;
    }
  }

  @override
  void dispose() {
    _expenses.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '예정된 지출',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ko', 'KR'),
      supportedLocales: const [Locale('ko', 'KR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'NotoSansKR',
        scaffoldBackgroundColor: appBackground,
        colorScheme: ColorScheme.fromSeed(
          seedColor: appText,
          surface: Colors.white,
        ),
        textTheme: ThemeData.light().textTheme.apply(bodyColor: appText),
      ),
      home: _loading
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : _loadError != null
          ? Scaffold(
              body: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_loadError!),
                    TextButton(onPressed: _load, child: const Text('다시 시도')),
                  ],
                ),
              ),
            )
          : HomeScreen(
              expenses: _expenses,
              onSave: _saveExpense,
              onDelete: _deleteExpense,
            ),
    );
  }
}

class HomeScreen extends StatelessWidget {
  const HomeScreen({
    super.key,
    required this.expenses,
    required this.onSave,
    required this.onDelete,
  });

  final ValueNotifier<List<ScheduledExpense>> expenses;
  final Future<bool> Function(ScheduledExpense) onSave;
  final Future<bool> Function(String) onDelete;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: const AppHeader(title: 'Main', isRoot: true),
      bottomNavigationBar: const AppNavigationBar(),
      body: SafeArea(
        bottom: false,
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  ValueListenableBuilder<List<ScheduledExpense>>(
                    valueListenable: expenses,
                    builder: (context, items, _) =>
                        ScheduledExpenseCard(expenses: items),
                  ),
                  const SizedBox(height: 12),
                  AddButton(
                    onPressed: () => Navigator.push(
                      context,
                      MaterialPageRoute<void>(
                        builder: (_) => ManagementScreen(
                          expenses: expenses,
                          onSave: onSave,
                          onDelete: onDelete,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ManagementScreen extends StatefulWidget {
  const ManagementScreen({
    super.key,
    required this.expenses,
    required this.onSave,
    required this.onDelete,
  });

  final ValueNotifier<List<ScheduledExpense>> expenses;
  final Future<bool> Function(ScheduledExpense) onSave;
  final Future<bool> Function(String) onDelete;

  @override
  State<ManagementScreen> createState() => _ManagementScreenState();
}

class _ManagementScreenState extends State<ManagementScreen> {
  String? _selectedId;

  void _openForm([ScheduledExpense? item]) {
    Navigator.push(
      context,
      MaterialPageRoute<void>(
        builder: (_) => ExpenseForm(initial: item, onSave: widget.onSave),
      ),
    ).then((_) {
      if (mounted) setState(() => _selectedId = null);
    });
  }

  Future<void> _confirmDelete(ScheduledExpense item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('지출을 삭제하시겠습니까?'),
        content: Text(item.title),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('취소'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('삭제', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    final saved = await widget.onDelete(item.id);
    if (!mounted) return;
    if (saved) {
      setState(() => _selectedId = null);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('삭제 내용을 저장하지 못했습니다. 다시 시도해 주세요.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      bottomNavigationBar: const AppNavigationBar(),
      appBar: const AppHeader(title: '지출 관리'),
      body: SafeArea(
        bottom: false,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Column(
                children: [
                  Expanded(
                    child: ValueListenableBuilder<List<ScheduledExpense>>(
                      valueListenable: widget.expenses,
                      builder: (context, items, _) {
                        final sorted = [...items]
                          ..sort(
                            (a, b) =>
                                a.scheduledDate.compareTo(b.scheduledDate),
                          );
                        return ListView.separated(
                          itemCount: sorted.length + 1,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            if (index == sorted.length) {
                              return AddButton(onPressed: _openForm);
                            }
                            final item = sorted[index];
                            final selected = _selectedId == item.id;
                            return Material(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              child: InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onLongPress: () =>
                                    setState(() => _selectedId = item.id),
                                onTap: selected
                                    ? () => setState(() => _selectedId = null)
                                    : null,
                                child: Padding(
                                  padding: const EdgeInsets.all(16),
                                  child: Column(
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(child: Text(item.title)),
                                          Text(formatWon(item.amount)),
                                        ],
                                      ),
                                      const SizedBox(height: 4),
                                      Align(
                                        alignment: Alignment.centerLeft,
                                        child: Text(
                                          formatDate(item.scheduledDate),
                                          style: TextStyle(
                                            color: Colors.grey.shade700,
                                          ),
                                        ),
                                      ),
                                      if (selected) ...[
                                        const Divider(height: 24),
                                        Row(
                                          children: [
                                            Expanded(
                                              child: TextButton.icon(
                                                onPressed: () =>
                                                    _openForm(item),
                                                icon: const Icon(
                                                  Icons.edit_outlined,
                                                ),
                                                label: const Text('수정'),
                                              ),
                                            ),
                                            Expanded(
                                              child: TextButton.icon(
                                                onPressed: () =>
                                                    _confirmDelete(item),
                                                icon: const Icon(
                                                  Icons.delete_outline,
                                                ),
                                                label: const Text('삭제'),
                                                style: TextButton.styleFrom(
                                                  foregroundColor: Colors.red,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AddButton extends StatelessWidget {
  const AddButton({super.key, required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 52,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: appText,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          side: const BorderSide(color: Color(0xFFDDDDDD)),
        ),
        child: const Icon(Icons.add, semanticLabel: '지출 추가'),
      ),
    );
  }
}
