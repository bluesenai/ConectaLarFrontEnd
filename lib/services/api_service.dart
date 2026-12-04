import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = 'http://10.0.2.2:8080/raiz_do_endpoint';

  static const String _chaveLogado = 'usuario_logado';
  static const String _chaveEmail = 'email_usuario';
  static const String _chaveId = 'usuario_id';
  static const String _chaveNome = 'usuario_nome';
  static const String _chaveToken = 'token_autenticacao';

  // LOGIN
  static Future<bool> fazerLogin(String email, String senha) async {
    final url = Uri.parse('$baseUrl/usuario/login');

    final resposta = await http
        .post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'email': email, 'senha': senha}),
        )
        .timeout(const Duration(seconds: 10));

    print('LOGIN - Status: ${resposta.statusCode}');
    print('LOGIN - Resposta: ${resposta.body}');

    if (resposta.statusCode != 200) {
      return false;
    }

    final dados = jsonDecode(resposta.body) as Map<String, dynamic>;
    final token = dados['token']?.toString();

    print(
      'LOGIN - Token veio no retorno? ${token != null && token.isNotEmpty && token != 'null'}',
    );

    if (token == null || token.isEmpty || token == 'null') {
      throw Exception('O backend não retornou o token JWT.');
    }

    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool(_chaveLogado, true);
    await prefs.setString(_chaveEmail, dados['email'].toString());
    await prefs.setInt(_chaveId, (dados['id'] as num).toInt());
    await prefs.setString(_chaveNome, dados['nome'].toString());
    await prefs.setString(_chaveToken, token);

    final tokenSalvo = prefs.getString(_chaveToken);

    print(
      'LOGIN - Token salvo no celular? ${tokenSalvo != null && tokenSalvo.isNotEmpty}',
    );

    return true;
  }

  // VERIFICA SE EXISTE UMA SESSÃO LOCAL
  static Future<bool> existeSessao() async {
    final prefs = await SharedPreferences.getInstance();
    final logado = prefs.getBool(_chaveLogado) ?? false;

    print('DEBUG - Sessão salva: $logado');
    print('DEBUG - Email salvo: ${prefs.getString(_chaveEmail)}');

    return logado;
  }

  // RECUPERA O EMAIL SALVO
  static Future<String?> obterEmailSalvo() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_chaveEmail);
  }

  // ENCERRA A SESSÃO LOCAL
  static Future<void> encerrarSessao() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_chaveLogado);
    await prefs.remove(_chaveEmail);
    await prefs.remove(_chaveId);
    await prefs.remove(_chaveNome);
    await prefs.remove(_chaveToken);
  }

  // CRIAR COMUNIDADE / VIZINHANÇA
  static Future<Map<String, dynamic>> criarComunidade({
    required String cep,
    required String estado,
    required String cidade,
    required String bairro,
    required String rua,
  }) async {
    final url = Uri.parse('$baseUrl/comunidade/cadastrar');

    final resposta = await http
        .post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'cep': cep,
            'estado': estado,
            'cidade': cidade,
            'bairro': bairro,
            'rua': rua,
          }),
        )
        .timeout(const Duration(seconds: 10));

    if (resposta.statusCode == 200) {
      return jsonDecode(resposta.body) as Map<String, dynamic>;
    }

    String mensagem = resposta.body;

    try {
      final dados = jsonDecode(resposta.body);

      if (dados is Map && dados['message'] != null) {
        mensagem = dados['message'].toString();
      }
    } catch (_) {
      // Mantém a mensagem original.
    }

    throw Exception(
      mensagem.isNotEmpty ? mensagem : 'Não foi possível criar a vizinhança.',
    );
  }

  static Future<int?> obterIdSalvo() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_chaveId);
  }

  static Future<String?> obterNomeSalvo() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_chaveNome);
  }

  static Future<Map<String, dynamic>> entrarComunidade({
    required int usuarioId,
    required String cep,
  }) async {
    final url = Uri.parse('$baseUrl/comunidade/entrar');

    final resposta = await http
        .post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'usuarioId': usuarioId, 'cep': cep}),
        )
        .timeout(const Duration(seconds: 10));

    if (resposta.statusCode == 200) {
      try {
        final dados = jsonDecode(resposta.body);

        if (dados is Map<String, dynamic>) {
          return dados;
        }

        return {'mensagem': resposta.body};
      } catch (_) {
        return {'mensagem': resposta.body};
      }
    }

    String mensagem = resposta.body;

    try {
      final dados = jsonDecode(resposta.body);

      if (dados is Map && dados['message'] != null) {
        mensagem = dados['message'].toString();
      }
    } catch (_) {}

    throw Exception(
      mensagem.isNotEmpty ? mensagem : 'Não foi possível entrar na vizinhança.',
    );
  }

  static Future<Map<String, dynamic>> buscarMinhaComunidade(
    int usuarioId,
  ) async {
    final url = Uri.parse('$baseUrl/usuario/$usuarioId/comunidade');

    final resposta = await http.get(url).timeout(const Duration(seconds: 10));

    if (resposta.statusCode == 200) {
      return jsonDecode(resposta.body) as Map<String, dynamic>;
    }

    throw Exception(
      'Não foi possível carregar sua vizinhança: '
      '${resposta.body}',
    );
  }

  static Future<List<Map<String, dynamic>>> buscarMoradores(
    int comunidadeId,
  ) async {
    final url = Uri.parse('$baseUrl/comunidade/$comunidadeId/moradores');

    final resposta = await http.get(url).timeout(const Duration(seconds: 10));

    if (resposta.statusCode == 200) {
      final dados = jsonDecode(resposta.body) as List;

      return dados.map((item) => Map<String, dynamic>.from(item)).toList();
    }

    throw Exception(
      'Não foi possível carregar os moradores: '
      '${resposta.body}',
    );
  }

  // =========================
  // CHAT
  // =========================

  // CRIAR HEADERS COM TOKEN JWT
  static Future<Map<String, String>> _headersAutenticados() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_chaveToken);

    print('CHAT - Existe token salvo? ${token != null && token.isNotEmpty}');
    print('CHAT - Chaves salvas: ${prefs.getKeys()}');

    if (token == null || token.isEmpty || token == 'null') {
      throw Exception(
        'Token não encontrado. Saia da conta e faça login novamente.',
      );
    }

    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  // BUSCAR MENSAGENS
  static Future<List<dynamic>> buscarMensagens(int usuarioId) async {
    final url = Uri.parse('$baseUrl/mensagem/listar');
    final headers = await _headersAutenticados();

    final resposta = await http
        .get(url, headers: headers)
        .timeout(const Duration(seconds: 10));

    if (resposta.statusCode == 200) {
      final dados = jsonDecode(resposta.body);

      if (dados is List) {
        return dados;
      }

      throw Exception('O servidor retornou um formato inválido de mensagens.');
    }

    throw Exception(
      'Erro ao carregar mensagens: '
      '${resposta.statusCode} - ${resposta.body}',
    );
  }

  // ENVIAR MENSAGEM
  static Future<Map<String, dynamic>> enviarMensagem({
    required int usuarioId,
    required String texto,
  }) async {
    final url = Uri.parse(
      '$baseUrl/mensagem/enviar',
    ).replace(queryParameters: {'texto': texto});

    final headers = await _headersAutenticados();

    final resposta = await http
        .post(url, headers: headers)
        .timeout(const Duration(seconds: 10));

    if (resposta.statusCode == 200 || resposta.statusCode == 201) {
      if (resposta.body.isEmpty) {
        return {};
      }

      final dados = jsonDecode(resposta.body);

      if (dados is Map<String, dynamic>) {
        return dados;
      }

      return {'resposta': dados};
    }

    throw Exception(
      'Erro ao enviar mensagem: '
      '${resposta.statusCode} - ${resposta.body}',
    );
  }

  // =========================
  // PETIÇÕES
  // =========================

  // LISTAR PETIÇÕES DA COMUNIDADE
  static Future<List<Map<String, dynamic>>> buscarPeticoes(
    int usuarioId,
  ) async {
    final url = Uri.parse(
      '$baseUrl/peticao/listar',
    ).replace(queryParameters: {'usuarioId': usuarioId.toString()});

    final resposta = await http.get(url).timeout(const Duration(seconds: 10));

    if (resposta.statusCode == 200) {
      final dados = jsonDecode(resposta.body) as List;

      return dados.map((item) => Map<String, dynamic>.from(item)).toList();
    }

    throw Exception('Não foi possível carregar as petições: ${resposta.body}');
  }

  // CRIAR PETIÇÃO
  static Future<Map<String, dynamic>> criarPeticao({
    required int usuarioId,
    required String titulo,
    required String descricao,
  }) async {
    final url = Uri.parse('$baseUrl/peticao/criar');

    final resposta = await http
        .post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'usuarioId': usuarioId,
            'titulo': titulo,
            'descricao': descricao,
          }),
        )
        .timeout(const Duration(seconds: 10));

    if (resposta.statusCode == 201 || resposta.statusCode == 200) {
      return jsonDecode(resposta.body) as Map<String, dynamic>;
    }

    String mensagem = resposta.body;

    try {
      final dados = jsonDecode(resposta.body);

      if (dados is Map && dados['erro'] != null) {
        mensagem = dados['erro'].toString();
      }
    } catch (_) {}

    throw Exception(
      mensagem.isNotEmpty ? mensagem : 'Não foi possível criar a petição.',
    );
  }

  // ASSINAR PETIÇÃO
  static Future<void> assinarPeticao({
    required int usuarioId,
    required int peticaoId,
  }) async {
    final url = Uri.parse('$baseUrl/peticao/$peticaoId/assinar');

    final resposta = await http
        .post(
          url,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({'usuarioId': usuarioId}),
        )
        .timeout(const Duration(seconds: 10));

    if (resposta.statusCode == 200) {
      return;
    }

    String mensagem = resposta.body;

    try {
      final dados = jsonDecode(resposta.body);

      if (dados is Map && dados['erro'] != null) {
        mensagem = dados['erro'].toString();
      }
    } catch (_) {}

    throw Exception(
      mensagem.isNotEmpty ? mensagem : 'Não foi possível assinar a petição.',
    );
  }

  // =========================
  // CÂMERAS
  // =========================

  // LISTAR CÂMERAS DA COMUNIDADE
  static Future<List<Map<String, dynamic>>> buscarCamerasComunidade(
    int comunidadeId,
  ) async {
    final url = Uri.parse('$baseUrl/camera/comunidade/$comunidadeId');

    final resposta = await http.get(url).timeout(const Duration(seconds: 10));

    if (resposta.statusCode == 200) {
      final dados = jsonDecode(resposta.body) as List;

      return dados.map((item) => Map<String, dynamic>.from(item)).toList();
    }

    throw Exception('Não foi possível carregar as câmeras: ${resposta.body}');
  }

  // LISTAR CÂMERAS ATIVAS
  static Future<List<Map<String, dynamic>>> buscarCamerasAtivas(
    int comunidadeId,
  ) async {
    final url = Uri.parse('$baseUrl/camera/comunidade/$comunidadeId/ativas');

    final resposta = await http.get(url).timeout(const Duration(seconds: 10));

    if (resposta.statusCode == 200) {
      final dados = jsonDecode(resposta.body) as List;

      return dados.map((item) => Map<String, dynamic>.from(item)).toList();
    }

    throw Exception(
      'Não foi possível carregar as câmeras ativas: ${resposta.body}',
    );
  }

  // ATIVAR CÂMERA
  static Future<void> ativarCamera(int cameraId) async {
    final url = Uri.parse('$baseUrl/camera/$cameraId/ativar');

    final resposta = await http.patch(url).timeout(const Duration(seconds: 10));

    if (resposta.statusCode == 200) {
      return;
    }

    throw Exception('Não foi possível ativar a câmera: ${resposta.body}');
  }

  // DESATIVAR CÂMERA
  static Future<void> desativarCamera(int cameraId) async {
    final url = Uri.parse('$baseUrl/camera/$cameraId/desativar');

    final resposta = await http.patch(url).timeout(const Duration(seconds: 10));

    if (resposta.statusCode == 200) {
      return;
    }

    throw Exception('Não foi possível desativar a câmera: ${resposta.body}');
  }

  // LISTAR GRAVAÇÕES DE UMA CÂMERA
  static Future<List<Map<String, dynamic>>> buscarGravacoesCamera(
    int cameraId,
  ) async {
    final url = Uri.parse('$baseUrl/gravacao/camera/$cameraId');

    final resposta = await http.get(url).timeout(const Duration(seconds: 10));

    if (resposta.statusCode == 200) {
      final dados = jsonDecode(resposta.body) as List;

      return dados.map((item) => Map<String, dynamic>.from(item)).toList();
    }

    throw Exception('Não foi possível carregar as gravações: ${resposta.body}');
  }

  // =========================
  // TRANSMISSÃO DAS CÂMERAS
  // =========================

  // CONSULTAR STATUS DA TRANSMISSÃO
  static Future<Map<String, dynamic>> buscarStatusTransmissao(
    int cameraId,
  ) async {
    final url = Uri.parse('$baseUrl/transmissao/camera/$cameraId/status');

    final resposta = await http.get(url).timeout(const Duration(seconds: 10));

    if (resposta.statusCode == 200) {
      return jsonDecode(resposta.body) as Map<String, dynamic>;
    }

    throw Exception(
      'Não foi possível consultar a transmissão: ${resposta.body}',
    );
  }

  // BUSCAR DADOS E ENDEREÇO HLS DA CÂMERA
  static Future<Map<String, dynamic>> buscarTransmissaoCamera(
    int cameraId,
  ) async {
    final url = Uri.parse('$baseUrl/transmissao/camera/$cameraId');

    final resposta = await http.get(url).timeout(const Duration(seconds: 10));

    if (resposta.statusCode == 200) {
      return jsonDecode(resposta.body) as Map<String, dynamic>;
    }

    throw Exception('Não foi possível obter a transmissão: ${resposta.body}');
  }
  // =========================
  // RECLAMAÇÕES
  // =========================

  // REGISTRAR RECLAMAÇÃO
  static Future<Map<String, dynamic>> registrarReclamacao({
    required int usuarioId,
    required String senha,
    required String categoria,
  }) async {
    final url = Uri.parse('$baseUrl/reclamacao/registrar');
    final headers = await _headersAutenticados();

    final resposta = await http
        .post(
          url,
          headers: headers,
          body: jsonEncode({
            'usuarioId': usuarioId,
            'senha': senha,
            'categoria': categoria,
          }),
        )
        .timeout(const Duration(seconds: 10));

    if (resposta.statusCode == 200 ||
        resposta.statusCode == 201 ||
        resposta.statusCode == 204) {
      if (resposta.body.isEmpty) {
        return {};
      }

      final dados = jsonDecode(resposta.body);

      if (dados is Map<String, dynamic>) {
        return dados;
      }

      return {'resposta': dados};
    }

    throw Exception(
      'Erro ao registrar reclamação: '
      '${resposta.statusCode} - ${resposta.body}',
    );
  }

  // CONSULTAR LIMITE DA CATEGORIA
  static Future<Map<String, dynamic>> buscarLimiteReclamacao({
    required int comunidadeId,
    required String categoria,
  }) async {
    final url = Uri.parse('$baseUrl/reclamacao/limite').replace(
      queryParameters: {
        'comunidadeId': comunidadeId.toString(),
        'categoria': categoria,
      },
    );

    final headers = await _headersAutenticados();

    final resposta = await http
        .get(url, headers: headers)
        .timeout(const Duration(seconds: 10));

    if (resposta.statusCode == 200) {
      return jsonDecode(resposta.body) as Map<String, dynamic>;
    }

    throw Exception(
      'Erro ao consultar limite: '
      '${resposta.statusCode} - ${resposta.body}',
    );
  }

  // LISTAR RECLAMAÇÕES DA COMUNIDADE
  static Future<List<Map<String, dynamic>>> buscarReclamacoes(
    int comunidadeId,
  ) async {
    final url = Uri.parse(
      '$baseUrl/reclamacao/listar',
    ).replace(queryParameters: {'comunidadeId': comunidadeId.toString()});

    final headers = await _headersAutenticados();

    final resposta = await http
        .get(url, headers: headers)
        .timeout(const Duration(seconds: 10));

    if (resposta.statusCode == 200) {
      final dados = jsonDecode(resposta.body) as List;

      return dados.map((item) => Map<String, dynamic>.from(item)).toList();
    }

    throw Exception(
      'Erro ao carregar reclamações: '
      '${resposta.statusCode} - ${resposta.body}',
    );
  }

  static Future<int> registrarPrestador({
    required String nome,
    required String dataNascimento,
    required String cpf,
    required String telefone,
    required String email,
    required String senha,
    required int comunidadeId,
    required String tipoChavePix,
    required String chavePix,
  }) async {
    final url = Uri.parse('$baseUrl/prestador/cadastro');

    final resposta = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nome': nome,
        'dataNascimento': dataNascimento,
        'cpf': cpf,
        'telefone': telefone,
        'email': email,
        'senha': senha,
        'comunidadeId': comunidadeId,
        'tipoChavePix': tipoChavePix,
        'chavePix': chavePix,
      }),
    );

    final dados = jsonDecode(resposta.body);

    if (resposta.statusCode == 200) {
      return dados['id'] as int;
    }

    throw Exception(dados['erro'] ?? 'Não foi possível cadastrar o prestador');
  }

  static Future<void> registrarDisponibilidadeRondas({
    required int prestadorId,
    required List<Map<String, String>> rondas,
  }) async {
    final url = Uri.parse('$baseUrl/prestador/$prestadorId/disponibilidade');

    final resposta = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(rondas),
    );

    if (resposta.statusCode == 200) {
      return;
    }

    String mensagem = 'Não foi possível cadastrar as rondas';

    try {
      final dados = jsonDecode(resposta.body);
      mensagem = dados['erro'] ?? mensagem;
    } catch (_) {
      // Mantém a mensagem padrão se a resposta não for JSON.
    }

    throw Exception(mensagem);
  }

  static Future<List<String>> buscarBairros() async {
    final url = Uri.parse('$baseUrl/comunidade/bairros');

    final resposta = await http.get(url);

    if (resposta.statusCode == 200) {
      final List<dynamic> dados = jsonDecode(resposta.body);

      return dados.map((bairro) => bairro.toString()).toList();
    }

    throw Exception('Não foi possível carregar os bairros');
  }

  static Future<List<Map<String, dynamic>>> buscarRuasPorBairro(
    String bairro,
  ) async {
    final url = Uri.parse(
      '$baseUrl/comunidade/ruas',
    ).replace(queryParameters: {'bairro': bairro});

    final resposta = await http.get(url);

    if (resposta.statusCode == 200) {
      final List<dynamic> dados = jsonDecode(resposta.body);

      return dados.map((item) => Map<String, dynamic>.from(item)).toList();
    }

    throw Exception('Não foi possível carregar as ruas');
  }
}
