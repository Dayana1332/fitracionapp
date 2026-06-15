import 'dart:math';
import '../models/filtration_data.dart';

class FiltrationCalculator {
  static FiltrationResult calculate(
    List<DataPoint> dataPoints,
    FiltrationParams params,
  ) {
    final filtered = dataPoints
        .where((dp) => dp.volume > 0 && dp.time > 0)
        .toList();
    if (filtered.length < 2) return FiltrationResult();

    final tOverV = filtered.map((dp) {
      final tov = dp.time / dp.volume;
      return MapEntry(tov, dp.volume);
    }).toList();

    final n = tOverV.length;
    final sumX = tOverV.fold(0.0, (s, e) => s + e.value);
    final sumY = tOverV.fold(0.0, (s, e) => s + e.key);
    final sumXY = tOverV.fold(0.0, (s, e) => s + e.key * e.value);
    final sumX2 = tOverV.fold(0.0, (s, e) => s + e.value * e.value);
    final sumY2 = tOverV.fold(0.0, (s, e) => s + e.key * e.key);

    final slope = (n * sumXY - sumX * sumY) / (n * sumX2 - sumX * sumX);
    final intercept = (sumY - slope * sumX) / n;

    final rNum = n * sumXY - sumX * sumY;
    final rDen = sqrt((n * sumX2 - sumX * sumX) * (n * sumY2 - sumY * sumY));
    final r = rDen != 0 ? rNum / rDen : 0.0;

    final gc = 1.0;
    final dp = params.pressureDrop;
    final mu = params.viscosity;
    final a = params.area;

    final alpha = (mu > 0 && a > 0 && dp > 0)
        ? slope * a * a * dp * gc / mu
        : 0.0;

    final rm = (mu > 0 && a > 0 && dp > 0)
        ? intercept * a * dp * gc / mu
        : 0.0;

    final m = params.dryCakeMass > 0
        ? params.wetCakeMass / params.dryCakeMass
        : 0.0;

    final ps = params.solidDensity;
    final rho = params.liquidDensity;

    final porosity = (m > 1 && ps > 0)
        ? 1.0 - (m - 1) * rho / ((m - 1) * rho + ps)
        : 0.0;

    final so = (porosity > 0 && porosity < 1 && alpha > 0)
        ? sqrt((5.0 * porosity * ps * (1 - porosity)) /
            (alpha * pow(1 - porosity, 3)))
        : 0.0;

    final permK = (alpha > 0 && ps > 0 && porosity > 0)
        ? pow(porosity, 3) /
            (alpha * ps * (1 - porosity) * 5.0 * pow(1 - porosity, 2))
        : 0.0;

    return FiltrationResult(
      slope: slope,
      intercept: intercept,
      specificCakeResistance: alpha,
      mediumResistance: rm,
      correlationCoefficient: r,
      cakePorosity: porosity,
      specificSurfaceArea: so,
      permeability: permK,
      tOverVData: tOverV,
    );
  }
}
