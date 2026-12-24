import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:sports_link/controllers/user_provider.dart';
import 'package:sports_link/widgets/estados.dart';
import 'package:sports_link/widgets/formulario.dart';
import 'package:sports_link/widgets/logotipo.dart';

/// Same rules as the server. Returns what is missing, or null.
String? erroDaPassword(String password) {
  if (password.length < 8) return 'Usa pelo menos 8 caracteres';
  if (!password.contains(RegExp('[A-Z]'))) return 'Falta uma letra maiúscula';
  if (!password.contains(RegExp('[a-z]'))) return 'Falta uma letra minúscula';
  if (!password.contains(RegExp(r'\d'))) return 'Falta um algarismo';
  if (!password.contains(RegExp(r'[^\p{L}\p{N}\s]', unicode: true))) {
    return 'Falta um símbolo, por exemplo ! ou -';
  }
  return null;
}

String? _erroDoEmail(String? texto) =>
    RegExp(r'^\S+@\S+\.\S+$').hasMatch((texto ?? '').trim()) ? null : 'Indica um email válido';

/// Login and registration.
class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 2,
    child: Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('img/relvado.jpg'),
            fit: BoxFit.cover,
            colorFilter: ColorFilter.mode(Color(0xBF000000), BlendMode.darken),
          ),
        ),
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 480),
              child: Column(
                children: [
                  const SizedBox(height: 40),
                  const Logotipo(altura: 30),
                  const SizedBox(height: 12),
                  Text(
                    'Reserva campos e encontra quem jogue contigo.',
                    style: Theme.of(context).textTheme.bodyLarge,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 24),
                  const TabBar(tabs: [Tab(text: 'Entrar'), Tab(text: 'Registar')]),
                  const Expanded(child: TabBarView(children: [_Entrar(), _Registar()])),
                ],
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _Entrar extends StatefulWidget {
  const _Entrar();

  @override
  State<_Entrar> createState() => _EntrarState();
}

class _EntrarState extends State<_Entrar> with AutomaticKeepAliveClientMixin {
  final _form = GlobalKey<FormularioState>();
  final _email = TextEditingController();
  final _password = TextEditingController();

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    if (!_form.currentState!.validar()) return;
    final erro = await context.read<UserProvider>().login(_email.text.trim(), _password.text);
    if (erro != null && mounted) avisar(context, erro);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Formulario(
      key: _form,
      child: AutofillGroup(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              decoration: const InputDecoration(labelText: 'Email'),
              validator: _erroDoEmail,
            ),
            const SizedBox(height: 16),
            _CampoPassword(
              controlador: _password,
              autofill: AutofillHints.password,
              terminar: _entrar,
              validar: (t) => (t ?? '').isEmpty ? 'Escreve a password' : null,
            ),
            const SizedBox(height: 24),
            _BotaoEnviar(texto: 'Entrar', enviar: _entrar),
          ],
        ),
      ),
    );
  }
}

class _Registar extends StatefulWidget {
  const _Registar();

  @override
  State<_Registar> createState() => _RegistarState();
}

class _RegistarState extends State<_Registar> with AutomaticKeepAliveClientMixin {
  final _form = GlobalKey<FormularioState>();
  final _nome = TextEditingController();
  final _email = TextEditingController();
  final _telefone = TextEditingController();
  final _nascimento = TextEditingController();
  final _password = TextEditingController();
  DateTime? _data;

  @override
  bool get wantKeepAlive => true;

