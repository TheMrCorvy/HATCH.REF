import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Read the current instant on demand. The room's display offset is separate.
final wallClockProvider = Provider<DateTime Function()>((_) => DateTime.now);
