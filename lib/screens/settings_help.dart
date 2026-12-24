import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sports_link/controllers/user_provider.dart';
import 'package:sports_link/services/api_service.dart';
import 'package:sports_link/widgets/estados.dart';

class DefinicoesPage extends StatelessWidget {
  const DefinicoesPage({super.key});

  Future<void> _eliminar(BuildContext context) async {
    final sim = await confirmar(
      context,
      titulo: 'Eliminar a conta?',
      texto: 'As tuas reservas, partidas e amigos são apagados. Não é possível desfazer.',
      acao: 'Eliminar conta',
      recusar: 'Manter conta',
    );
    if (!sim || !context.mounted) return;
    try {
      await context.read<UserProvider>().deleteAccount();
    } catch (e) {
      if (context.mounted) avisar(context, mensagemDeErro(e));
    }
  }

  @override
  Widget build(BuildContext context) {
    final perigo = Theme.of(context).colorScheme.error;
    return Scaffold(
      appBar: AppBar(title: const Text('Definições')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.mail_outline),
            title: const Text('Conta'),
            subtitle: Text(context.watch<UserProvider>().user?.email ?? ''),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Sobre a app'),
            onTap:
                () => showAboutDialog(
                  context: context,
                  applicationName: 'SPORTSLINK',
                  applicationVersion: '1.0.0',
                  applicationIcon: Image.asset('img/LOGO1.png', width: 48),
                  applicationLegalese:
                      '© 2025 All rights reserved to PAULO&RAFAEL - IHC\n\n'
                      'Mapas: © OpenStreetMap contributors\n'
                      'Meteorologia: Open-Meteo.com',
                ),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout),
            title: const Text('Terminar sessão'),
            onTap: () => context.read<UserProvider>().logout(),
          ),
          ListTile(
            leading: Icon(Icons.delete_outline, color: perigo),
            title: Text('Eliminar conta', style: TextStyle(color: perigo)),
            onTap: () => _eliminar(context),
          ),
        ],
      ),
    );
  }
}
