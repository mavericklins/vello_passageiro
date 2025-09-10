import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../core/feature_flags.dart';
import '../core/logger_service.dart';
import '../core/error_handler.dart';

/// 🎤 Assistente de Voz do Vello
/// 🎯 Comandos por voz para passageiros em corridas
/// 🗣️ Speech-to-Text + Text-to-Speech integrados
/// 🔊 Comandos personalizáveis e pré-definidos
/// 🚗 Otimizado para uso durante corridas (mãos livres)
/// 🐛 Debug: Logs detalhados de reconhecimento e síntese de voz
class AssistenteVozService extends ChangeNotifier {
  /// 🔧 Instância singleton para controle centralizado
  /// 💡 Garante única instância ativa e estado consistente
  static final AssistenteVozService _instance = AssistenteVozService._internal();
  /// 🏭 Factory que retorna sempre a mesma instância
  factory AssistenteVozService() => _instance;
  /// 🔒 Construtor privado para padrão singleton
  AssistenteVozService._internal();

  /// 🎤 Engine de Speech-to-Text para reconhecimento de voz
  final SpeechToText _speechToText = SpeechToText();
  /// 🔊 Engine de Text-to-Speech para síntese de voz
  final FlutterTts _flutterTts = FlutterTts();
  /// 🔥 Firestore para salvar comandos personalizados e logs
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // 📊 Estado interno do serviço
  /// 🎤 Se o reconhecimento de voz está habilitado e funcional
  bool _speechEnabled = false;
  /// 👂 Se está atualmente escutando comandos de voz
  bool _speechListening = false;
  /// 🔊 Se a síntese de voz está habilitada
  bool _ttsEnabled = true;
  /// 📝 Últimas palavras reconhecidas pelo sistema
  String _lastWords = '';
  /// 🛠️ Lista de comandos personalizados do usuário
  List<Map<String, dynamic>> _comandosPersonalizados = [];

  // 📊 Getters públicos para acesso ao estado
  /// 🎤 Getter para status do reconhecimento de voz
  /// 🔄 Retorna: true se STT está funcional, false se com problema
  bool get speechEnabled => _speechEnabled;
  
  /// 👂 Getter para status de escuta ativa
  /// 🔄 Retorna: true se está escutando, false se parado
  bool get speechListening => _speechListening;
  
  /// 🔊 Getter para status da síntese de voz
  /// 🔄 Retorna: true se TTS está habilitado, false se desabilitado
  bool get ttsEnabled => _ttsEnabled;
  
  /// 📝 Getter para últimas palavras reconhecidas
  /// 🔄 Retorna: String com último comando reconhecido
  String get lastWords => _lastWords;
  
  /// 🛠️ Getter para comandos personalizados
  /// 🔄 Retorna: Lista de comandos configurados pelo usuário
  List<Map<String, dynamic>> get comandosPersonalizados => _comandosPersonalizados;

  /// 🚩 Feature flag getter - controla se funcionalidade está ativa
  /// 🔄 Retorna: true se assistente está habilitado globalmente
  /// 🎯 Usado para: Desabilitar completamente se necessário
  /// 🐛 Debug: false = todas as operações são ignoradas
  bool get isEnabled => FeatureFlags.enableVoiceAssistant;

  /// 🚀 Inicializar assistente completo
  /// 🔄 Executa sequência de inicialização se feature está habilitada
  /// 🎤 Inicializa STT, TTS e carrega comandos personalizados
  /// 🐛 Debug: Logs mostram cada etapa da inicialização
  Future<void> inicializar() async {
    // 🚩 Verifica se feature está habilitada
    if (!isEnabled) {
      LoggerService.info('Assistente de voz não está habilitado', context: 'VOICE_SERVICE');
      return; // 🚫 Sai sem inicializar se desabilitado
    }

    // 📋 Sequência de inicialização
    await _inicializarSpeechToText(); // 🎤 Configura reconhecimento de voz
    await _inicializarTTS(); // 🔊 Configura síntese de voz
    await _carregarComandosPersonalizados(); // 🛠️ Carrega comandos do usuário
  }

