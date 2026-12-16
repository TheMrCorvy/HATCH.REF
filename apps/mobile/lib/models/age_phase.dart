/// Ordered by lifecycle progression — ordinal comparisons are intentional.
enum AgePhase { baby, child, young, adult, elder }

extension AgePhaseName on AgePhase {
  String get label => name.toUpperCase();

  static AgePhase? fromString(String? value) {
    if (value == null) return null;
    final normalized = value.toLowerCase().trim();
    for (final phase in AgePhase.values) {
      if (phase.name == normalized) return phase;
    }
    return null;
  }
}
