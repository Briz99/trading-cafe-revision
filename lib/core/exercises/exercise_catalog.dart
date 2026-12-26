import 'package:trading_cafe_revision/core/exercises/exercise_generator.dart';
import 'package:trading_cafe_revision/core/exercises/generators/basis_change_generator.dart';
import 'package:trading_cafe_revision/core/exercises/generators/cash_flow_hedge_generator.dart';
import 'package:trading_cafe_revision/core/exercises/generators/differential_sale_generator.dart';
import 'package:trading_cafe_revision/core/exercises/generators/fair_value_hedge_generator.dart';
import 'package:trading_cafe_revision/core/exercises/generators/futures_result_generator.dart';
import 'package:trading_cafe_revision/core/exercises/generators/hedge_setup_generator.dart';
import 'package:trading_cafe_revision/core/exercises/generators/hedged_stock_mtm_generator.dart';
import 'package:trading_cafe_revision/core/exercises/generators/margin_bridge_generator.dart';
import 'package:trading_cafe_revision/core/exercises/generators/roll_generator.dart';
import 'package:trading_cafe_revision/core/exercises/generators/ugx_conversion_generator.dart';
import 'package:trading_cafe_revision/core/exercises/generators/variation_margin_generator.dart';

/// Every calculation exercise in the app, in lesson order.
const List<ExerciseGenerator> exerciseCatalog = [
  UgxConversionGenerator(),
  HedgeSetupGenerator(),
  FuturesResultGenerator(),
  BasisChangeGenerator(),
  DifferentialSaleGenerator(),
  RollGenerator(),
  HedgedStockMtmGenerator(),
  VariationMarginGenerator(),
  FairValueHedgeGenerator(),
  CashFlowHedgeGenerator(),
  MarginBridgeGenerator(),
];