  /// 🎤 Inicializar Speech-to-Text
  /// 🔐 Solicita permissões de microfone
  /// 🎧 Configura callbacks de status e erro
  /// 🇧🇷 Otimizado para português brasileiro
  /// 🐛 Debug: _speechEnabled indica se inicialização foi bem-sucedida
  Future<void> _inicializarSpeechToText() async {
    try {
      // 🔐 Solicitar permissão de microfone do sistema
      var status = await Permission.microphone.request();

      // ✅ Só inicializa se permissão foi concedida
      if (status == PermissionStatus.granted) {
        _speechEnabled = await _speechToText.initialize(
          // 📊 Callback para mudanças de status
          onStatus: (status) => LoggerService.debug('STT Status: $status', context: 'VOICE'),
          // ❌ Callback para erros de reconhecimento
          onError: (error) => LoggerService.error('STT Erro: $error', context: 'VOICE'),
        );
      }
    } catch (e) {
      // ❌ Erro na inicialização
      LoggerService.error('Erro ao inicializar Speech-to-Text: $e', context: 'VOICE_SERVICE');
      _speechEnabled = false; // 🚫 Marca como não funcional
    }

    // 📢 Notifica listeners sobre mudança de estado
    notifyListeners();
  }

  /// 🔊 Inicializar Text-to-Speech
  /// 🇧🇷 Configurado para português brasileiro
  /// 🎵 Velocidade, volume e tom otimizados para clareza
  /// 🐛 Debug: _ttsEnabled indica se TTS está funcional
  Future<void> _inicializarTTS() async {
    if (!isEnabled) return; // 🚫 Sai se feature desabilitada
    
    try {
      // 🇧🇷 Configura idioma para português brasileiro
      await _flutterTts.setLanguage('pt-BR');
      // 🐌 Velocidade da fala (0.8 = um pouco mais devagar que normal)
      await _flutterTts.setSpeechRate(0.8);
      // 🔊 Volume (0.8 = 80% do volume máximo)
      await _flutterTts.setVolume(0.8);
      // 🎵 Tom da voz (1.0 = tom natural)
      await _flutterTts.setPitch(1.0);

      _ttsEnabled = true; // ✅ Marca como funcional
    } catch (e) {
      // ❌ Erro na inicialização do TTS
      LoggerService.error('Erro ao inicializar TTS: $e', context: 'VOICE_SERVICE');
      _ttsEnabled = false; // 🚫 Marca como não funcional
    }
  }

  /// 👂 Começar escuta de comandos
  /// 🎤 Inicia reconhecimento contínuo de voz
  /// ⏱️ Timeout de 30 segundos, pausa após 5 segundos de silêncio
  /// 📊 Resultados parciais habilitados para feedback visual
  /// 🐛 Debug: _speechListening indica se está escutando ativamente
  Future<void> iniciarEscuta() async {
    // 🚫 Verifica pré-condições
    if (!isEnabled || !_speechEnabled || _speechListening) return;

    try {
      // 🎤 Inicia reconhecimento com configurações otimizadas
      await _speechToText.listen(
        onResult: _onSpeechResult, // 📞 Callback para resultados
        listenFor: const Duration(seconds: 30), // ⏱️ Timeout máximo
        pauseFor: const Duration(seconds: 5), // ⏸️ Pausa após silêncio
        partialResults: true, // 📊 Mostra resultados parciais
        localeId: 'pt_BR', // 🇧🇷 Idioma brasileiro
        cancelOnError: true, // ❌ Cancela em caso de erro
      );

      _speechListening = true; // 👂 Marca como escutando
      notifyListeners(); // 📢 Notifica mudança de estado

      // 🔊 Feedback sonoro de início
      await falar('Estou escutando...');
    } catch (e) {
      // ❌ Erro ao iniciar escuta
      LoggerService.error('Erro ao iniciar escuta: $e', context: 'VOICE_SERVICE');
    }
  }

  /// 🛑 Parar escuta de comandos
  /// 🎤 Interrompe reconhecimento de voz ativo
  /// 🔋 Economiza bateria ao parar microfone
  /// 📢 Notifica listeners sobre mudança de estado
  Future<void> pararEscuta() async {
    if (!isEnabled) return; // 🚫 Sai se feature desabilitada
    
    await _speechToText.stop(); // 🛑 Para reconhecimento
    _speechListening = false; // 👂 Marca como não escutando
    notifyListeners(); // 📢 Notifica mudança de estado
  }

