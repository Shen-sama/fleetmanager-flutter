import 'package:flutter/material.dart';

void main() {
  runApp(const FleetManagerApp());
}

class FleetManagerApp extends StatelessWidget {
  const FleetManagerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FleetManager 2026',
      theme: ThemeData(
        primarySwatch: Colors.blue,
        scaffoldBackgroundColor: Colors.grey[100],
      ),
      home: const FleetManagerPage(),
    );
  }
}

// ==========================================
// PARTE 1: O Modelo de Dados
// ==========================================
class Veiculo {
  String modelo;
  double valor;
  bool isAlugado;

  Veiculo({required this.modelo, required this.valor, this.isAlugado = false});
}

// ==========================================
// PARTE 2 e 3: A Interface e Lógica
// ==========================================
class FleetManagerPage extends StatefulWidget {
  const FleetManagerPage({super.key});

  @override
  State<FleetManagerPage> createState() => _FleetManagerPageState();
}

class _FleetManagerPageState extends State<FleetManagerPage> {
  final TextEditingController _modeloController = TextEditingController();
  final TextEditingController _valorController = TextEditingController();

  List<Veiculo> frota = [];
  List<Veiculo> frotaExibida = [];

  // Variável para saber qual filtro está ativo
  String filtroAtual = 'Todos';

  void _cadastrarVeiculo() {
    final String modelo = _modeloController.text.trim();
    final double valor =
        double.tryParse(_valorController.text.replaceAll(',', '.')) ?? 0.0;

    if (modelo.isEmpty || valor <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preencha os dados corretamente!')),
      );
      return;
    }

    setState(() {
      frota.add(Veiculo(modelo: modelo, valor: valor));
      _aplicarFiltroAtual(); // Atualiza a lista mantendo o filtro selecionado
    });

    // REQUISITOS DE ENTREGA (Console)
    print("\n--- FROTA ATUALIZADA ---");
    frota.forEach((veiculo) {
      print("Modelo: ${veiculo.modelo} | Valor: R\$ ${veiculo.valor}");
    });

    Veiculo veiculo50k = frota.firstWhere(
      (veiculo) => veiculo.valor == 50000.0,
      orElse: () => Veiculo(modelo: "Nenhum", valor: 0),
    );
    if (veiculo50k.valor != 0) {
      print("🎯 Veículo de R\$ 50.000 encontrado: ${veiculo50k.modelo}");
    }

    bool todosTemNome = frota.every((veiculo) => veiculo.modelo.isNotEmpty);
    print("✅ Todos possuem nome? $todosTemNome");

