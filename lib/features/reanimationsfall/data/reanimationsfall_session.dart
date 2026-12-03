import 'package:high_performance_cpr/core/clock.dart';
import 'package:high_performance_cpr/features/reanimationsfall/data/reanimationsfall_store.dart';
import 'package:high_performance_cpr/features/reanimationsfall/domain/reanimationsfall.dart';

/// Loads, restores, and persists Reanimationsfälle for the app shell.
class ReanimationsfallSession {
  const ReanimationsfallSession({required this.store, required this.clock});

  final ReanimationsfallStore store;
  final AppClock clock;

  /// Restores the most recent active Reanimationsfall, if there is one.
  Future<Reanimationsfall?> loadActive() async {
    final states = await store.load();
    final active = [
      for (final state in states)
        if (state.zustand == ReanimationsfallZustand.laufend ||
            state.zustand == ReanimationsfallZustand.rosc)
          state,
    ]..sort((a, b) => b.startzeitUtc.compareTo(a.startzeitUtc));

    if (active.isEmpty) return null;
    return Reanimationsfall.restore(clock: clock, state: active.first);
  }

  /// Ends a stored case as Nicht abgeschlossen and persists it.
  Future<void> endNichtAbgeschlossen(Reanimationsfall reanimationsfall) {
    reanimationsfall.endReanimationsfallNichtAbgeschlossen();
    return persist(reanimationsfall);
  }

  /// Restores the active case for the start page.
  ///
  /// Every open case without a Protokolleintrag for more than two hours is
  /// ended as Nicht abgeschlossen first, so the start page offers a new case
  /// instead.
  Future<Reanimationsfall?> loadActiveForStart() async {
    while (true) {
      final active = await loadActive();
      if (active == null || !active.istInaktiv) return active;
      await endNichtAbgeschlossen(active);
    }
  }

  /// Saves the current state, replacing the previous state of the same case.
  Future<void> persist(Reanimationsfall reanimationsfall) {
    return store.save(reanimationsfall.exportState());
  }

  /// The completed and Verworfene Reanimationsfälle, newest first.
  Future<List<ReanimationsfallState>> loadLog() async {
    final states = await store.load();
    return [
      for (final state in states)
        if (state.zustand == ReanimationsfallZustand.beendet ||
            state.zustand == ReanimationsfallZustand.verworfen)
          state,
    ]..sort((a, b) => b.startzeitUtc.compareTo(a.startzeitUtc));
  }

  /// Restores a stored case so its Protokoll can be corrected.
  Reanimationsfall restore(ReanimationsfallState state) {
    return Reanimationsfall.restore(clock: clock, state: state);
  }

  /// Reconstructs the summary snapshot of a stored case.
  ReanimationsfallSnapshot snapshotFor(ReanimationsfallState state) {
    return restore(state).snapshot();
  }

  Future<void> delete(String id) => store.delete(id);
}