  /// 📝 Callback para resultado da fala
  /// 🎤 Executado a cada palavra/frase reconhecida
  /// 📊 Atualiza _lastWords com texto reconhecido
  /// 🏁 Processa comando quando resultado é final
  /// 🐛 Debug: Monitore _lastWords para ver reconhecimento em tempo real
  void _onSpeechResult(result) {
    // 📝 Atualiza texto reconhecido
    _lastWords = result.recognizedWords;
    notifyListeners(); // 📢 Notifica para update da UI

    // 🏁 Se resultado é final, processa comando
    if (result.finalResult) {
      _processarComando(_lastWords); // 🎯 Executa comando reconhecido
      _speechListening = false; // 👂 Para de escutar
      notifyListeners(); // 📢 Notifica mudança de estado
    }
  }

  /// 🎯 Processar comando de voz
  /// 📝 Parâmetro: comando - String com texto reconhecido
  /// 🔄 Switch entre comandos pré-definidos e personalizados
  /// 🚗 Comandos otimizados para passageiros em corridas
  /// 🐛 Debug: Logs mostram comando reconhecido e ação executada
  Future<void> _processarComando(String comando) async {
    if (!isEnabled) return; // 🚫 Sai se feature desabilitada

    // 📝 Normaliza comando para comparação
    final comandoLower = comando.toLowerCase().trim();

    // ✅ Log do comando recebido
    LoggerService.info('Comando recebido: $comandoLower', context: 'VOICE_SERVICE');

    // 🔄 Switch entre comandos básicos para passageiro
    if (comandoLower.contains('chamar') && comandoLower.contains('uber')) {
      // 🚗 Solicitar veículo
      await _executarComandoChamarVeiculo();
    } else if (comandoLower.contains('cancelar') && comandoLower.contains('corrida')) {
      // ❌ Cancelar corrida ativa
      await _executarComandoCancelarCorrida();
    } else if (comandoLower.contains('onde') && comandoLower.contains('motorista')) {
      // 📍 Localizar motorista
      await _executarComandoLocalizarMotorista();
    } else if (comandoLower.contains('emergência') || comandoLower.contains('sos')) {
      // 🚨 Acionar emergência
      await _executarComandoEmergencia();
    } else if (comandoLower.contains('destino') || comandoLower.contains('ir para')) {
      // 🎯 Definir destino por voz
      await _executarComandoDefinirDestino(comandoLower);
    } else if (comandoLower.contains('preço') || comandoLower.contains('valor')) {
      // 💰 Consultar preços
      await _executarComandoConsultarPreco();
    } else if (comandoLower.contains('historico') || comandoLower.contains('histórico')) {
      // 📋 Mostrar histórico de corridas
      await _executarComandoHistorico();
    } else if (comandoLower.contains('ajuda')) {
      // ❓ Listar comandos disponíveis
      await _mostrarComandosDisponiveis();
    } else if (comandoLower.contains('status') || comandoLower.contains('situação')) {
      // 📊 Informar status atual
      await _informarStatus();
    } else {
      // 🛠️ Verificar comandos personalizados do usuário
      bool comandoEncontrado = false;
      for (var cmd in _comandosPersonalizados) {
        if (comandoLower.contains(cmd['gatilho'].toLowerCase())) {
          await _executarComandoPersonalizado(cmd); // 🎯 Executa comando personalizado
          comandoEncontrado = true;
          break; // 🚫 Para no primeiro match
        }
      }

      // ❓ Se nenhum comando foi reconhecido
      if (!comandoEncontrado) {
        await falar('Comando não reconhecido. Diga "ajuda" para ver os comandos disponíveis.');
      }
    }
  }

  // ========== 🎯 COMANDOS ESPECÍFICOS PARA PASSAGEIRO ==========

  /// 🚗 Executar comando de chamar veículo
  /// 🎯 Inicia processo de solicitação de corrida
  /// 🔊 Feedback sonoro para usuário
  /// 💡 Implementação: Integrar com RideRequestService
  Future<void> _executarComandoChamarVeiculo() async {
    await falar('Buscando veículos disponíveis próximos a você...');
    // 🛠️ TODO: Implementar lógica de chamar veículo
    // RideRequestService().requestRide(...)
  }

