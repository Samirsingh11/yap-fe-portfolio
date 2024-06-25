import 'dart:async';

class CustomCompleter<T> {
  bool _isLoading = true;
  bool _hasData = false;
  bool _hasError = false;

  Completer<T> _completer = Completer<T>();

  void _checkCompleted() {
    if (_completer.isCompleted) _completer = Completer<T>();
  }

  void complete([FutureOr<T>? value]) {
    _isLoading = false;
    _hasData = true;

    _checkCompleted();
    _completer.complete(value);
  }

  void completeError(Object error, [StackTrace? stackTrace]) {
    _isLoading = false;
    _hasError = true;

    _checkCompleted();
    _completer.completeError(error, stackTrace);
  }

  Future<T> get future => _completer.future;
  bool get isCompleted => _completer.isCompleted;
  bool get hasError => _hasError;
  bool get hasData => _hasData;
  bool get isLoading => _isLoading;
}
