import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Brasileirão 2026',
      theme: ThemeData.dark(),
      home: const JogosScreen(),
    );
  }
}

class JogosScreen extends StatefulWidget {
  const JogosScreen({super.key});

  @override
  State<JogosScreen> createState() => _JogosScreenState();
}

class _JogosScreenState extends State<JogosScreen> {
  final TextEditingController controller = TextEditingController();

  List jogos = [];
  List jogosFiltrados = [];

  bool carregando = false;

  @override
  void initState() {
    super.initState();
    buscarJogos();
  }

  Future<void> buscarJogos() async {
    setState(() {
      carregando = true;
    });

    try {
      final url = Uri.parse(
        'https://www.thesportsdb.com/api/v1/json/123/eventsseason.php?id=4351&s=2026',
      );

      final response = await http.get(url);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        jogos = data['events'] ?? [];
        jogosFiltrados = jogos;
      }
    } catch (e) {
      print(e);
    }

    setState(() {
      carregando = false;
    });
  }

  void pesquisarTime(String texto) {
    setState(() {
      jogosFiltrados = jogos.where((jogo) {
        final casa = jogo['strHomeTeam'].toString().toLowerCase();

        final fora = jogo['strAwayTeam'].toString().toLowerCase();

        return casa.contains(texto.toLowerCase()) ||
            fora.contains(texto.toLowerCase());
      }).toList();
    });
  }

  Color corStatus(String status) {
    if (status == 'Match Finished') {
      return Colors.green;
    }

    if (status == 'Not Started') {
      return Colors.orange;
    }

    return Colors.blue;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Brasileirão 2026'), centerTitle: true),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: controller,
              onChanged: pesquisarTime,
              decoration: InputDecoration(
                hintText: 'Digite o nome do time...',
                prefixIcon: const Icon(Icons.search),
                filled: true,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(14),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 20),

            if (carregando)
              const Expanded(child: Center(child: CircularProgressIndicator()))
            else
              Expanded(
                child: ListView.builder(
                  itemCount: jogosFiltrados.length,
                  itemBuilder: (context, index) {
                    final jogo = jogosFiltrados[index];

                    final casa = jogo['strHomeTeam'] ?? '';
                    final fora = jogo['strAwayTeam'] ?? '';

                    final golsCasa = jogo['intHomeScore']?.toString() ?? '-';

                    final golsFora = jogo['intAwayScore']?.toString() ?? '-';

                    final data = jogo['dateEvent'] ?? '';
                    final horario = jogo['strTime'] ?? '';
                    final status = jogo['strStatus'] ?? 'Agendado';

                    return Card(
                      margin: const EdgeInsets.only(bottom: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Expanded(
                                  child: Text(
                                    casa,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),

                                Text(
                                  '$golsCasa x $golsFora',
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                Expanded(
                                  child: Text(
                                    fora,
                                    textAlign: TextAlign.end,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 14),

                            Row(
                              children: [
                                const Icon(Icons.calendar_month, size: 18),
                                const SizedBox(width: 6),
                                Text(data),
                                const SizedBox(width: 20),
                                const Icon(Icons.access_time, size: 18),
                                const SizedBox(width: 6),
                                Text(horario),
                              ],
                            ),

                            const SizedBox(height: 12),

                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 6,
                              ),
                              decoration: BoxDecoration(
                                color: corStatus(status),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text(
                                status,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