  /// ❌ Executar comando de cancelar corrida
  /// 🚫 Cancela corrida ativa se existir
  /// 🔊 Feedback sonoro de confirmação
  /// 💡 Implementação: Integrar com RideRequestService
  Future<void> _executarComandoCancelarCorrida() async {
    await falar('Cancelando corrida atual...');
    // 🛠️ TODO: Implementar lógica de cancelar corrida
    // RideRequestService().cancelRide(...)
  }

  /// 📍 Executar comando de localizar motorista
  /// 🗺️ Informa localização/status do motorista
  /// 🔊 Feedback sonoro sobre situação atual
  /// 💡 Implementação: Integrar com tracking em tempo real
  Future<void> _executarComandoLocalizarMotorista() async {
    await falar('O motorista está a caminho da sua localização...');
    // 🛠️ TODO: Implementar lógica de localizar motorista
    // Consultar posição atual do motorista e ETA
  }

  /// 🚨 Executar comando de emergência
  /// 🆘 Aciona protocolos de segurança
  /// 🔊 Confirma ativação para usuário
  /// 💡 Implementação: Integrar com EmergencyService
  Future<void> _executarComandoEmergencia() async {
    await falar('Acionando emergência. Mantendo-me a disposição para ajudar.');
    // 🛠️ TODO: Implementar lógica de emergência
    // EmergencyService.triggerEmergencyAlert(...)
  }

  /// 🎯 Executar comando de definir destino
  /// 📍 Processa endereço falado pelo usuário
  /// 🗣️ Extrai localização do comando de voz
  /// 💡 Implementação: Integrar com AddressSearchService
  Future<void> _executarComandoDefinirDestino(String comando) async {
    await falar('Definindo destino baseado no seu comando...');
    // 🛠️ TODO: Implementar lógica de definir destino por voz
    // Extrair endereço do comando e buscar via AddressSearchService
  }

  /// 💰 Executar comando de consultar preço
  /// 💳 Mostra estimativa de preços por categoria
  /// 🔊 Informa valores via voz
  /// 💡 Implementação: Calcular com base na distância atual
  Future<void> _executarComandoConsultarPreco() async {
    await falar('Consultando preços dos veículos disponíveis...');
    // 🛠️ TODO: Implementar lógica de consultar preço
    // Calcular estimativas e falar valores
  }

  /// 📋 Executar comando de histórico
  /// 📊 Abre tela de corridas anteriores
  /// 🧭 Navega para tela apropriada
  /// 💡 Implementação: Navegar para HistoryScreen
  Future<void> _executarComandoHistorico() async {
    await falar('Abrindo histórico de corridas...');
    // 🛠️ TODO: Implementar lógica de mostrar histórico
    // Navigator.pushNamed('/history')
  }

  /// ❓ Mostrar comandos disponíveis
  /// 📢 Lista todos os comandos pré-definidos
  /// 🔊 Fala lista completa para o usuário
  /// 🎯 Usado quando usuário pede ajuda
  Future<void> _mostrarComandosDisponiveis() async {
    // 📋 Lista de comandos suportados
    final comandos = [
      'Chamar Uber - para solicitar um veículo',
      'Cancelar corrida - para cancelar viagem atual',
      'Onde está o motorista - para localizar o motorista',
      'Emergência ou SOS - para acionar ajuda',
      'Ir para [local] - para definir destino',
      'Qual o preço - para consultar valores',
      'Histórico - para ver viagens anteriores',
      'Status - para saber sua situação atual',
    ];

    // 🔊 Fala lista completa
    await falar('Comandos disponíveis: ${comandos.join(', ')}');
  }

