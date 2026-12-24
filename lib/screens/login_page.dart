import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sports_link/controllers/user_provider.dart';
import 'package:sports_link/screens/main_page_1.dart';
import 'package:sports_link/styles/carouselbg.dart';
import 'package:sports_link/styles/styles_btn.dart';

/// Ecrã de Login e Registo
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  
  // Controllers para Login
  final _loginEmailController = TextEditingController();
  final _loginPasswordController = TextEditingController();
  
  // Controllers para Registo
  final _registerNameController = TextEditingController();
  final _registerEmailController = TextEditingController();
  final _registerPasswordController = TextEditingController();
  final _registerConfirmPasswordController = TextEditingController();
  final _registerPhoneController = TextEditingController();
  final _registerBirthDateController = TextEditingController();
  
  bool _obscurePassword = true;
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _loginEmailController.dispose();
    _loginPasswordController.dispose();
    _registerNameController.dispose();
    _registerEmailController.dispose();
    _registerPasswordController.dispose();
    _registerConfirmPasswordController.dispose();
    _registerPhoneController.dispose();
    _registerBirthDateController.dispose();
    super.dispose();
  }

  Future<void> _handleLogin() async {
    final userProvider = context.read<UserProvider>();
    
    final success = await userProvider.login(
      _loginEmailController.text.trim(),
      _loginPasswordController.text,
    );
    
    if (success && mounted && userProvider.userId != null) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => MainPage1(id: userProvider.userId!)),
      );
    } else if (mounted && userProvider.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(userProvider.error!),
          backgroundColor: Colors.red,
        ),
      );
      userProvider.clearError();
    }
  }

  Future<void> _handleRegister() async {
    if (_registerPasswordController.text != _registerConfirmPasswordController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('As passwords não coincidem'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    
    if (_selectedDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecione a data de nascimento'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    
    final userProvider = context.read<UserProvider>();
    
    final success = await userProvider.register(
      nome: _registerNameController.text.trim(),
      email: _registerEmailController.text.trim(),
      password: _registerPasswordController.text,
      dataNascimento: _selectedDate!.toIso8601String().split('T')[0],
      numTele: _registerPhoneController.text.isNotEmpty 
          ? _registerPhoneController.text.trim() 
          : null,
    );
    
    if (success && mounted && userProvider.userId != null) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => MainPage1(id: userProvider.userId!)),
      );
    } else if (mounted && userProvider.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(userProvider.error!),
          backgroundColor: Colors.red,
        ),
      );
      userProvider.clearError();
    }
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().subtract(const Duration(days: 6570)), // ~18 anos
      firstDate: DateTime(1940),
      lastDate: DateTime.now(),
    );
    
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _registerBirthDateController.text = 
            '${picked.day}/${picked.month}/${picked.year}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          // Background carousel
          const Positioned.fill(
            child: Carouselbg(),
          ),
          // Content
          SafeArea(
            bottom: true,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: Column(
                children: [
                  const SizedBox(height: 60),
                  // Logo
                  Image.asset(
                    'img/SPORTSLINK.png',
                    height: 50,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) => const Text(
                      'SPORTSLINK',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                        letterSpacing: 3,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Never play alone',
                    style: TextStyle(
                      color: Color.fromARGB(200, 255, 255, 255),
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.5,
                    ),
                  ),
                  const SizedBox(height: 40),
                  // Tabs
                  Container(
                    decoration: BoxDecoration(
                      color: const Color.fromARGB(120, 0, 0, 0),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: TabBar(
                      controller: _tabController,
                      indicator: BoxDecoration(
                        color: Colors.orange,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      labelColor: Colors.black,
                      unselectedLabelColor: Colors.orange,
                      dividerColor: Colors.transparent,
                      indicatorSize: TabBarIndicatorSize.tab,
                      splashFactory: NoSplash.splashFactory,
                      overlayColor: WidgetStateProperty.all(Colors.transparent),
                      tabs: const [
                        Tab(text: 'Login'),
                        Tab(text: 'Registar'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30),
                  // Tab Views with slide animation
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      physics: const BouncingScrollPhysics(),
                      children: [
                        _buildLoginForm(),
                        _buildRegisterForm(),
                      ],
                    ),
                  ),
                  // Footer inside SafeArea
                  const Padding(
                    padding: EdgeInsets.only(top: 10, bottom: 20),
                    child: Text(
                      '© 2025 All rights reserved to PAULO&RAFAEL - IHC',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: Column(
        children: [
          _buildTextField(
            controller: _loginEmailController,
            hint: 'Email',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 16),
          _buildTextField(
            controller: _loginPasswordController,
            hint: 'Password',
            icon: Icons.lock_outline,
            obscure: _obscurePassword,
            suffixIcon: IconButton(
              icon: Icon(
                _obscurePassword ? Icons.visibility_off : Icons.visibility,
                color: Colors.white54,
              ),
              onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
            ),
          ),
          const SizedBox(height: 30),
          Consumer<UserProvider>(
            builder: (context, userProvider, _) {
              return SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: userProvider.isLoading ? null : _handleLogin,
                  style: customButtonStyleForms(context),
                  child: userProvider.isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'Entrar',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildRegisterForm() {
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 30),
      child: Column(
        children: [
          _buildTextField(
            controller: _registerNameController,
            hint: 'Nome completo',
            icon: Icons.person_outline,
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: _registerEmailController,
            hint: 'Email',
            icon: Icons.email_outlined,
            keyboardType: TextInputType.emailAddress,
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: _registerPhoneController,
            hint: 'Telefone (opcional)',
            icon: Icons.phone_outlined,
            keyboardType: TextInputType.phone,
          ),
          const SizedBox(height: 12),
          GestureDetector(
            onTap: _selectDate,
            child: AbsorbPointer(
              child: _buildTextField(
                controller: _registerBirthDateController,
                hint: 'Data de nascimento',
                icon: Icons.calendar_today_outlined,
              ),
            ),
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: _registerPasswordController,
            hint: 'Password',
            icon: Icons.lock_outline,
            obscure: true,
          ),
          const SizedBox(height: 12),
          _buildTextField(
            controller: _registerConfirmPasswordController,
            hint: 'Confirmar password',
            icon: Icons.lock_outline,
            obscure: true,
          ),
          const SizedBox(height: 24),
          Consumer<UserProvider>(
            builder: (context, userProvider, _) {
              return SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: userProvider.isLoading ? null : _handleRegister,
                  style: customButtonStyleForms(context),
                  child: userProvider.isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                          'Criar conta',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              );
            },
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    bool obscure = false,
    Widget? suffixIcon,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      obscureText: obscure,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white),
      cursorColor: Colors.white,
      decoration: inputDecoration(
        labelText: hint,
      ).copyWith(
        prefixIcon: Icon(icon, color: Colors.white54),
        suffixIcon: suffixIcon,
      ),
    );
  }
}
