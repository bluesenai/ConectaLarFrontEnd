import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../services/api_service.dart';

class TelaCameras extends StatefulWidget {
  const TelaCameras({super.key});

  @override
  State<TelaCameras> createState() => _TelaCamerasState();
}

class _TelaCamerasState extends State<TelaCameras> {
  static const Color fundo = Color(0xFF5C5052);
  static const Color vermelho = Color(0xFFB7191E);

  VideoPlayerController? _playerController;

  String? _urlVideoAtual;
  String? _erroVideo;
  String? hlsUrl;

  bool _carregandoVideo = false;

  List<Map<String, dynamic>> cameras = [];

  int cameraAtual = 0;
  int? comunidadeId;

  bool carregando = true;
  bool carregandoStatus = false;

  String? erro;
  String statusTransmissao = 'Aguardando consulta';

  @override
  void initState() {
    super.initState();
    carregarCameras();
  }

  // =========================================================
  // CARREGAR CÂMERAS DA COMUNIDADE
  // =========================================================

  Future<void> carregarCameras() async {
    setState(() {
      carregando = true;
      erro = null;
    });

    try {
      final usuarioId = await ApiService.obterIdSalvo();

      if (usuarioId == null) {
        throw Exception('Usuário não encontrado. Faça login novamente.');
      }

      final comunidade = await ApiService.buscarMinhaComunidade(usuarioId);

      final idComunidade =
          comunidade['id'] ??
          comunidade['comunidadeId'] ??
          comunidade['comunidade_id'];

      if (idComunidade == null) {
        throw Exception('Não foi possível identificar sua comunidade.');
      }

      comunidadeId = (idComunidade as num).toInt();

      final resultado = await ApiService.buscarCamerasComunidade(comunidadeId!);

      if (!mounted) return;

      setState(() {
        cameras = resultado;
        cameraAtual = 0;
        carregando = false;
      });

      if (cameras.isNotEmpty) {
        await consultarTransmissao();
      } else {
        setState(() {
          statusTransmissao = 'Nenhuma câmera cadastrada';
        });

        await pararVideo();
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        carregando = false;
        erro = e.toString().replaceFirst('Exception: ', '');
      });
    }
  }

  // =========================================================
  // CONSULTAR STATUS E ENDEREÇO HLS
  // =========================================================

  Future<void> consultarTransmissao() async {
    if (cameras.isEmpty) return;

    final camera = cameras[cameraAtual];

    final id = camera['id'];

    if (id == null) {
      setState(() {
        statusTransmissao = 'ID da câmera não encontrado';
      });
      return;
    }

    final cameraId = (id as num).toInt();

    setState(() {
      carregandoStatus = true;
      statusTransmissao = 'Consultando transmissão...';
      hlsUrl = null;
      _erroVideo = null;
    });

    try {
      final status = await ApiService.buscarStatusTransmissao(cameraId);

      final transmissao = await ApiService.buscarTransmissaoCamera(cameraId);

      if (!mounted) return;

      final conectada = status['conectada'] == true;
      final url = transmissao['hlsUrl']?.toString();

      setState(() {
        carregandoStatus = false;

        statusTransmissao = conectada
            ? 'Transmissão conectada'
            : (status['mensagem']?.toString() ?? 'Transmissão indisponível');

        hlsUrl = url;
      });

      if (conectada && url != null && url.isNotEmpty) {
        await iniciarVideo(url);
      } else {
        await pararVideo();
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        carregandoStatus = false;
        statusTransmissao = 'Não foi possível consultar a transmissão';
      });

      await pararVideo();
    }
  }

  // =========================================================
  // INICIAR REPRODUÇÃO DO VÍDEO
  // =========================================================

  Future<void> iniciarVideo(String url) async {
    if (url.isEmpty) return;

    if (url == _urlVideoAtual &&
        _playerController != null &&
        _playerController!.value.isInitialized) {
      return;
    }

    final novoController = VideoPlayerController.networkUrl(Uri.parse(url));

    setState(() {
      _carregandoVideo = true;
      _erroVideo = null;
    });

    try {
      await novoController.initialize();
      await novoController.setLooping(true);
      await novoController.play();

      if (!mounted) {
        await novoController.dispose();
        return;
      }

      final controllerAnterior = _playerController;

      setState(() {
        _playerController = novoController;
        _urlVideoAtual = url;
        _carregandoVideo = false;
        _erroVideo = null;
      });

      await controllerAnterior?.dispose();
    } catch (e) {
      await novoController.dispose();

      if (!mounted) return;

      setState(() {
        _carregandoVideo = false;
        _erroVideo = 'Não foi possível carregar a transmissão.';
      });
    }
  }

  // =========================================================
  // PARAR E LIBERAR VÍDEO
  // =========================================================

  Future<void> pararVideo() async {
    final controllerAnterior = _playerController;

    _playerController = null;
    _urlVideoAtual = null;

    if (mounted) {
      setState(() {
        _carregandoVideo = false;
      });
    }

    await controllerAnterior?.dispose();
  }

  // =========================================================
  // TROCAR CÂMERA
  // =========================================================

  void proximaCamera() {
    if (cameras.length <= 1) return;

    setState(() {
      cameraAtual = (cameraAtual + 1) % cameras.length;
    });

    consultarTransmissao();
  }

  void cameraAnterior() {
    if (cameras.length <= 1) return;

    setState(() {
      cameraAtual = (cameraAtual - 1 + cameras.length) % cameras.length;
    });

    consultarTransmissao();
  }

  // =========================================================
  // CONSTRUIR TELA
  // =========================================================

  @override
  Widget build(BuildContext context) {
    final nomeCamera = cameras.isNotEmpty
        ? cameras[cameraAtual]['nome']?.toString() ?? 'CÂMERA'
        : 'CÂMERAS';

    return Scaffold(
      backgroundColor: fundo,
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: 20),

            // LOGO
            Container(
              width: 110,
              height: 110,
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Image.asset(
                'assets/images/iconeroda.png',
                fit: BoxFit.contain,
                errorBuilder: (context, error, stackTrace) {
                  return const Icon(
                    Icons.home_work_outlined,
                    color: vermelho,
                    size: 55,
                  );
                },
              ),
            ),

            const SizedBox(height: 15),

            // NOME DA CÂMERA
            SizedBox(
              width: double.infinity,
              height: 22,
              child: Padding(
                padding: const EdgeInsets.only(left: 15),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    nomeCamera,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),

            // ÁREA DA TRANSMISSÃO
            Expanded(
              child: Container(
                width: double.infinity,
                color: Colors.black,
                child: Center(
                  child: carregando
                      ? const CircularProgressIndicator(color: Colors.white)
                      : erro != null
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.error_outline,
                              size: 35,
                              color: vermelho,
                            ),
                            const SizedBox(height: 8),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20,
                              ),
                              child: Text(
                                erro!,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            TextButton(
                              onPressed: carregarCameras,
                              child: const Text('Tentar novamente'),
                            ),
                          ],
                        )
                      : cameras.isEmpty
                      ? const Text(
                          'Nenhuma câmera cadastrada',
                          style: TextStyle(color: Colors.white),
                        )
                      : _carregandoVideo
                      ? const CircularProgressIndicator(color: Colors.white)
                      : _erroVideo != null
                      ? Padding(
                          padding: const EdgeInsets.all(20),
                          child: Text(
                            _erroVideo!,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white),
                          ),
                        )
                      : _playerController != null &&
                            _playerController!.value.isInitialized
                      ? AspectRatio(
                          aspectRatio: _playerController!.value.aspectRatio,
                          child: VideoPlayer(_playerController!),
                        )
                      : Padding(
                          padding: const EdgeInsets.all(20),
                          child: Text(
                            carregandoStatus
                                ? 'Consultando transmissão...'
                                : statusTransmissao,
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                ),
              ),
            ),

            // SETAS PARA TROCAR DE CÂMERA
            Padding(
              padding: const EdgeInsets.only(top: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton(
                    onPressed: cameras.length > 1 ? cameraAnterior : null,
                    icon: const Icon(
                      Icons.chevron_left,
                      color: Colors.white,
                      size: 48,
                    ),
                  ),
                  const SizedBox(width: 30),
                  IconButton(
                    onPressed: cameras.length > 1 ? proximaCamera : null,
                    icon: const Icon(
                      Icons.chevron_right,
                      color: Colors.white,
                      size: 48,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            // BOTÃO VOLTAR
            SizedBox(
              width: 100,
              height: 30,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: vermelho,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                ),
                child: const Text(
                  'Voltar',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                ),
              ),
            ),

            const SizedBox(height: 80),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _playerController?.dispose();
    super.dispose();
  }
}