  /// 📊 Informar status atual do usuário
  /// 👤 Busca dados do usuário no Firestore
  /// 🚗 Verifica se há corrida ativa
  /// 🔊 Informa situação atual via voz
  /// 🐛 Debug: Logs mostram consultas realizadas
  Future<void> _informarStatus() async {
    try {
      // 👤 Obtém ID do usuário atual
      final passageiroId = FirebaseAuth.instance.currentUser?.uid;
      if (passageiroId == null) {
        await falar('Usuário não identificado'); // 🚫 Sem autenticação
        return;
      }

      // 📊 Busca dados do usuário
      final doc = await _firestore.collection('usuarios').doc(passageiroId).get();
      if (doc.exists) {
        final data = doc.data()!;
        final nome = data['nome'] ?? 'Passageiro'; // 📝 Nome ou padrão
        
        // 🚗 Verificar se há corrida ativa
        final corridaAtiva = await _firestore
            .collection('corridas')
            .where('passageiroId', isEqualTo: passageiroId)
            .where('status', whereIn: ['solicitada', 'aceita', 'em_andamento']) // 📊 Status ativos
            .limit(1) // 🔢 Apenas uma corrida
            .get();

        // 🔍 Informa status baseado em corrida ativa
        if (corridaAtiva.docs.isNotEmpty) {
          final corrida = corridaAtiva.docs.first.data();
          final status = corrida['status']; // 📊 Status da corrida
          await falar('Olá $nome, você tem uma corrida $status no momento.');
        } else {
          // 🏠 Nenhuma corrida ativa
          await falar('Olá $nome, você não tem corridas ativas no momento.');
        }
      } else {
        // 📄 Documento do usuário não encontrado
        await falar('Não foi possível obter seu status atual');
      }
    } catch (e) {
      // ❌ Erro na consulta
      await falar('Erro ao obter informações de status');
    }
  }

  /// 🛠️ Executar comando personalizado
  /// 🎯 Executa comando configurado pelo usuário
  /// 🔊 Fala resposta personalizada
  /// 📊 Registra uso para estatísticas
  Future<void> _executarComandoPersonalizado(Map<String, dynamic> comando) async {
    // 🔊 Fala resposta configurada
    await falar(comando['resposta'] ?? 'Comando personalizado executado');

    // 📊 Log do uso do comando para estatísticas
    await _salvarLogComando(comando['nome'], _lastWords);
  }

  /// 🔊 Falar texto usando TTS
  /// 📝 Parâmetro: texto - String para ser falada
  /// 🎵 Usa configurações pré-definidas de voz
  /// 🐛 Debug: Se não falar, verificar _ttsEnabled e permissões
  Future<void> falar(String texto) async {
    // 🚫 Verifica pré-condições
    if (!isEnabled || !_ttsEnabled) return;

    try {
      // 🔊 Executa síntese de voz
      await _flutterTts.speak(texto);
    } catch (e) {
      // ❌ Erro na síntese
      LoggerService.error('Erro ao falar: $e', context: 'VOICE_SERVICE');
    }
  }

  /// 🛑 Parar fala atual
  /// 🔇 Interrompe síntese de voz em andamento
  /// 🎯 Usado para: Cancelar fala longa, emergências
  /// 🐛 Debug: Voz deve parar imediatamente após chamada
  Future<void> pararFala() async {
    if (!isEnabled) return; // 🚫 Sai se feature desabilitada
    
    try {
      await _flutterTts.stop(); // 🛑 Para síntese
    } catch (e) {
      // ❌ Erro ao parar
      LoggerService.error('Erro ao parar fala: $e', context: 'VOICE_SERVICE');
    }
  }

  /// 🔄 Toggle do TTS (ligar/desligar)
  /// 🔊 Alterna entre habilitado e desabilitado
  /// 📢 Notifica listeners sobre mudança
  /// 🎯 Usado em: Configurações do usuário
  void toggleTTS() {
    if (!isEnabled) return; // 🚫 Sai se feature desabilitada
    
    _ttsEnabled = !_ttsEnabled; // 🔄 Inverte estado
    notifyListeners(); // 📢 Notifica mudança
  }

  /// 🐌 Configurar velocidade da fala
  /// 📝 Parâmetro: velocidade - 0.1 (muito lenta) a 2.0 (muito rápida)
  /// 🎵 Clamp garante valores dentro do range suportado
  /// 🎯 Usado em: Preferências de acessibilidade
  Future<void> configurarVelocidadeFala(double velocidade) async {
    if (!isEnabled) return; // 🚫 Sai se feature desabilitada
    
    try {
      // 🎵 Aplica velocidade com limite de segurança
      await _flutterTts.setSpeechRate(velocidade.clamp(0.1, 2.0));
    } catch (e) {
      // ❌ Erro na configuração
      LoggerService.error('Erro ao configurar velocidade: $e', context: 'VOICE_SERVICE');
    }
  }

