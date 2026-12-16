import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../app/app_state.dart';
import '../app/theme.dart';
import 'common.dart';

/// Pemuatan SQLite melalui callback, diulang saat deps/versi/sesi berubah.
/// Selalu kosongkan hasil lama; respons request terdahulu diabaikan.
class DataLoader<Result> extends StatefulWidget {
  const DataLoader({
    super.key,
    required this.load,
    required this.builder,
    this.deps = const [],
    this.loading,
    this.errorBuilder,
  });

  final Future<Result> Function() load;
  final Widget Function(BuildContext, Result) builder;
  final List<Object?> deps;
  final Widget? loading;

  /// R7/A1 dapat memetakan exception akses/sesi tanpa dependensi siklik.
  final Widget Function(BuildContext, Object, VoidCallback)? errorBuilder;

  @override
  State<DataLoader<Result>> createState() => _DataLoaderState<Result>();
}

class _DataLoaderState<Result> extends State<DataLoader<Result>> {
  int _generation = 0;
  int _version = -1;
  AppState? _source;
  List<Object?> _deps = const [];
  bool _waiting = true;
  late Result _data;
  Object? _error;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final source = AppScope.of(context);
    if (!identical(source, _source) ||
        source.version != _version ||
        !listEquals(_deps, widget.deps)) {
      _source = source;
      _version = source.version;
      _start();
    }
  }

  @override
  void didUpdateWidget(covariant DataLoader<Result> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!listEquals(_deps, widget.deps)) _start();
  }

  void _start() {
    _deps = List<Object?>.of(widget.deps);
    final generation = ++_generation;
    _waiting = true;
    _error = null;
    Future<Result>.sync(widget.load).then(
      (data) {
        if (!mounted || generation != _generation) return;
        setState(() {
          _data = data;
          _waiting = false;
        });
      },
      onError: (Object error, StackTrace stack) {
        if (!mounted || generation != _generation) return;
        setState(() {
          _error = error;
          _waiting = false;
        });
      },
    );
  }

  void _retry() => setState(_start);

  @override
  Widget build(BuildContext context) {
    if (_waiting) return widget.loading ?? const LoadingView();
    final error = _error;
    if (error != null) {
      return widget.errorBuilder?.call(context, error, _retry) ??
          ErrorView(
            message: 'Data belum dapat dimuat. Coba lagi.',
            onRetry: _retry,
          );
    }
    return widget.builder(context, _data);
  }
}

class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.height = 240});
  final double height;
  @override
  Widget build(BuildContext context) => SizedBox(
    height: height,
    child: const Center(
      child: SizedBox(
        width: 24,
        height: 24,
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
    ),
  );
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, this.onRetry});
  final String message;
  final VoidCallback? onRetry;
  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.symmetric(horizontal: gutter(context), vertical: 12),
    child: EmptyState(
      icon: 'bell',
      title: 'Ada yang belum beres.',
      message: message,
      action: onRetry == null
          ? null
          : PillButton(label: 'Coba lagi', onPressed: onRetry),
    ),
  );
}
