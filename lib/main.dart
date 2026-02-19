import 'package:flutter/material.dart';
import 'home_page.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Contactos Quito',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
        useMaterial3: true,
      ),
      home: const LoginPage(),
    );
  }
}

// ESTE WRAPPER AHORA ES UN CONTAINER PARA NO TAPAR LA IMAGEN
class BackgroundWrapper extends StatelessWidget {
  final Widget child;
  const BackgroundWrapper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return Material( // Provee el contexto material necesario para inputs y botones
      child: Stack(
        children: [
          // 1. Imagen de fondo
          Container(
            decoration: const BoxDecoration(
              image: DecorationImage(
                image: AssetImage("assets/fondo.jpg"),
                fit: BoxFit.cover,
              ),
            ),
          ),
          // 2. Filtro oscuro para legibilidad (30% de opacidad)
          Container(color: Colors.black.withValues(alpha: 0.3)),
          // 3. Contenido de la pantalla
          SafeArea(child: child),
        ],
      ),
    );
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final userCtrl = TextEditingController();
  final passCtrl = TextEditingController();

  void login() {
    if (userCtrl.text == "admin" && passCtrl.text == "1234") {
      Navigator.pushReplacement(
        context, 
        MaterialPageRoute(builder: (c) => const HomePage())
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Credenciales incorrectas (admin/1234)"),
          backgroundColor: Colors.redAccent,
        )
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Usamos el wrapper para que la pantalla de login tenga la imagen
    return BackgroundWrapper(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.contact_phone, size: 80, color: Colors.white),
            const SizedBox(height: 20),
            const Text(
              "AGENDA QUITO", 
              style: TextStyle(
                color: Colors.white, 
                fontSize: 28, 
                fontWeight: FontWeight.bold,
                letterSpacing: 2
              )
            ),
            const SizedBox(height: 40),
            TextField(
              controller: userCtrl, 
              decoration: InputDecoration(
                filled: true, 
                fillColor: Colors.white.withValues(alpha: 0.9), 
                hintText: "Usuario",
                prefixIcon: const Icon(Icons.person),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))
              )
            ),
            const SizedBox(height: 15),
            TextField(
              controller: passCtrl, 
              obscureText: true, 
              decoration: InputDecoration(
                filled: true, 
                fillColor: Colors.white.withValues(alpha: 0.9), 
                hintText: "Clave",
                prefixIcon: const Icon(Icons.lock),
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(10))
              )
            ),
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: login, 
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blueAccent,
                foregroundColor: Colors.white,
                minimumSize: const Size(double.infinity, 55),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
              ),
              child: const Text("INICIAR SESIÓN", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
          ],
        ),
      ),
    );
  }
}