  /// 🔊 Configurar volume da fala
  /// 📝 Parâmetro: volume - 0.0 (mudo) a 1.0 (máximo)
  /// 🎵 Clamp garante valores dentro do range suportado
  /// 🎯 Usado em: Configurações de áudio
  Future<void> configurarVolume(double volume) async {
    if (!isEnabled) return; // 🚫 Sai se feature desabilitada
    
    try {
      // 🔊 Aplica volume com limite de segurança
      await _flutterTts.setVolume(volume.clamp(0.0, 1.0));
    } catch (e) {
      // ❌ Erro na configuração
      LoggerService.error('Erro ao configurar volume: $e', context: 'VOICE_SERVICE');
    }
  }

  // ========== 🛠️ COMANDOS PERSONALIZADOS ==========

  /// ➕ Adicionar comando personalizado
  /// 📝 Parâmetros: nome, gatilho, resposta, ação
  /// 💾 Salva no Firestore e na lista local
  /// 🔊 Confirma adição via voz
  /// 🐛 Debug: Logs mostram se comando foi salvo corretamente
  Future<void> adicionarComandoPersonalizado(
      String nome, // 📝 Nome identificador do comando
      String gatilho, // 🎤 Palavra/frase que ativa o comando
      String resposta, // 🔊 O que será falado
      String acao, // 🎯 Ação a ser executada (futuro uso)
      ) async {
    if (!isEnabled) return; // 🚫 Sai se feature desabilitada
    
    try {
      // 🏗️ Cria estrutura do comando
      final comando = {
        'nome': nome,
        'gatilho': gatilho,
        'resposta': resposta,
        'acao': acao,
        'criadoEm': DateTime.now(), // 📅 Data de criação
        'usos': 0, // 📊 Contador de uso
      };

      // 📋 Adiciona à lista local
      _comandosPersonalizados.add(comando);
      // 💾 Salva no Firestore
      await _salvarComandosPersonalizados();

      // 📢 Notifica mudança para UI
      notifyListeners();

      // 🔊 Confirma via voz
      await falar('Comando personalizado "$nome" adicionado com sucesso');
    } catch (e) {
      // ❌ Erro na adição
      LoggerService.error('Erro ao adicionar comando: $e', context: 'VOICE_SERVICE');
      await falar('Erro ao adicionar comando personalizado');
    }
  }

  /// ➖ Remover comando personalizado
  /// 📝 Parâmetro: index - Posição do comando na lista
  /// 🗑️ Remove da lista local e salva no Firestore
  /// 🔊 Confirma remoção via voz
  Future<void> removerComandoPersonalizado(int index) async {
    if (!isEnabled) return; // 🚫 Sai se feature desabilitada
    
    // 🔍 Valida índice
    if (index >= 0 && index < _comandosPersonalizados.length) {
      // 🗑️ Remove da lista
      final comando = _comandosPersonalizados.removeAt(index);
      // 💾 Salva alteração
      await _salvarComandosPersonalizados();

      // 📢 Notifica mudança
      notifyListeners();

      // 🔊 Confirma remoção
      await falar('Comando "${comando['nome']}" removido');
    }
  }

  /// 📥 Carregar comandos personalizados do Firestore
  /// 👤 Busca comandos salvos do usuário atual
  /// 📋 Popula lista local com comandos encontrados
  /// 🐛 Debug: Lista vazia = sem comandos salvos ou erro de acesso
  Future<void> _carregarComandosPersonalizados() async {
    if (!isEnabled) return; // 🚫 Sai se feature desabilitada
    
    try {
      // 👤 Obtém ID do usuário atual
      final passageiroId = FirebaseAuth.instance.currentUser?.uid;
      if (passageiroId == null) return; // 🚫 Sem usuário logado

      // 📊 Busca documento do usuário
      final doc = await _firestore
          .collection('usuarios')
          .doc(passageiroId)
          .get();

      // 🔍 Se documento existe, extrai comandos
      if (doc.exists) {
        final data = doc.data()!;
        final comandosData = data['comandosVoz'] as List<dynamic>?;

        // 📋 Se tem comandos salvos, carrega na lista local
        if (comandosData != null) {
          _comandosPersonalizados = comandosData
              .cast<Map<String, dynamic>>() // 🔄 Cast para tipo correto
              .toList();
        }
      }
    } catch (e) {
      // ❌ Erro ao carregar
      LoggerService.error('Erro ao carregar comandos personalizados: $e', context: 'VOICE_SERVICE');
    }
  }

