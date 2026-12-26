class SyncStub {
  SyncStub({this.delay = const Duration(milliseconds: 800)});
  final Duration delay;
  final Set<String> savedIds = {};
  final Set<String> failIds = {};
  final Set<String> loseReplyOnceIds = {};

  Future<void> send(String id, {required bool noSignal}) async {
    await Future<void>.delayed(delay);
    if (noSignal || failIds.remove(id)) throw const SyncFailure();
    final wasSaved = !savedIds.add(id);
    if (!wasSaved && loseReplyOnceIds.remove(id)) {
      throw const SyncFailure();
    }
  }
}

class SyncFailure implements Exception {
  const SyncFailure();
}
