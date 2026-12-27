import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'scheduled_expense.dart';
import 'widgets/app_header.dart';

class ExpenseForm extends StatefulWidget {
  const ExpenseForm({super.key, this.initial, required this.onSave});

  final ScheduledExpense? initial;
  final Future<bool> Function(ScheduledExpense) onSave;

  @override
  State<ExpenseForm> createState() => _ExpenseFormState();
}

class _ExpenseFormState extends State<ExpenseForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title = TextEditingController(
    text: widget.initial?.title ?? '',
  );
  late final TextEditingController _amount = TextEditingController(
    text: widget.initial?.amount.toString() ?? '',
  );
  late final Listenable _fields = Listenable.merge([_title, _amount]);
  late DateTime? _date = widget.initial?.scheduledDate;
  bool _dateMissing = false;
  bool _saving = false;
  bool _allowPop = false;
  bool _confirming = false;

  bool get _dirty =>
      _title.text != (widget.initial?.title ?? '') ||
      _amount.text != (widget.initial?.amount.toString() ?? '') ||
      _date != widget.initial?.scheduledDate;

  Future<bool> _confirmLeave() async {
    if (!_dirty || _saving) return !_saving;
    return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('저장하지 않고 나가시겠습니까?'),
            content: const Text('입력한 내용이 사라집니다.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('계속 작성'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('나가기'),
              ),
            ],
          ),
        ) ??
        false;
  }

  Future<void> _handleBack(bool didPop) async {
    if (didPop || _confirming) return;
    _confirming = true;
    final leave = await _confirmLeave();
    _confirming = false;
    if (!leave || !mounted) return;
    setState(() => _allowPop = true);
    Navigator.pop(context);
  }

  Future<void> _pickDate() async {
    final chosen = await showDatePicker(
      context: context,
      initialDate: _date ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      helpText: '결제 예정일',
      confirmText: '확인',
      cancelText: '취소',
    );
    if (chosen != null && mounted) {
      setState(() {
        _date = chosen;
        _dateMissing = false;
      });
    }
  }

  Future<void> _save() async {
    final valid = _formKey.currentState!.validate();
    setState(() => _dateMissing = _date == null);
    if (!valid || _date == null || _saving) return;
    setState(() => _saving = true);
    final item = ScheduledExpense(
      id:
          widget.initial?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      title: _title.text.trim(),
      amount: int.parse(_amount.text),
      scheduledDate: _date!,
    );
    final saved = await widget.onSave(item);
    if (!mounted) return;
    if (saved) {
      setState(() {
        _saving = false;
        _allowPop = true;
      });
      Navigator.pop(context);
    } else {
      setState(() => _saving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('지출을 저장하지 못했습니다. 다시 시도해 주세요.')),
      );
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _fields,
      builder: (context, child) => PopScope<void>(
        canPop: _allowPop || (!_dirty && !_saving),
        onPopInvokedWithResult: (didPop, _) => _handleBack(didPop),
        child: child!,
      ),
      child: Scaffold(
        appBar: AppHeader(title: widget.initial == null ? '지출 등록' : '지출 수정'),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                child: Column(
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        child: Form(
                          key: _formKey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              _label('이름'),
                              TextFormField(
                                controller: _title,
                                textInputAction: TextInputAction.next,
                                decoration: _inputDecoration(),
                                validator: (value) =>
                                    value == null || value.trim().isEmpty
                                    ? '이름을 입력해 주세요.'
                                    : null,
                              ),
                              const SizedBox(height: 12),
                              _label('금액'),
                              TextFormField(
                                controller: _amount,
                                keyboardType: TextInputType.number,
                                inputFormatters: [
                                  FilteringTextInputFormatter.digitsOnly,
                                ],
                                decoration: _inputDecoration(prefixText: '₩'),
                                validator: (value) {
                                  final amount = int.tryParse(value ?? '');
                                  return amount == null || amount <= 0
                                      ? '0보다 큰 금액을 입력해 주세요.'
                                      : null;
                                },
                              ),
                              const SizedBox(height: 12),
                              _label('결제 예정일'),
                              InkWell(
                                onTap: _pickDate,
                                borderRadius: BorderRadius.circular(16),
                                child: InputDecorator(
                                  decoration: _inputDecoration(
                                    errorText: _dateMissing
                                        ? '결제 예정일을 선택해 주세요.'
                                        : null,
                                  ),
                                  child: Text(
                                    _date == null
                                        ? '날짜 선택'
                                        : formatDate(_date!),
                                    style: TextStyle(
                                      color: _date == null
                                          ? Colors.grey.shade600
                                          : null,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      height: 52,
                      child: FilledButton(
                        onPressed: _saving ? null : _save,
                        style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFF292929),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                        ),
                        child: const Text('저장'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _label(String text) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(text, style: const TextStyle(fontSize: 16)),
  );

  InputDecoration _inputDecoration({String? prefixText, String? errorText}) =>
      InputDecoration(
        filled: true,
        fillColor: Colors.white,
        prefixText: prefixText,
        errorText: errorText,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      );
}
