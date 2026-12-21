import 'dart:math';

import 'game_model.dart';

double easeUnit(double t) {
  final u = t.clamp(0.0, 1.0);
  return u * u * (3 - 2 * u);
}

/// A stride is measured in road units. The stance foot travels towards the
/// camera at the ground speed. During recovery the heel folds up, then the
/// knee leads the next landing. Both legs share one continuous phase.
class RunStep {
  RunStep(double cycle) : phase = cycle % 1;
  static const stride = .154;
  static const contact = .328;
  final double phase;
  bool get planted => phase <= contact;
  double get recovery => ((phase - contact) / (1 - contact)).clamp(0.0, 1.0);
  double get trackOffset => -forward / 34 * RunStep.contact * RunStep.stride;
  double get lift => planted
      ? 0
      : 23 *
            pow(sin(pi * recovery), 2).toDouble() *
            (1 + .38 * cos(pi * recovery));
  double get forward {
    const reach = 17.0;
    if (planted) return reach * (1 - 2 * phase / contact);
    // Unload the toes, pass under the hips and reach for the next stride.
    final t = recovery;
    return reach * (2 * easeUnit(t) - 1) - 4.1 * sin(t * 2 * pi);
  }

  double get sole => planted ? 0 : pow(sin(pi * recovery), 2).toDouble();
  double get arm => cos(2 * pi * (phase - .045));
}

class RidePose {
  RidePose(this.game);
  final GameModel game;
  double get cycle => (game.distance - game.strideStart) / RunStep.stride;
  RunStep step(int side) => RunStep(cycle + (side > 0 ? .5 : 0));
  double get bounce =>
      (.5 + .5 * cos(4 * pi * (cycle + .0625))) * (game.rocking ? 6 : 2.8);
  double get sway => sin(cycle * 2 * pi + .35) * (game.rocking ? 2.6 : 1.2);
  double get flight {
    if (game.form != VehicleForm.plane) return 0;
    return easeUnit((10 - game.formTime) / .86) * easeUnit(game.formTime / .8);
  }

  double get morph => game.transition <= 0
      ? 1
      : (1 - game.transition / (game.transformed ? .65 : .45)).clamp(0.0, 1.0);
  double get suspension => game.rocking
      ? 1.13 * sin(game.motion * 1.18) +
            .52 * sin(game.motion * 2.27) +
            .32 * sin(game.rideTime * 3.9) +
            2.3 * game.impact * sin(game.impact * 40)
      : 0;
}
