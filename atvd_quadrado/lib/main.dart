import 'dart:math';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mudando a Cor',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Cor inicial do quadrado
  Color corQuadrado = Colors.blue;

  // Função para gerar cor aleatória
  void mudarCor() {
    Random random = Random();

    setState(() {
      corQuadrado = Color.fromARGB(
        255,
        random.nextInt(256), // Vermelho
        random.nextInt(256), // Verde
        random.nextInt(256), // Azul
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mudando a Cor'),
        backgroundColor: Colors.blue,
      ),

      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Quadrado
            Container(width: 120, height: 120, color: corQuadrado),

            const SizedBox(height: 20),

            // Botão
            ElevatedButton(
              onPressed: mudarCor,
              child: const Text('Mudar a Cor'),
            ),
          ],
        ),
      ),
    );
  }
}
