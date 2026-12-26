import '../model/learning_observation.dart';

abstract interface class ObservationWriter {
  Future<void> record(String profileId, LearningObservation observation);
}
