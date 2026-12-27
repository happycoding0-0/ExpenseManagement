import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pf/expense_repository.dart';
import 'package:pf/main.dart';
import 'package:pf/scheduled_expense.dart';

class MemoryExpenseRepository implements ExpenseStore {
  List<ScheduledExpense> items = [];

  @override
  Future<List<ScheduledExpense>> load() async => [...items];

  @override
  Future<void> save(List<ScheduledExpense> expenses) async {
    items = [...expenses];
  }
}

void main() {
  testWidgets('빈 상태에서 등록하고 삭제하면 합계가 다시 0원이 된다', (tester) async {
    final repository = MemoryExpenseRepository();
    await tester.pumpWidget(ScheduledExpenseApp(repository: repository));
    await tester.pumpAndSettle();

    expect(find.text('₩0'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    expect(find.text('지출 관리'), findsOneWidget);
    expect(repository.items, isEmpty);

    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(0), '실제 입력 항목');
    await tester.enterText(find.byType(TextFormField).at(1), '17000');
    await tester.tap(find.text('날짜 선택'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('확인'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();

    expect(repository.items, hasLength(1));
    expect(find.text('실제 입력 항목'), findsOneWidget);
    await tester.longPress(find.text('실제 입력 항목'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('수정'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).at(1), '19000');
    await tester.tap(find.text('저장'));
    await tester.pumpAndSettle();
    expect(repository.items.single.amount, 19000);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('₩19,000'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    await tester.longPress(find.text('실제 입력 항목'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('삭제'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('삭제').last);
    await tester.pumpAndSettle();
    expect(repository.items, isEmpty);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('₩0'), findsOneWidget);
  });

  testWidgets('저장하지 않은 입력을 버리기 전에 확인한다', (tester) async {
    await tester.pumpWidget(
      ScheduledExpenseApp(repository: MemoryExpenseRepository()),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.add));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '입력 중');
    await tester.pump();
    expect(find.text('입력 중'), findsOneWidget);
    expect(
      tester.widget<PopScope<void>>(find.byType(PopScope<void>)).canPop,
      isFalse,
    );
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('저장하지 않고 나가시겠습니까?'), findsOneWidget);
    await tester.tap(find.text('계속 작성'));
    await tester.pumpAndSettle();
    expect(find.text('입력 중'), findsOneWidget);
  });
}
