import 'package:flutter/material.dart';

// Variável global para simular o estado de autenticação. Não usar em produção.
bool isAuthenticated = false;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rotas Nomeadas Demo',
      initialRoute: '/login', // Rota inicial.

      // onGenerateRoute para controlar a criação de rotas e proteger acesso.
      onGenerateRoute: (settings) {
        // Log para debug.
        print('Acessando a rota: ${settings.name}');

        // Bloqueia rotas privadas se o usuário não estiver autenticado.
        if (!isAuthenticated && (settings.name == '/home' || settings.name == '/profile')) {
          // Redireciona para o login.
          return MaterialPageRoute(builder: (context) => const LoginPage());
        }

        // Mapeia o nome da rota para a tela correspondente.
        switch (settings.name) {
          case '/login':
            return MaterialPageRoute(builder: (context) => const LoginPage());

          case '/home':
            return MaterialPageRoute(builder: (context) => const HomePage());

          case '/profile':
          // Extrai os argumentos (Map) para a ProfilePage.
            final args = settings.arguments as Map<String, dynamic>;
            return MaterialPageRoute(
              builder: (context) => ProfilePage(userData: args),
            );

        // Rota padrão para caminhos não encontrados.
          default:
            return MaterialPageRoute(
              builder: (context) => Scaffold(
                body: Center(
                  child: Text('Página não encontrada para a rota: ${settings.name}'),
                ),
              ),
            );
        }
      },
    );
  }
}

// --- Tela 1: Rota Pública ---
class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // Controladores para ler o texto dos campos de input.
  final TextEditingController _userController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  void _login() {
    // Dados corretos para o login.
    const String correctUser = 'admin';
    const String correctPassword = '1234';

    // Verifica se o usuário e a senha inseridos correspondem aos dados corretos.
    if (_userController.text == correctUser && _passwordController.text == correctPassword) {
      setState(() {
        isAuthenticated = true; // Altera o estado para autenticado.
      });
      // Substitui a tela de login pela home, impedindo o retorno com o botão "voltar".
      Navigator.pushReplacementNamed(context, '/home');
    } else {
      // Exibe um pop-up (AlertDialog) de erro caso os dados estejam incorretos.
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Erro de Login'),
          content: const Text('Usuário ou senha inválidos. Tente novamente.'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(), // Fecha o pop-up.
              child: const Text('OK'),
            ),
          ],
        ),
      );
    }
  }

  @override
  void dispose() {
    // Limpa os controladores quando a tela for descartada para liberar memória.
    _userController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Login'),
        backgroundColor: Colors.blueGrey,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Campo de texto para o usuário.
            TextField(
              controller: _userController,
              decoration: const InputDecoration(
                labelText: 'Usuário',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.person),
              ),
              keyboardType: TextInputType.text,
            ),
            const SizedBox(height: 16),
            // Campo de texto para a senha.
            TextField(
              controller: _passwordController,
              decoration: const InputDecoration(
                labelText: 'Senha',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock),
              ),
              obscureText: true, // Esconde o texto da senha.
            ),
            const SizedBox(height: 24),
            // Texto informativo com os dados de login para teste.
            const Card(
              color: Color.fromARGB(255, 227, 242, 253),
              child: Padding(
                padding: EdgeInsets.all(8.0),
                child: Text(
                  'Use os dados abaixo para logar:\nUsuário: admin\nSenha: 1234',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.blueGrey),
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Botão de login.
            ElevatedButton(
              onPressed: _login,
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text('Entrar'),
            ),
          ],
        ),
      ),
    );
  }
}


// --- Tela 2: Rota Privada ---
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  void _navigateToProfile(BuildContext context) {
    // Mapa de dados para enviar como argumento, com dados brasileiros.
    final Map<String, dynamic> userData = {
      'nomeCompleto': 'Mariana Costa da Silva',
      'dataNascimento': '15/03/1992',
      'telefone': '+55 (11) 98765-4321', // Ex: DDD 11 (São Paulo)
      'email': 'mariana.costa@example.com.br',
    };
    // Navega para /profile com os dados do usuário.
    Navigator.pushNamed(context, '/profile', arguments: userData);
  }

  void _logout(BuildContext context) {
    isAuthenticated = false; // Altera o estado para não autenticado.
    Navigator.pushReplacementNamed(context, '/login'); // Substitui a tela home pelo login.
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Página Inicial (Privada)'),
        actions: [
          // Botão de Logout 1: Ícone na AppBar
          IconButton(
            icon: const Icon(Icons.logout),
            tooltip: 'Sair',
            onPressed: () => _logout(context),
          ),
        ],
      ),
      body: Center(
        // Adicionado um Column para empilhar os botões
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ElevatedButton(
              onPressed: () => _navigateToProfile(context),
              child: const Text('Ver Perfil com Parâmetros'),
            ),
            const SizedBox(height: 20), // Espaçamento entre os botões

            // Botão de Logout 2: Botão de texto no corpo da tela
            ElevatedButton(
              onPressed: () => _logout(context), // Reutiliza a mesma função _logout
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[700], // Cor vermelha para indicar ação de "saída"
                foregroundColor: Colors.white, // Texto branco
              ),
              child: const Text('Sair (Logout)'),
            ),
          ],
        ),
      ),
    );
  }
}

// --- Tela 3: Rota Privada com Parâmetros ---
class ProfilePage extends StatelessWidget {
  // Propriedade para receber os dados do usuário via construtor.
  final Map<String, dynamic> userData;

  const ProfilePage({super.key, required this.userData});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Perfil do Usuário (Privada)'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Exibe os dados recebidos, com um valor padrão 'N/A' caso a chave não exista.
            Text('Nome: ${userData['nomeCompleto'] ?? 'N/A'}', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            Text('Nascimento: ${userData['dataNascimento'] ?? 'N/A'}', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            Text('Telefone: ${userData['telefone'] ?? 'N/A'}', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            Text('Email: ${userData['email'] ?? 'N/A'}', style: const TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}