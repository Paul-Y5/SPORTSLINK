import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:provider/provider.dart';
import 'package:sports_link/controllers/localizacao.dart';
import 'package:sports_link/controllers/navegacao.dart';
import 'package:sports_link/controllers/user_provider.dart';
import 'package:sports_link/screens/login_page.dart';
import 'package:sports_link/screens/principal.dart';
import 'package:sports_link/services/api_service.dart';
import 'package:sports_link/styles/tema.dart';
import 'package:sports_link/widgets/estados.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('pt_PT');
  runApp(const Fornecedores(child: MyApp()));
}

/// State shared by the whole app.
class Fornecedores extends StatelessWidget {
  final Widget child;
  final UserProvider? utilizador;

  const Fornecedores({super.key, required this.child, this.utilizador});

  @override
  Widget build(BuildContext context) => MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => utilizador ?? UserProvider()),
      ChangeNotifierProvider(create: (_) => Localizacao()),
      ChangeNotifierProvider(create: (_) => Navegacao()),
    ],
    child: child,
  );
}

class MyApp extends StatelessWidget {
  final Widget home;

  const MyApp({super.key, this.home = const AuthWrapper()});

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'SPORTSLINK',
    debugShowCheckedModeBanner: false,
    locale: const Locale('pt', 'PT'),
    supportedLocales: const [Locale('pt', 'PT')],
    localizationsDelegates: GlobalMaterialLocalizations.delegates,
    theme: temaSportslink,
    home: home,
  );
}

/// Shows the login or the app, depending on the session.
class AuthWrapper extends StatefulWidget {
  const AuthWrapper({super.key});

  @override
  State<AuthWrapper> createState() => _AuthWrapperState();
}

class _AuthWrapperState extends State<AuthWrapper> {
  late final UserProvider _utilizador = context.read<UserProvider>();
  bool _aCarregar = true;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _utilizador.addListener(_sessaoMudou);
    _continuar();
  }

  @override
  void dispose() {
    _utilizador.removeListener(_sessaoMudou);
    super.dispose();
  }

  /// When the session ends, no screen of the previous user may stay on top of the login.
  void _sessaoMudou() {
    if (_utilizador.user != null || !mounted) return;
    context.read<Navegacao>().value = Separador.inicio;
    Navigator.of(context).popUntil((rota) => rota.isFirst);
  }

  Future<void> _continuar() async {
    setState(() {
      _aCarregar = true;
      _erro = null;
    });
    try {
      await _utilizador.continuarSessao();
    } catch (e) {
      _erro = mensagemDeErro(e);
    }
    if (mounted) setState(() => _aCarregar = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_aCarregar) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (context.watch<UserProvider>().user != null) return const Principal();
    if (_erro != null) {
      return Scaffold(body: Center(child: EstadoErro(mensagem: _erro!, repetir: _continuar)));
    }
    return const LoginPage();
  }
}
