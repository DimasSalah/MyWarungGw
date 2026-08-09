typedef CubitCreator<T> = T Function();

class CubitFactory {
  CubitFactory(this._creators);

  final Map<Type, CubitCreator<dynamic>> _creators;

  T create<T>() {
    final creator = _creators[T];
    if (creator == null) {
      throw StateError('No factory registered for $T');
    }
    return creator() as T;
  }
}
