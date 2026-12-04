import 'package:flutter/material.dart';

import '../services/api_service.dart';
import 'tela_criar_peticao.dart';
import 'tela_assinar_peticao.dart';

class TelaPeticoes extends StatefulWidget {
  const TelaPeticoes({super.key});

  @override
  State<TelaPeticoes> createState() => _TelaPeticoesState();
}

class _TelaPeticoesState extends State<TelaPeticoes> {
  static const Color fundo = Color(0xFF5C5052);
  static const Color vermelho = Color(0xFFCC302E);
  static const Color vermelhoEscuro = Color(0xFFB7191E);
  static const Color bloco = Color(0xFF4D4244);

  List<Map<String, dynamic>> peticoes = [];

  bool carregando = true;
  String? erro;

  @override
  void initState() {
    super.initState();
    carregarPeticoes();
  }

  // =========================================================
  // BUSCAR PETIÇÕES DO BACKEND
  // =========================================================

  Future<void> carregarPeticoes() async {
    setState(() {
      carregando = true;
      erro = null;
    });

    try {
      final usuarioId = await ApiService.obterIdSalvo();

      if (usuarioId == null) {
        throw Exception('Usuário não identificado. Faça login novamente.');
      }

      final resultado = await ApiService.buscarPeticoes(usuarioId);

      if (!mounted) return;

      setState(() {
        peticoes = resultado;
        carregando = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        carregando = false;
        erro = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  // =========================================================
  // ABRIR TELA DE CRIAÇÃO
  // =========================================================

  Future<void> abrirCriarPeticao() async {
    final resultado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (context) => const TelaCriarPeticao()),
    );

    if (resultado == true) {
      await carregarPeticoes();
    }
  }

  // =========================================================
  // ABRIR TELA PARA ASSINAR
  // =========================================================

  Future<void> abrirPeticao(Map<String, dynamic> peticao) async {
    final resultado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => TelaAssinarPeticao(peticao: peticao),
      ),
    );

    if (resultado == true) {
      await carregarPeticoes();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: fundo,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 28),

            // LOGO DA COMUNIDADE
            Container(
              width: 92,
              height: 92,
              padding: const EdgeInsets.all(10),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Image.asset(
                'assets/images/icone.png',
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(
                    Icons.home_work_outlined,
                    color: vermelho,
                    size: 50,
                  );
                },
              ),
            ),

            const SizedBox(height: 9),

            // CRIAR NOVA PETIÇÃO
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 34),
              child: SizedBox(
                width: double.infinity,
                height: 78,
                child: Material(
                  color: bloco,
                  borderRadius: BorderRadius.circular(9),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(9),
                    onTap: abrirCriarPeticao,
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.add_circle_outline,
                          color: Color(0xFFBDB0B0),
                          size: 37,
                        ),
                        SizedBox(height: 2),
                        Text(
                          'Criar uma nova petição',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 11),

            // LISTA DE PETIÇÕES
            Expanded(
              child: carregando
                  ? const Center(
                      child: CircularProgressIndicator(color: Colors.white),
                    )
                  : erro != null
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.error_outline,
                              color: Colors.white,
                              size: 35,
                            ),
                            const SizedBox(height: 10),
                            Text(
                              erro!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ElevatedButton(
                              onPressed: carregarPeticoes,
                              child: const Text('Tentar novamente'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : peticoes.isEmpty
                  ? const Center(
                      child: Text(
                        'Nenhuma petição cadastrada ainda.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white, fontSize: 13),
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: carregarPeticoes,
                      color: vermelho,
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 34,
                          vertical: 4,
                        ),
                        itemCount: peticoes.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 11),
                        itemBuilder: (context, index) {
                          final peticao = peticoes[index];

                          return CartaoPeticao(
                            peticao: peticao,
                            onTap: () {
                              abrirPeticao(peticao);
                            },
                          );
                        },
                      ),
                    ),
            ),

            // BOTÃO VOLTAR
            Padding(
              padding: const EdgeInsets.only(bottom: 24, top: 8),
              child: SizedBox(
                width: 84,
                height: 27,
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: vermelhoEscuro,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: EdgeInsets.zero,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(25),
                    ),
                  ),
                  child: const Text(
                    'Voltar',
                    style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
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

// =============================================================
// CARTÃO DA PETIÇÃO
// =============================================================

class CartaoPeticao extends StatelessWidget {
  final Map<String, dynamic> peticao;
  final VoidCallback onTap;

  const CartaoPeticao({super.key, required this.peticao, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final titulo = peticao['titulo']?.toString() ?? 'Petição';

    final descricao = peticao['descricao']?.toString() ?? 'Sem descrição';

    final assinaturas = peticao['quantidadeAssinaturas']?.toString() ?? '0';

    final autor = peticao['nomeAutor']?.toString() ?? 'Morador';

    return SizedBox(
      height: 100,
      child: Material(
        color: const Color(0xFFCC302E),
        borderRadius: BorderRadius.circular(9),
        child: InkWell(
          borderRadius: BorderRadius.circular(9),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(13, 10, 8, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  titulo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                Text(
                  descricao,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white, fontSize: 10),
                ),

                const Spacer(),

                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Autor: $autor',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                        ),
                      ),
                    ),
                    Text(
                      '$assinaturas assinaturas',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
