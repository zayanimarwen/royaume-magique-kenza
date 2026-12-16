/// Fournisseurs Riverpod.
library;

import 'package:flutter_riverpod/legacy.dart';

import 'app_controller.dart';

/// Contrôleur de l'application, injecté dans main() après initialisation.
final appProvider = ChangeNotifierProvider<AppController>(
  (ref) => throw UnimplementedError('appProvider doit être surchargé dans main()'),
);
