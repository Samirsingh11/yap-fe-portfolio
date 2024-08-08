import 'dart:collection';

class VersionedFunctionWrapper<T> {
  int _currentVersion = 0;
  final Queue<int> _pendingVersions = Queue<int>();

  Future<void> run(
      Future<T> Function() function,
      void Function(T result) onSuccess,
      void Function(dynamic error, dynamic stackTrace) onError) async {
    final int version = ++_currentVersion;
    _pendingVersions.addLast(version);

    try {
      final result = await function();

      if (_pendingVersions.isNotEmpty && _pendingVersions.last == version) {
        onSuccess(result);
        _pendingVersions.clear();
      } else {}
    } catch (e, s) {
      if (_pendingVersions.isNotEmpty && _pendingVersions.last == version) {
        onError(e, s);
        _pendingVersions.clear();
      }
    } finally {
      _pendingVersions.remove(version);
    }
  }
}