    _modeloController.clear();
    _valorController.clear();
    FocusScope.of(context).unfocus();
  }

  // --- LÓGICA DE FILTROS ---
  void _aplicarFiltroAtual() {
    if (filtroAtual == 'Disponíveis') {
      frotaExibida = frota.where((veiculo) => !veiculo.isAlugado).toList();
    } else if (filtroAtual == 'Ordenar') {
      frotaExibida = List.from(frota)
        ..sort((a, b) => a.valor.compareTo(b.valor));
    } else {
      frotaExibida = List.from(frota);
    }
  }

  void _mudarFiltro(String novoFiltro) {
    setState(() {
      filtroAtual = novoFiltro;
      _aplicarFiltroAtual();
    });
  }

  // --- LÓGICA DE CLIQUE (ALUGAR/DEVOLVER) ---
  void _alternarStatusVeiculo(Veiculo veiculo) {
    setState(() {
      veiculo.isAlugado = !veiculo.isAlugado; // Inverte o status
      _aplicarFiltroAtual(); // Reorganiza a lista caso o filtro "Disponíveis" esteja ativo
    });
  }

  @override
  Widget build(BuildContext context) {
    double valorTotalFrota = frota.fold(
      0.0,
      (soma, veiculo) => soma + veiculo.valor,
    );
    bool temVeiculoCaro = frota.any((veiculo) => veiculo.valor > 100000.0);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'FleetManager 2026',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(
          0xFF1E3A8A,
        ), // Azul mais escuro e profissional
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- FORMULÁRIO COM DECORATION ---
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 10,
                    offset: Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  TextField(
                    controller: _modeloController,
                    decoration: InputDecoration(
                      labelText: 'Modelo do Veículo',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _valorController,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Valor (R\$)',
                      prefixText: 'R\$ ',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _cadastrarVeiculo,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF1E3A8A),
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      'Cadastrar Veículo',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // --- BOTÕES DE FILTRO ---
            Row(
              children: [
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _mudarFiltro('Disponíveis'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: filtroAtual == 'Disponíveis'
                          ? Colors.blueAccent
                          : Colors.white,
                      foregroundColor: filtroAtual == 'Disponíveis'
                          ? Colors.white
                          : Colors.black87,
                    ),
                    child: const Text(
                      'Disponíveis',
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _mudarFiltro('Ordenar'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: filtroAtual == 'Ordenar'
                          ? Colors.blueAccent
                          : Colors.white,
                      foregroundColor: filtroAtual == 'Ordenar'
                          ? Colors.white
                          : Colors.black87,
                    ),
                    child: const Text(
                      'Mais Baratos',
                      style: TextStyle(fontSize: 13),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => _mudarFiltro('Todos'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: filtroAtual == 'Todos'
                          ? Colors.blueAccent
                          : Colors.white,
                      foregroundColor: filtroAtual == 'Todos'
                          ? Colors.white
                          : Colors.black87,
                    ),
                    child: const Text('Todos', style: TextStyle(fontSize: 13)),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // --- INDICADORES FINANCEIROS ---
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.blue.shade200, width: 2),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        "Valor Total da Frota",
                        style: TextStyle(color: Colors.black54, fontSize: 12),
                      ),
                      Text(
                        "R\$ ${valorTotalFrota.toStringAsFixed(2)}",
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                          color: Color(0xFF1E3A8A),
                        ),
                      ),
                    ],
                  ),
                  if (temVeiculoCaro)
                    const Tooltip(
                      message:
                          'Atenção: Há veículos de alto valor (>100k) na frota!',
                      child: Icon(
                        Icons.warning_rounded,
                        color: Colors.redAccent,
                        size: 32,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // --- LISTAGEM DE VEÍCULOS COM DECORATION ---
            const Text(
              "Veículos Cadastrados (Toque para alugar)",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 10),
            Expanded(
              child: frotaExibida.isEmpty
                  ? const Center(child: Text("Nenhum veículo encontrado."))
                  : ListView.builder(
                      itemCount: frotaExibida.length,
                      itemBuilder: (context, index) {
                        final veiculo = frotaExibida[index];

                        // Envolvendo com GestureDetector para detectar o toque
                        return GestureDetector(
                          onTap: () => _alternarStatusVeiculo(veiculo),
                          child: Container(
                            margin: const EdgeInsets.only(bottom: 12),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(15),
                              boxShadow: const [
                                BoxShadow(
                                  color: Colors.black12,
                                  blurRadius: 6,
                                  offset: Offset(0, 3),
                                ),
                              ],
                              border: Border.all(
                                color: veiculo.isAlugado
                                    ? Colors.redAccent
                                    : Colors.green,
                                width: 2,
                              ),
                            ),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: veiculo.isAlugado
                                    ? Colors.red.shade50
                                    : Colors.green.shade50,
                                child: Icon(
                                  Icons.directions_car_rounded,
                                  color: veiculo.isAlugado
                                      ? Colors.redAccent
                                      : Colors.green,
                                ),
                              ),
                              title: Text(
                                veiculo.modelo,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              subtitle: Text(
                                "R\$ ${veiculo.valor.toStringAsFixed(2)}",
                              ),
                              trailing: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: veiculo.isAlugado
                                      ? Colors.redAccent
                                      : Colors.green,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  veiculo.isAlugado ? "ALUGADO" : "LIVRE",
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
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
