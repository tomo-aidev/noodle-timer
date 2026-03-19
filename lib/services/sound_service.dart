import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';

class SoundService {
  static final _startPlayer = AudioPlayer();
  static final _completePlayer = AudioPlayer();
  static final _stopPlayer = AudioPlayer();
  static final _reminderPlayer = AudioPlayer();
  static Timer? _completeLoopTimer;

  static Future<void> init() async {
    // Configure audio context for background playback & silent mode
    final ctx = AudioContext(
      iOS: AudioContextIOS(
        category: AVAudioSessionCategory.playback,
        options: {AVAudioSessionOptions.mixWithOthers},
      ),
      android: AudioContextAndroid(
        isSpeakerphoneOn: false,
        audioMode: AndroidAudioMode.normal,
        usageType: AndroidUsageType.alarm,
        contentType: AndroidContentType.sonification,
        audioFocus: AndroidAudioFocus.gainTransientMayDuck,
      ),
    );
    AudioPlayer.global.setAudioContext(ctx);
  }

  static Future<void> playStart() async {
    try {
      await _startPlayer.stop();
      await _startPlayer.play(AssetSource('sounds/complete.mp3'));
    } catch (e) {
      debugPrint('SoundService.playStart error: $e');
    }
  }

  static Future<void> playComplete() async {
    try {
      await _completePlayer.stop();
      await _completePlayer.play(AssetSource('sounds/complete.mp3'));
    } catch (e) {
      debugPrint('SoundService.playComplete error: $e');
    }
  }

  /// Play complete sound in a loop for 10 seconds
  static void startCompleteLoop() {
    stopCompleteLoop();
    // Play immediately
    playComplete();
    // Then repeat every 2 seconds for 10 seconds total
    int playCount = 1;
    _completeLoopTimer =
        Timer.periodic(const Duration(seconds: 2), (timer) {
      playCount++;
      if (playCount >= 5) {
        timer.cancel();
        _completeLoopTimer = null;
        return;
      }
      playComplete();
    });
  }

  /// Stop the complete sound loop
  static void stopCompleteLoop() {
    _completeLoopTimer?.cancel();
    _completeLoopTimer = null;
    try {
      _completePlayer.stop();
    } catch (_) {}
  }

  static Future<void> playStop() async {
    try {
      await _stopPlayer.stop();
      await _stopPlayer.play(AssetSource('sounds/stop.mp3'));
    } catch (e) {
      debugPrint('SoundService.playStop error: $e');
    }
  }

  static Future<void> playReminder() async {
    try {
      await _reminderPlayer.stop();
      await _reminderPlayer.play(AssetSource('sounds/reminder.mp3'));
    } catch (e) {
      debugPrint('SoundService.playReminder error: $e');
    }
  }

  static void dispose() {
    stopCompleteLoop();
    _startPlayer.dispose();
    _completePlayer.dispose();
    _stopPlayer.dispose();
    _reminderPlayer.dispose();
  }
}
