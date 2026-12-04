import 'package:flutter/material.dart';
import '../services/api_service.dart';

class TelaCadastroRonda extends StatefulWidget {
  final String nome;
  final String dataNascimento;
  final String cpf;
  final String telefone;
  final String senha;

  const TelaCadastroRonda({
    super.key,
    required this.nome,
    required this.dataNascimento,
    required this.cpf,
    required this.telefone,
    required this.senha,
  });

  @override
  State<TelaCadastroRonda> createState() => _TelaCadastroRondaState();
}

class _TelaCadastroRondaState extends State<TelaCadastroRonda> {
  final cepController = TextEditingController();
  final estadoController = TextEditingController();
  final cidadeController = TextEditingController();

  String? bairroSelecionado;
  String? ruaSelecionada;

  @override
  void dispose() {
    cepController.dispose();
    estadoController.dispose();
    cidadeController.dispose();
    super.dispose();
  }

  void proximaEtapa() {
    if (cepController.text.trim().isEmpty ||
        estadoController.text.trim().isEmpty ||
        cidadeController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preencha o CEP, estado e cidade.')),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Dados pessoais e da ronda preenchidos. '
          'O envio será conectado ao backend.',
        ),
      ),
    );
  }

  List<String> bairros = [];
  List<Map<String, dynamic>> ruas = [];

  String? comunidadeIdSelecionada;

  bool carregandoBairros = false;
  bool carregandoRuas = false;

  @override
  void initState() {
    super.initState();
    carregarBairros();
  }

  Future<void> carregarBairros() async {
    setState(() {
      carregandoBairros = true;
    });

    try {
      final resultado = await ApiService.buscarBairros();

      if (!mounted) return;

      setState(() {
        bairros = resultado;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Erro ao carregar bairros: $e')));
    } finally {
      if (mounted) {
        setState(() {
          carregandoBairros = false;
        });
      }
    }
  }

  Future<void> carregarRuas(String bairro) async {
    setState(() {
      carregandoRuas = true;
      ruas = [];
      comunidadeIdSelecionada = null;
      ruaSelecionada = null;
    });

    try {
      final resultado = await ApiService.buscarRuasPorBairro(bairro);

      if (!mounted) return;

      setState(() {
        ruas = resultado;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Erro ao carregar ruas: $e')));
    } finally {
      if (mounted) {
        setState(() {
          carregandoRuas = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF991D19),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final largura = constraints.maxWidth;
            final altura = constraints.maxHeight;

            return Stack(
              children: [
                Positioned(
                  top: -altura * 0.20,
                  left: -largura * 0.35,
                  child: Container(
                    width: largura * 0.95,
                    height: largura * 0.95,
                    decoration: const BoxDecoration(
                      color: Color(0xFFD22720),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Positioned(
                  top: altura * 0.05,
                  right: -largura * 0.65,
                  child: Container(
                    width: largura * 1.45,
                    height: largura * 1.45,
                    decoration: const BoxDecoration(
                      color: Color(0xFFB1211D),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Positioned(
                  bottom: -altura * 0.12,
                  left: -largura * 0.50,
                  child: Container(
                    width: largura * 1.10,
                    height: largura * 1.10,
                    decoration: const BoxDecoration(
                      color: Color(0xFFD22720),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Positioned(
                  bottom: -altura * 0.15,
                  right: -largura * 0.40,
                  child: Container(
                    width: largura * 0.95,
                    height: largura * 0.95,
                    decoration: const BoxDecoration(
                      color: Color(0xFFEE2E27),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),

                SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 40,
                    vertical: 12,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      SizedBox(height: altura * 0.025),

                      Row(
                        children: [
                          IconButton(
                            onPressed: () => Navigator.pop(context),
                            icon: const Icon(
                              Icons.arrow_back,
                              color: Colors.white,
                              size: 28,
                            ),
                          ),
                          const Expanded(
                            child: Text(
                              'Cadastre sua ronda',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 48),
                        ],
                      ),

                      campo(
                        'CEP',
                        'XXXXX-XXX',
                        cepController,
                        teclado: TextInputType.number,
                      ),

                      campo('Estado', 'Seu Estado', estadoController),

                      campo('Cidade', 'Sua Cidade', cidadeController),

                      campoSelecao(
                        'Bairros disponíveis',
                        carregandoBairros
                            ? 'Carregando bairros...'
                            : 'Bairros na sua área',
                        bairroSelecionado,
                        bairros
                            .map(
                              (bairro) => DropdownMenuItem<String>(
                                value: bairro,
                                child: Text(bairro),
                              ),
                            )
                            .toList(),
                        (valor) {
                          if (valor == null) return;

                          setState(() {
                            bairroSelecionado = valor;
                          });

                          carregarRuas(valor);
                        },
                      ),

                      campoSelecao(
                        'Ruas disponíveis',
                        carregandoRuas
                            ? 'Carregando ruas...'
                            : 'Ruas neste bairro',
                        comunidadeIdSelecionada,
                        ruas
                            .map(
                              (comunidade) => DropdownMenuItem<String>(
                                value: comunidade['id'].toString(),
                                child: Text(comunidade['rua'].toString()),
                              ),
                            )
                            .toList(),
                        (valor) {
                          setState(() {
                            comunidadeIdSelecionada = valor;
                            ruaSelecionada = valor;
                          });
                        },
                      ),

                      const SizedBox(height: 35),

                      SizedBox(
                        height: 43,
                        child: ElevatedButton(
                          onPressed: proximaEtapa,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFB7191E),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(25),
                            ),
                          ),
                          child: const Text(
                            'Próximo',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget campo(
    String titulo,
    String dica,
    TextEditingController controller, {
    TextInputType teclado = TextInputType.text,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 7, bottom: 3),
            child: Text(
              titulo,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(
            height: 43,
            child: TextField(
              controller: controller,
              keyboardType: teclado,
              style: const TextStyle(color: Colors.white, fontSize: 13),
              decoration: InputDecoration(
                hintText: dica,
                hintStyle: const TextStyle(color: Colors.white, fontSize: 13),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(7),
                  borderSide: const BorderSide(color: Colors.white),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(7),
                  borderSide: const BorderSide(color: Colors.white, width: 1.5),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget campoSelecao(
    String titulo,
    String dica,
    String? valor,
    List<DropdownMenuItem<String>> itens,
    ValueChanged<String?> aoAlterar,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(left: 7, bottom: 3),
            child: Text(
              titulo,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SizedBox(
            height: 43,
            child: DropdownButtonFormField<String>(
              initialValue: valor,
              isExpanded: true,
              hint: Text(
                dica,
                style: const TextStyle(color: Colors.white, fontSize: 13),
              ),
              dropdownColor: const Color(0xFF991D19),
              iconEnabledColor: Colors.white,
              style: const TextStyle(color: Colors.white, fontSize: 13),
              decoration: InputDecoration(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(7),
                  borderSide: const BorderSide(color: Colors.white),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(7),
                  borderSide: const BorderSide(color: Colors.white, width: 1.5),
                ),
              ),
              items: itens,
              onChanged: aoAlterar,
            ),
          ),
        ],
      ),
    );
  }
}
