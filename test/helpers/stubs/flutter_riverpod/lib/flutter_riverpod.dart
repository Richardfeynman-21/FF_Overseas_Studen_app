library flutter_riverpod;

abstract class Ref {
  T read<T>(dynamic provider);
  T watch<T>(dynamic provider);
}

class Provider<T> {
  final T Function(Ref ref) _create;
  const Provider(this._create);
}

abstract class StateNotifier<T> {
  T _state;
  StateNotifier(this._state);
  T get state => _state;
  set state(T value) => _state = value;
}

class StateNotifierProvider<Notifier extends StateNotifier<State>, State> {
  final Notifier Function(Ref ref) _create;
  const StateNotifierProvider(this._create);
}