  @override
  void dispose() {
    for (final c in [_nome, _email, _telefone, _nascimento, _password]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _escolherData() async {
    final hoje = DateTime.now();
    final data = await showDatePicker(
      context: context,
      // Years first: nobody was born this month
      initialDatePickerMode: DatePickerMode.year,
      initialDate: _data ?? DateTime(hoje.year - 20, hoje.month),
      firstDate: DateTime(1920),
      lastDate: hoje,
      helpText: 'Data de nascimento',
    );
    if (data == null) return;
    _data = data;
    _nascimento.text = DateFormat('dd/MM/yyyy').format(data);
  }

  Future<void> _registar() async {
    if (!_form.currentState!.validar()) return;
    final erro = await context.read<UserProvider>().register(
      nome: _nome.text.trim(),
      email: _email.text.trim(),
      password: _password.text,
      dataNascimento: DateFormat('yyyy-MM-dd').format(_data!),
      numTele: _telefone.text.trim().isEmpty ? null : _telefone.text.trim(),
    );
    if (erro != null && mounted) avisar(context, erro);
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Formulario(
      key: _form,
      child: AutofillGroup(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            TextFormField(
              controller: _nome,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.name],
              decoration: const InputDecoration(labelText: 'Nome'),
              validator: (t) => (t ?? '').trim().length < 2 ? 'Indica o teu nome' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.email],
              decoration: const InputDecoration(labelText: 'Email'),
              validator: _erroDoEmail,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nascimento,
              readOnly: true,
              onTap: _escolherData,
              decoration: const InputDecoration(
                labelText: 'Data de nascimento',
                suffixIcon: Icon(Icons.calendar_today_outlined),
              ),
              validator: (_) => _data == null ? 'Indica a data de nascimento' : null,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _telefone,
              keyboardType: TextInputType.phone,
              textInputAction: TextInputAction.next,
              autofillHints: const [AutofillHints.telephoneNumber],
              decoration: const InputDecoration(labelText: 'Telefone (opcional)'),
            ),
            const SizedBox(height: 16),
            _CampoPassword(
              controlador: _password,
              autofill: AutofillHints.newPassword,
              ajuda: '8 caracteres ou mais, com maiúscula, minúscula, algarismo e símbolo.',
              terminar: _registar,
              validar: (t) => erroDaPassword(t ?? ''),
            ),
            const SizedBox(height: 24),
            _BotaoEnviar(texto: 'Criar conta', enviar: _registar),
          ],
        ),
      ),
    );
  }
}

/// Password that can be shown, which replaces typing it twice.
class _CampoPassword extends StatefulWidget {
  final TextEditingController controlador;
  final String autofill;
  final String? ajuda;
  final VoidCallback terminar;
  final FormFieldValidator<String> validar;

  const _CampoPassword({
    required this.controlador,
    required this.autofill,
    required this.terminar,
    required this.validar,
    this.ajuda,
  });

  @override
  State<_CampoPassword> createState() => _CampoPasswordState();
}

class _CampoPasswordState extends State<_CampoPassword> {
  bool _escondida = true;

  @override
  Widget build(BuildContext context) => TextFormField(
    controller: widget.controlador,
    obscureText: _escondida,
    autofillHints: [widget.autofill],
    onFieldSubmitted: (_) => widget.terminar(),
    decoration: InputDecoration(
      labelText: 'Password',
      helperText: widget.ajuda,
      suffixIcon: IconButton(
        tooltip: _escondida ? 'Mostrar password' : 'Esconder password',
        icon: Icon(_escondida ? Icons.visibility_outlined : Icons.visibility_off_outlined),
        onPressed: () => setState(() => _escondida = !_escondida),
      ),
    ),
    validator: widget.validar,
  );
}

class _BotaoEnviar extends StatelessWidget {
  final String texto;
  final VoidCallback enviar;

  const _BotaoEnviar({required this.texto, required this.enviar});

  @override
  Widget build(BuildContext context) {
    final aTrabalhar = context.watch<UserProvider>().isLoading;
    return FilledButton(
      onPressed: aTrabalhar ? null : enviar,
      child:
          aTrabalhar
              ? const SizedBox.square(
                dimension: 20,
                child: CircularProgressIndicator(strokeWidth: 2, semanticsLabel: 'A enviar'),
              )
              : Text(texto),
    );
  }
}
