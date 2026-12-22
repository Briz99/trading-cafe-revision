/// Source of "now". Injected so that scheduling is testable.
// One-member interface on purpose: it is the injection seam.
abstract interface class Clock {
  DateTime now();
}

class SystemClock implements Clock {
  const new();

  @override
  DateTime now() => DateTime.now();
}
