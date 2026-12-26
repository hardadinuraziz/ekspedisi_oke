import 'package:firebase_core/firebase_core.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sarana_hijau/data/repositories/logistics_repository.dart';
import 'package:sarana_hijau/domain/models/logistics_models.dart';
import 'package:sarana_hijau/firebase_options.dart';
import 'package:sarana_hijau/ui/core/theme/app_theme.dart';
import 'package:sarana_hijau/ui/features/recipient/recipient_tracking_view.dart';
import 'package:sarana_hijau/ui/features/shell/app_shell.dart';
import 'package:sarana_hijau/ui/state/app_view_model.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (_) {
    // Allow running in offline/local mode if Firebase initialization fails
  }

  final repository = LogisticsRepository();
  final viewModel = AppViewModel(repository: repository);
  runApp(SaranaHijauApp(viewModel: viewModel));
}

class SaranaHijauApp extends StatelessWidget {
  const SaranaHijauApp({super.key, required this.viewModel});

  final AppViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sarana Hijau — Ekspedisi Logistik',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      initialRoute: '/',
      onGenerateRoute: (settings) {
        final name = settings.name ?? '/';
        if (name.startsWith('/track')) {
          final segments = name.split('/').where((s) => s.isNotEmpty).toList();
          final orderId = segments.length > 1 ? segments[1] : null;
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => RecipientTrackingView(
              viewModel: viewModel,
              orderId: orderId,
            ),
          );
        }
        if (name.startsWith('/driver')) {
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => AppShell(
              viewModel: viewModel,
              portalRole: AppRole.vendor,
            ),
          );
        }
        if (name.startsWith('/admin')) {
          return MaterialPageRoute<void>(
            settings: settings,
            builder: (_) => AppShell(
              viewModel: viewModel,
              portalRole: AppRole.admin,
            ),
          );
        }
        return MaterialPageRoute<void>(
          settings: settings,
          builder: (_) => AppShell(
            viewModel: viewModel,
            portalRole: AppRole.customer,
          ),
        );
      },
    );
  }
}
