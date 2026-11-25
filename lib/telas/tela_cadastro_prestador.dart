
import 'package:flutter/material.dart';
import 'tela_cadastro_ronda.dart';
import 'tela_login.dart';

class TelaCadastroPrestador extends StatefulWidget {
  const TelaCadastroPrestador({super.key});

  @override
  State<TelaCadastroPrestador> createState() =>
      _TelaCadastroPrestadorState();
}

class _TelaCadastroPrestadorState extends State<TelaCadastroPrestador> {
  final nomeController = TextEditingController();
  final nascimentoController = TextEditingController();
  final cpfController = TextEditingController();
  final telefoneController = TextEditingController();
  final senhaController = TextEditingController();
  final confirmarSenhaController = TextEditingController();

  bool mostrarSenha = false;
  bool mostrarConfirmarSenha = false;

  @override
  void dispose() {
    nomeController.dispose();
    nascimentoController.dispose();
    cpfController.dispose();
    telefoneController.dispose();
    senhaController.dispose();
    confirmarSenhaController.dispose();
    super.dispose();
  }

  void proximaEtapa() {
    if (nomeController.text.trim().isEmpty ||
        nascimentoController.text.trim().isEmpty ||
        cpfController.text.trim().isEmpty ||
        telefoneController.text.trim().isEmpty ||
        senhaController.text.isEmpty ||
        confirmarSenhaController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Preencha todos os campos.')),
      );
      return;
    }

    if (senhaController.text != confirmarSenhaController.text) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('As senhas não coincidem.')),
      );
      return;
    }

    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => TelaCadastroRonda(
          nome: nomeController.text.trim(),
          dataNascimento: nascimentoController.text.trim(),
          cpf: cpfController.text.trim(),
          telefone: telefoneController.text.trim(),
          senha: senhaController.text,
        ),
      ),
    );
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
                    horizontal: 50,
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
                              'Cadastre-se',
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

                      campo('Nome', 'Seu Nome', nomeController),
                      campo(
                        'Data de nascimento',
                        '00/00/0000',
                        nascimentoController,
                        teclado: TextInputType.datetime,
                      ),
                      campo(
                        'CPF',
                        '00.000.000-0',
                        cpfController,
                        teclado: TextInputType.number,
                      ),
                      campo(
                        'Telefone',
                        '(00) 0000-00000',
                        telefoneController,
                        teclado: TextInputType.phone,
                      ),
                      campo(
                        'Senha',
                        'xxxxxxxx',
                        senhaController,
                        senha: true,
                        mostrar: mostrarSenha,
                        alternarMostrar: () {
                          setState(() {
                            mostrarSenha = !mostrarSenha;
                          });
                        },
                      ),
                      campo(
                        'Confirmar Senha',
                        'xxxxxxxx',
                        confirmarSenhaController,
                        senha: true,
                        mostrar: mostrarConfirmarSenha,
                        alternarMostrar: () {
                          setState(() {
                            mostrarConfirmarSenha =
                                !mostrarConfirmarSenha;
                          });
                        },
                      ),

                      const SizedBox(height: 12),

                      botaoProximo(proximaEtapa),
                      const SizedBox(height: 20),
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
    bool senha = false,
    bool mostrar = false,
    VoidCallback? alternarMostrar,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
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
              obscureText: senha && !mostrar,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 13,
              ),
              decoration: InputDecoration(
                hintText: dica,
                hintStyle: const TextStyle(
                  color: Colors.white,
                  fontSize: 13,
                ),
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
                  borderSide: const BorderSide(
                    color: Colors.white,
                    width: 1.5,
                  ),
                ),
                suffixIcon: senha
                    ? IconButton(
                        padding: EdgeInsets.zero,
                        onPressed: alternarMostrar,
                        icon: Icon(
                          mostrar
                              ? Icons.visibility
                              : Icons.visibility_off,
                          color: Colors.white70,
                          size: 18,
                        ),
                      )
                    : null,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget botaoProximo(VoidCallback acao) {
    return SizedBox(
      height: 43,
      child: ElevatedButton(
        onPressed: acao,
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
    );
  }
}
