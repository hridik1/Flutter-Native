class FlashlightState {
  final bool isOn;
  final bool isAvailable;

  const FlashlightState({
    required this.isOn,
    required this.isAvailable,
  });

  const FlashlightState.initial()
    : isOn = false,
      isAvailable = true;

  FlashlightState copyWith({bool? isOn, bool? isAvailable}) {
    return FlashlightState(
      isOn: isOn ?? this.isOn,
      isAvailable: isAvailable ?? this.isAvailable,
    );
  }
}