  /// 💾 Salvar comandos personalizados no Firestore
  /// 📊 Atualiza documento do usuário com lista atual
  /// 🔄 Sincroniza estado local com nuvem
  /// 🐛 Debug: Logs mostram se salvamento foi bem-sucedido
  Future<void> _salvarComandosPersonalizados() async {
    if (!isEnabled) return; // 🚫 Sai se feature desabilitada
    
    try {
      // 👤 Obtém ID do usuário atual
      final passageiroId = FirebaseAuth.instance.currentUser?.uid;
      if (passageiroId == null) return; // 🚫 Sem usuário logado

      // 💾 Atualiza documento com comandos atuais
      await _firestore
          .collection('usuarios')
          .doc(passageiroId)
          .update({
        'comandosVoz': _comandosPersonalizados, // 📋 Lista completa de comandos
      });
    } catch (e) {
      // ❌ Erro ao salvar
      LoggerService.error('Erro ao salvar comandos: $e', context: 'VOICE_SERVICE');
    }
  }

  /// 📊 Salvar log de uso de comando
  /// 📝 Parâmetros: nomeComando, textoReconhecido
  /// 📈 Cria registro para análise de uso
  /// 🎯 Usado para: Estatísticas, melhorar reconhecimento
  /// 🐛 Debug: Logs aparecem na coleção 'logs_comandos_voz'
  Future<void> _salvarLogComando(String nomeComando, String textoReconhecido) async {
    if (!isEnabled) return; // 🚫 Sai se feature desabilitada
    
    try {
      // 👤 Obtém ID do usuário atual
      final passageiroId = FirebaseAuth.instance.currentUser?.uid;
      if (passageiroId == null) return; // 🚫 Sem usuário logado

      // 📊 Cria registro de uso
      await _firestore.collection('logs_comandos_voz').add({
        'passageiroId': passageiroId, // 👤 Quem usou
        'comando': nomeComando, // 🛠️ Qual comando
        'textoReconhecido': textoReconhecido, // 🎤 O que foi entendido
        'timestamp': FieldValue.serverTimestamp(), // ⏰ Quando foi usado
      });
    } catch (e) {
      // ❌ Erro ao salvar log
      LoggerService.error('Erro ao salvar log: $e', context: 'VOICE_SERVICE');
    }
  }

  // ========== 🙌 MODO MÃOS LIVRES ==========

  /// 🙌 Ativar modo mãos livres
  /// 🤖 Responde automaticamente a determinados eventos
  /// 🚗 Otimizado para uso durante corridas
  /// 💡 Implementação futura: Auto-respostas baseadas em contexto
  void ativarModoMaosLivres() {
    if (!isEnabled) return; // 🚫 Sai se feature desabilitada
    
    // 🛠️ TODO: Implementar modo que responde automaticamente a eventos
    LoggerService.info('Modo mãos livres ativado', context: 'VOICE_SERVICE');
  }

  /// 🚫 Desativar modo mãos livres
  /// 👤 Volta ao modo manual normal
  /// 🎯 Usado quando: Corrida termina, usuário prefere controle manual
  void desativarModoMaosLivres() {
    if (!isEnabled) return; // 🚫 Sai se feature desabilitada
    
    LoggerService.info('Modo mãos livres desativado', context: 'VOICE_SERVICE');
  }

  /// 🧹 Dispose do serviço
  /// 🛑 Para reconhecimento e síntese de voz
  /// 🔋 Libera recursos do microfone
  /// 🎯 Chame quando não precisar mais do serviço
  @override
  void dispose() {
    _speechToText.stop(); // 🛑 Para reconhecimento
    _flutterTts.stop(); // 🛑 Para síntese
    super.dispose(); // 📢 Chama dispose do ChangeNotifier
  }
}