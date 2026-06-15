class DataPoint {
  double time;
  double volume;

  DataPoint({this.time = 0.0, this.volume = 0.0});
}

class FiltrationParams {
  double pressureDrop;
  double viscosity;
  double area;
  double solidDensity;
  double liquidDensity;
  double solidFraction;
  double wetCakeMass;
  double dryCakeMass;

  FiltrationParams({
    this.pressureDrop = 0.0,
    this.viscosity = 0.0,
    this.area = 0.0,
    this.solidDensity = 0.0,
    this.liquidDensity = 0.0,
    this.solidFraction = 0.0,
    this.wetCakeMass = 0.0,
    this.dryCakeMass = 0.0,
  });
}

class FiltrationResult {
  final double slope;
  final double intercept;
  final double specificCakeResistance;
  final double mediumResistance;
  final double correlationCoefficient;
  final double cakePorosity;
  final double specificSurfaceArea;
  final double permeability;
  final List<MapEntry<double, double>> tOverVData;

  FiltrationResult({
    this.slope = 0.0,
    this.intercept = 0.0,
    this.specificCakeResistance = 0.0,
    this.mediumResistance = 0.0,
    this.correlationCoefficient = 0.0,
    this.cakePorosity = 0.0,
    this.specificSurfaceArea = 0.0,
    this.permeability = 0.0,
    this.tOverVData = const [],
  });
}
