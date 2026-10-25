import 'package:agora_rtc_engine/agora_rtc_engine.dart';

/// Agora settings. The App ID is supplied at build time:
///
///   flutter run --dart-define=AGORA_APP_ID=<your Agora App ID>
class AgoraConfig {
  static const String appId = String.fromEnvironment('AGORA_APP_ID');

  static const ChannelProfileType channelProfile =
      ChannelProfileType.channelProfileCommunication;

  static const VideoDimensions videoDimensions =
      VideoDimensions(width: 640, height: 360);
  static const int videoFrameRate = 15;
  static const int videoBitrate = 0; // 0 = Agora picks the standard bitrate

  static const AudioProfileType audioProfile =
      AudioProfileType.audioProfileDefault;
  static const AudioScenarioType audioScenario =
      AudioScenarioType.audioScenarioDefault;

  static const int defaultUid = 0; // 0 = Agora assigns a uid
}
