import 'exercise.dart';

/// 跟动作走的三种专属有氧模式：跑步、快走、游泳。
///
/// 其它有氧（跳绳、爬楼、单车等）继续走训练页里的通用计时/目标流程。
enum CardioMode { running, walking, swimming }

extension CardioModeBehavior on CardioMode {
  /// 游泳不依赖 GPS，距离在结束时手动录入；跑步/快走用 GPS 轨迹。
  bool get usesGps => this != CardioMode.swimming;
}

/// 根据当前有氧动作返回对应的专属模式；不是这三种就返回 null。
CardioMode? cardioModeForExercise(Exercise? exercise) {
  if (exercise == null || !exercise.isCardio) return null;
  final id = exercise.id.toLowerCase();
  final english = exercise.nameEn.toLowerCase();
  if (id == 'swimming' || english.contains('swim')) {
    return CardioMode.swimming;
  }
  if (id == 'brisk_walking' || english.contains('walk')) {
    return CardioMode.walking;
  }
  if (id == 'outdoor_running' ||
      id == 'running_treadmill' ||
      english.contains('running') ||
      english.contains('jog')) {
    return CardioMode.running;
  }
  return null;
}
