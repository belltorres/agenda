import 'package:flutter/material.dart';
import 'database_helper.dart';
import 'main.dart'; // Para usar BackgroundWrapper

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final dbHelper = DatabaseHelper();
  List<Map<String, dynamic>> contactos = [];
  String filtro = "";

  @override
  void initState() {
    super.initState();
    _refreshContactos();
  }

  void _refreshContactos() async {
    final data = await dbHelper.getContactos(filtro);
    setState(() {
      contactos = data;
    });
  }

  void _mostrarFormulario(int? id, {Map<String, dynamic>? contacto}) {
    final nomCtrl = TextEditingController(text: contacto?['nombre'] ?? '');
    final telCtrl = TextEditingController(text: contacto?['telefono'] ?? '');
    final mailCtrl = TextEditingController(text: contacto?['email'] ?? '');
    final empCtrl = TextEditingController(text: contacto?['empresa'] ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(id == null ? "Nuevo Contacto" : "Editar Contacto"),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nomCtrl, decoration: const InputDecoration(labelText: "Nombres")),
              TextField(controller: telCtrl, decoration: const InputDecoration(labelText: "Teléfono"), keyboardType: TextInputType.phone),
              TextField(controller: mailCtrl, decoration: const InputDecoration(labelText: "Email")),
              TextField(controller: empCtrl, decoration: const InputDecoration(labelText: "Empresa")),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancelar")),
          ElevatedButton(
            onPressed: () async {
              final datos = {
                'nombre': nomCtrl.text,
                'telefono': telCtrl.text,
                'email': mailCtrl.text,
                'empresa': empCtrl.text,
              };
              if (id == null) {
                await dbHelper.insert(datos);
              } else {
                final datosUpdate = Map<String, dynamic>.from(datos);
                datosUpdate['id'] = id;
                await dbHelper.update(datosUpdate);
              }
              _refreshContactos();
              if (mounted) Navigator.pop(context);
            },
            child: const Text("Guardar"),
          )
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // IMPORTANTE: El Scaffold debe estar FUERA del BackgroundWrapper para que el botón flote
    return Scaffold(
      extendBodyBehindAppBar: true, // Permite que el fondo suba hasta arriba
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.blueAccent,
        onPressed: () => _mostrarFormulario(null), // BOTÓN PARA CREAR NUEVO
        child: const Icon(Icons.add, color: Colors.white),
      ),
      body: BackgroundWrapper(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 20),
              child: TextField(
                onChanged: (val) {
                  filtro = val;
                  _refreshContactos();
                },
                style: const TextStyle(color: Colors.black),
                decoration: InputDecoration(
                  filled: true,
                  fillColor: Colors.white.withValues(alpha: 0.9),
                  hintText: "Buscar contacto...",
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(15))
                ),
              ),
            ),
            Expanded(
              child: ListView.builder(
                itemCount: contactos.length,
                itemBuilder: (c, i) => Card(
                  color: Colors.white.withValues(alpha: 0.85),
                  margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 6),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  child: ListTile(
                    title: Text(contactos[i]['nombre'], style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text("${contactos[i]['empresa']} \nTel: ${contactos[i]['telefono']}"),
                    isThreeLine: true,
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit, color: Colors.blue),
                          onPressed: () => _mostrarFormulario(contactos[i]['id'], contacto: contactos[i]),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () async {
                            await dbHelper.delete(contactos[i]['id']);
                            _refreshContactos();
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}