import 'package:flutter/material.dart';
import '../../services/cloud_api.dart';
import '../../theme/app_theme.dart';
import '../../widgets/press_effect.dart';

/// Khung trang: giới hạn bề ngang và chừa chỗ dưới cùng cho nút EduBot.
class ClassroomPage extends StatelessWidget {
  final List<Widget> children;
  final double maxWidth;
  const ClassroomPage({super.key, required this.children, this.maxWidth = 880});

  @override
  Widget build(BuildContext context) {
    final narrow = MediaQuery.sizeOf(context).width < 600;
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(narrow ? 16 : 24, 24, narrow ? 16 : 24, 96),
      child: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: children),
        ),
      ),
    );
  }
}

class ClassroomCard extends StatelessWidget {
  final Widget child;
  const ClassroomCard({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: child,
    );
  }
}

class SectionTitle extends StatelessWidget {
  final String title;
  final String? note;
  const SectionTitle(this.title, {super.key, this.note});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
          if (note != null) ...[
            const SizedBox(height: 4),
            Text(note!, style: TextStyle(fontSize: 13, color: AppColors.textMuted, height: 1.4)),
          ],
        ],
      ),
    );
  }
}

/// Nút tự khoá trong lúc chờ máy chủ và báo lỗi nếu hỏng.
class ActionButton extends StatefulWidget {
  final String label;
  final Future<void> Function()? onPressed;
  final bool outlined;
  const ActionButton({super.key, required this.label, required this.onPressed, this.outlined = false});

  @override
  State<ActionButton> createState() => _ActionButtonState();
}

class _ActionButtonState extends State<ActionButton> {
  bool _busy = false;

  Future<void> _run() async {
    setState(() => _busy = true);
    try {
      await widget.onPressed!();
    } catch (error) {
      if (mounted) showMessage(context, errorText(error), isError: true);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final onPressed = _busy || widget.onPressed == null ? null : _run;
    final label = Text(_busy ? 'Đang xử lý…' : widget.label);
    return PressEffect(
      child: widget.outlined
          ? OutlinedButton(onPressed: onPressed, child: label)
          : ElevatedButton(onPressed: onPressed, child: label),
    );
  }
}

/// Tải dữ liệu, hiện vòng chờ, và cho thử lại khi lỗi.
class CloudLoader<T> extends StatefulWidget {
  final Future<T> Function() load;
  final Widget Function(BuildContext context, T data, Future<void> Function() reload) builder;
  const CloudLoader({super.key, required this.load, required this.builder});

  @override
  State<CloudLoader<T>> createState() => _CloudLoaderState<T>();
}

class _CloudLoaderState<T> extends State<CloudLoader<T>> {
  T? _data;
  bool _loaded = false;
  Object? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final data = await widget.load();
      if (!mounted) return;
      setState(() {
        _data = data;
        _loaded = true;
        _error = null;
      });
    } catch (error) {
      if (!mounted) return;
      if (_loaded) {
        showMessage(context, errorText(error), isError: true);
      } else {
        setState(() => _error = error);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loaded) return widget.builder(context, _data as T, _load);
    return Padding(
      padding: const EdgeInsets.all(32),
      child: Center(
        child: _error == null
            ? const CircularProgressIndicator()
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(errorText(_error!), textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary)),
                  const SizedBox(height: 16),
                  ActionButton(label: 'Thử lại', onPressed: _load),
                ],
              ),
      ),
    );
  }
}

String errorText(Object error) =>
    error is CloudException ? error.message : 'Có lỗi ngoài dự kiến. Bạn thử lại nhé.';

void showMessage(BuildContext context, String message, {bool isError = false}) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Row(
        children: [
          Icon(
            isError ? Icons.error_outline : Icons.check,
            size: 18,
            color: isError ? AppColors.danger : AppColors.positive,
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(message)),
        ],
      ),
    ),
  );
}

Future<bool> confirm(BuildContext context, {required String title, required String body, required String action}) async {
  final agreed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      backgroundColor: AppColors.card,
      title: Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Text(body, style: TextStyle(fontSize: 14, color: AppColors.textSecondary, height: 1.4)),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext, false), child: const Text('Quay lại')),
        ElevatedButton(onPressed: () => Navigator.pop(dialogContext, true), child: Text(action)),
      ],
    ),
  );
  return agreed ?? false;
}
