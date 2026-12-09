import 'dart:async';

/// The latest value of each stream, as a list in the same order, once each
/// has sent one; again whenever any sends a new one. Errors pass through.
/// Listening starts the streams and cancelling stops them all.
Stream<List<Object?>> combineLatest(List<Stream<Object?>> streams) {
  late StreamController<List<Object?>> out;
  final subs = <StreamSubscription<Object?>>[];
  final values = List<Object?>.filled(streams.length, null);
  final seen = List<bool>.filled(streams.length, false);
  var done = 0;
  out = StreamController<List<Object?>>(
    onListen: () {
      for (var i = 0; i < streams.length; i++) {
        subs.add(
          streams[i].listen(
            (v) {
              values[i] = v;
              seen[i] = true;
              if (seen.every((s) => s)) out.add(List.unmodifiable(values));
            },
            onError: out.addError,
            onDone: () {
              if (++done == streams.length) out.close();
            },
          ),
        );
      }
    },
    onPause: () {
      for (final s in subs) {
        s.pause();
      }
    },
    onResume: () {
      for (final s in subs) {
        s.resume();
      }
    },
    onCancel: () => Future.wait([for (final s in subs) s.cancel()]),
  );
  return out.stream;
}
