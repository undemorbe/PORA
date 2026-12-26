import 'package:pora/core/internal/feedback/feedback_cue.dart';
import 'package:pora/core/internal/feedback/sound_player.dart';

class FakeSoundPlayer implements SoundPlayer {
  final played = <FeedbackCue>[];

  @override
  void play(FeedbackCue cue) => played.add(cue);
}
