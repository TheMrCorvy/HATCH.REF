import 'dart:math' as math;

const defaultRebuildMs = 10000;

double portion(double t, double start, double end) =>
    ((t - start) / (end - start)).clamp(0, 1);

double ease(double t, double start, double end) {
  final u = portion(t, start, end);
  return u * u * (3 - 2 * u);
}

/// One sample for the scenery, footfalls, jaw and foreground effects.
class CityFrame {
  const CityFrame({this.eat = 0, this.play = 0, this.damage});
  final double eat, play;
  final CityDamage? damage;

  // Let the feet lead the camera in both directions. Six 22px steps plus
  // the final framing offset put the core within reach of the near claw.
  static const plantDistance = 132.0;
  static const plantPan = plantDistance + 24;
  double get excursion => ease(eat, 0, .30) - ease(eat, .66, .95);
  double get pan =>
      (plantPan * (ease(eat, .075, .31) - ease(eat, .70, .96))).roundToDouble();
  bool get returning => eat >= .65 && eat < .97;
  double get pivot =>
      ease(eat, .61, .65) -
      ease(eat, .65, .69) +
      ease(eat, .94, .97) -
      ease(eat, .97, 1);
  double get brace => ease(play, 0, .21) - ease(play, .75, 1);
  double get recoil => ease(play, .22, .29) - ease(play, .29, .43);
  double get offset =>
      (pan - plantDistance * excursion + 44 * brace + 6 * recoil)
          .roundToDouble();
  double get distance => plantDistance * excursion + 44 * brace;
  double get lift => ease(eat, .32, .49);
  double get bite => ease(eat, .48, .54) - ease(eat, .54, .61);
  double get jaw =>
      ease(eat, .38, .47) -
      ease(eat, .50, .54) +
      ease(play, .14, .23) -
      ease(play, .69, .77);
  double get charge =>
      ease(play, .01, .21) -
      ease(play, .70, .85) +
      ease(eat, .51, .56) -
      ease(eat, .56, .64);
}

/// Seconds since the shock front struck the first tower.
class CityDamage {
  const CityDamage(this.seconds, this.repair, this.previousRepair);
  final double seconds, repair, previousRepair;

  double arrival(double x) => (x - 25).abs() / 450;
  double _built(double x, double t) => ease(t, x / 1500, .77 + x / 1200);
  double beforeHit(double x) => _built(x, previousRepair);

  // Repeated hits can only knock down floors that have already been built.
  double intact(double x) {
    final fall = portion(seconds - arrival(x), 0, .43);
    return math.max(_built(x, repair), beforeHit(x) * (1 - fall * fall));
  }
}

/// Kept per companion across tab changes. No delayed work or save writes.
class CityTimeline {
  CityTimeline(this.rebuildMs, {Duration Function()? clock})
    : _clock = clock ?? _monotonic();
  final int rebuildMs;
  final Duration Function() _clock;
  static Duration Function() _monotonic() {
    final watch = Stopwatch()..start();
    return () => watch.elapsed;
  }

  int? _hitRevision;
  Duration? _impact;
  double _previousRepair = 1;
  static const hit = .30;

  CityFrame sample(String action, int revision, double progress) {
    if (_impact == null && action != 'playing' && action != 'eating') {
      return const CityFrame();
    }
    final play = action == 'playing' ? progress : 0.0;
    final eat = action == 'eating' ? progress : 0.0;
    final now = _clock();
    var damage = _damage(now);
    if (play >= hit && revision != _hitRevision) {
      _previousRepair = damage?.repair ?? 1;
      _hitRevision = revision;
      _impact = now;
      damage = _damage(now);
    }
    return CityFrame(eat: eat, play: play, damage: damage);
  }

  CityDamage? _damage(Duration now) {
    final impact = _impact;
    if (impact == null) return null;
    final ms = (now - impact).inMilliseconds;
    final repair = ((ms - 1800) / rebuildMs).clamp(0.0, 1.0);
    if (repair == 1) {
      _impact = null;
      return null;
    }
    return CityDamage(ms / 1000, repair, _previousRepair);
  }
}
