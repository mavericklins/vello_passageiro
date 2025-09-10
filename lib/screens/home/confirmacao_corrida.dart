// Tela de confirmação de corrida do aplicativo Vello
// Esta tela permite ao usuário:
// - Definir origem e destino da viagem
// - Visualizar múltiplos destinos/paradas
// - Calcular valor estimado com base na distância
// - Configurar corridas compartilhadas
// - Confirmar a solicitação da corrida

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'dart:async';
import '../../services/firebase_service.dart';
import '../../theme/vello_tokens_premium.dart';
import '../../core/logger_service.dart';
import '../../core/error_handler.dart';

/// Classe principal da tela de confirmação de corrida
/// StatefulWidget porque o estado muda constantemente (localização, preços, etc.)
/// Permite configurar todos os detalhes antes de solicitar a corrida
class ConfirmacaoCorridaScreen extends StatefulWidget {
  /// Endereço inicial que pode vir de outras telas (opcional)
  /// Se fornecido, pré-preenche o campo de destino
  final String enderecoInicial;

  const ConfirmacaoCorridaScreen({Key? key, required this.enderecoInicial}) : super(key: key);

  @override
  State<ConfirmacaoCorridaScreen> createState() => _ConfirmacaoCorridaScreenState();
}

/// Estado interno da tela de confirmação
/// Gerencia toda a lógica de localização, cálculos e interface
class _ConfirmacaoCorridaScreenState extends State<ConfirmacaoCorridaScreen> {
  
  /// VARIÁVEIS DE LOCALIZAÇÃO E MAPA
  
  /// Posição atual do usuário no mapa - LatLng do geolocator
  /// null enquanto a localização não for obtida
  LatLng? posicaoAtual;
  
  /// Controlador do mapa para movimentação programática da visualização
  late final MapController _mapController;

  /// CONTROLADORES DE CAMPOS DE TEXTO
  
  /// Controlador para o campo de texto de endereço de origem
  /// Liga o input visual ao valor interno de texto
  final TextEditingController origemController = TextEditingController();
  
  /// Controlador para o campo de texto de endereço de destino principal
  final TextEditingController destinoController = TextEditingController();
  
  /// Controladores de foco para detectar quando campos estão ativos
  /// Usado para mostrar/esconder sugestões de endereços
  final FocusNode destinoFocus = FocusNode();
  final FocusNode origemFocus = FocusNode();

  /// LISTAS DE SUGESTÕES DE ENDEREÇOS
  
  /// Lista de sugestões de endereços para o campo destino
  /// Alimentada pela API de geocoding ao digitar
  List<String> sugestoesDestino = [];
  
  /// Lista de sugestões de endereços para o campo origem
  List<String> sugestoesOrigem = [];

  /// VARIÁVEIS DE ESTADO DA INTERFACE
  
  /// Indica se está carregando a localização atual do usuário
  /// Controla exibição de loading indicators
  bool carregandoLocalizacao = true;
  
  /// Indica se um endereço de destino foi selecionado pelo usuário
  /// Usado para decidir quando calcular rotas automaticamente
  bool enderecoSelecionado = false;
  
  /// Valor estimado da corrida formatado para exibição
  /// Exemplo: "R$ 25,50" ou "R$ 12,75 por pessoa" (corrida compartilhada)
  String valorEstimado = "R\$ --,--";

  /// TIMERS PARA DEBOUNCE
  /// Evitam chamadas excessivas à API enquanto usuário digita
  
  /// Timer para atrasar busca de sugestões no campo destino
  Timer? _debounce;
  
  /// Timer para atrasar busca de sugestões no campo origem
  Timer? _debounceOrigem;

  /// VARIÁVEIS PARA FUNCIONALIDADE DE MÚLTIPLOS DESTINOS
  
  /// Indica se o usuário ativou a opção de múltiplos destinos/paradas
  bool _useMultipleDestinations = false;
  
  /// Lista com endereços das paradas adicionais além do destino principal
  List<String> _additionalDestinations = [];
  
  /// Controladores de texto para cada campo de parada adicional
  /// Um controller para cada parada para gerenciar o texto independentemente
  List<TextEditingController> _destinationControllers = [];

  /// VARIÁVEIS PARA FUNCIONALIDADE DE CORRIDA COMPARTILHADA
  
  /// Indica se o usuário ativou a opção de corrida compartilhada
  /// Afeta o cálculo do preço (divide pelo número de passageiros)
  bool _useSharedRide = false;
  
  /// Número máximo de passageiros para corrida compartilhada
  /// Padrão: 2 pessoas (usuário + 1 passageiro)
  int _maxPassengers = 2;
  
  /// Preço individual quando corrida é compartilhada
  /// Calculado dividindo preço total pelo número de passageiros
  double _individualPrice = 0.0;

  /// CORES DA IDENTIDADE VISUAL VELLO
  /// Constantes que garantem consistência visual em toda a tela
  
  /// Azul principal da marca - usado em títulos e elementos importantes
  static const Color velloBlue = VelloTokensPremium.brandPrimaryBlue;
  
  /// Laranja da marca - usado para destaques e call-to-actions
  static const Color velloOrange = VelloTokensPremium.brandPrimaryOrange;
  
  /// Cinza claro para fundos e áreas secundárias
  static const Color velloLightGray = VelloTokensPremium.grayLight;
  
  /// Branco para fundos de cards e containers
  static const Color velloCardBackground = VelloTokensPremium.white;

  /// GETTER PARA VALIDAÇÃO DE DADOS COMPLETOS
  /// Verifica se todos os dados necessários estão preenchidos
  /// Usado para habilitar/desabilitar o botão de confirmar corrida
  bool get _dadosCompletos =>
      posicaoAtual != null &&                    // Tem localização atual
      origemController.text.isNotEmpty &&       // Campo origem preenchido
      destinoController.text.isNotEmpty &&      // Campo destino preenchido
      valorEstimado != "R\$ --,--";             // Valor foi calculado

  /// MÉTODO DE INICIALIZAÇÃO
  /// Executado uma única vez quando a tela é criada
  /// Configura todos os listeners e obtém localização inicial
  @override
  void initState() {
    super.initState();
    
    // Inicializa o controlador do mapa
    _mapController = MapController();
    
    // Inicia processo de obtenção da localização do usuário
    _verificarPermissoesEObterLocalizacao();
    
    // Adiciona listeners para detectar mudanças nos campos de texto
    // Quando usuário digita, dispara busca de sugestões automaticamente
    destinoController.addListener(_onDestinoChanged);
    origemController.addListener(_onOrigemChanged);

    // Se veio um endereço inicial de outra tela, pré-preenche o destino
    if (widget.enderecoInicial.isNotEmpty) {
      destinoController.text = widget.enderecoInicial;
      enderecoSelecionado = true; // Marca como selecionado para calcular rota
    }
  }

  /// MÉTODO DE LIMPEZA
  /// Executado quando a tela é destruída
  /// Remove todos os listeners e libera recursos da memória
  @override
  void dispose() {
    // Libera controladores de texto
    origemController.dispose();
    destinoController.dispose();
    
    // Libera controladores de foco
    destinoFocus.dispose();
    origemFocus.dispose();
    
    // Libera controladores das paradas adicionais
    for (var controller in _destinationControllers) {
      controller.dispose();
    }
    _destinationControllers.clear();
    
    // Cancela timers de debounce se estiverem ativos
    _debounce?.cancel();
    _debounceOrigem?.cancel();
    
    super.dispose();
  }

  /// MÉTODO PARA VERIFICAR PERMISSÕES E OBTER LOCALIZAÇÃO ATUAL
  /// Processo completo de obtenção da localização do usuário:
  /// 1. Verifica se serviço de localização está habilitado
  /// 2. Verifica/solicita permissões de localização
  /// 3. Obtém posição atual com alta precisão
  /// 4. Atualiza interface e centraliza mapa
  /// 5. Busca endereço atual via reverse geocoding
  Future<void> _verificarPermissoesEObterLocalizacao() async {
    // 1. Verifica se GPS/localização está habilitado no dispositivo
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      setState(() {
        carregandoLocalizacao = false;
      });
      return; // Sai se serviço não estiver disponível
    }

    // 2. Verifica permissões de localização do app
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      // Solicita permissão se foi negada
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        setState(() {
          carregandoLocalizacao = false;
        });
        return; // Sai se usuário negou permissão
      }
    }

    // Verifica se permissão foi permanentemente negada
    if (permission == LocationPermission.deniedForever) {
      setState(() {
        carregandoLocalizacao = false;
      });
      return; // Sai se permissão foi permanentemente negada
    }

    try {
      // 3. Obtém posição atual com alta precisão
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high, // Maior precisão possível
      );

      // 4. Atualiza estado com nova localização
      setState(() {
        posicaoAtual = LatLng(position.latitude, position.longitude);
        carregandoLocalizacao = false; // Para loading indicator
      });

      // 5. Centraliza mapa na localização obtida com zoom 16 (visão de rua)
      _mapController.move(posicaoAtual!, 16);
      
      // 6. Busca endereço atual via reverse geocoding para preencher origem
      await _obterEnderecoAtual();

      // 7. Se já tem destino pré-selecionado, calcula rota automaticamente
      if (enderecoSelecionado) {
        _calcularRota();
      }
    } catch (e) {
      // Em caso de erro, para o loading mas não trava a tela
      setState(() {
        carregandoLocalizacao = false;
      });
    }
  }

  /// MÉTODO PARA OBTER ENDEREÇO ATUAL VIA REVERSE GEOCODING
  /// Converte coordenadas (lat/lng) em endereço legível
  /// Usado para preencher automaticamente o campo de origem
  Future<void> _obterEnderecoAtual() async {
    // Só executa se tem localização atual
    if (posicaoAtual == null) return;

    // Monta URL da API Geoapify para reverse geocoding
    final url = Uri.parse(
      'https://api.geoapify.com/v1/geocode/reverse?lat=${posicaoAtual!.latitude}&lon=${posicaoAtual!.longitude}&apiKey=203ba4a0a4304d349299a8aa22e1dcae',
    );

    try {
      // Faz requisição HTTP para a API
      final response = await http.get(url);
      if (response.statusCode == 200) {
        // Decodifica resposta JSON
        final data = jsonDecode(response.body);
        final features = data['features'] as List<dynamic>;
        
        // Se encontrou endereços, pega o primeiro
        if (features.isNotEmpty) {
          final endereco = features[0]['properties']['formatted'] as String;
          setState(() {
            origemController.text = endereco; // Preenche campo origem
          });
        }
      }
    } catch (e) {
      // Loga erro mas não quebra funcionalidade
      LoggerService.info('Erro ao obter endereço atual: $e', context: 'Service');
    }
  }

  /// LISTENER PARA MUDANÇAS NO CAMPO DESTINO
  /// Executado toda vez que usuário digita no campo destino
  /// Implementa debounce para evitar muitas chamadas à API
  void _onDestinoChanged() {
    final texto = destinoController.text.trim();
    
    // Cancela timer anterior se ainda estiver ativo (debounce)
    if (_debounce?.isActive ?? false) _debounce!.cancel();
    
    // Cria novo timer com delay de 400ms
    _debounce = Timer(const Duration(milliseconds: 400), () {
      // Só busca sugestões se:
      // - Tem texto digitado
      // - Campo destino está em foco (usuário está digitando nele)
      if (texto.isNotEmpty && destinoFocus.hasFocus) {
        _buscarSugestoes(texto, isDestino: true);
      } else {
        // Limpa sugestões se campo vazio ou sem foco
        setState(() {
          sugestoesDestino = [];
        });
      }
    });
  }

  /// LISTENER PARA MUDANÇAS NO CAMPO ORIGEM
  /// Mesmo princípio do campo destino, mas para origem
  void _onOrigemChanged() {
    final texto = origemController.text.trim();
    
    // Implementa debounce igual ao campo destino
    if (_debounceOrigem?.isActive ?? false) _debounceOrigem!.cancel();
    _debounceOrigem = Timer(const Duration(milliseconds: 400), () {
      if (texto.isNotEmpty && origemFocus.hasFocus) {
        _buscarSugestoes(texto, isDestino: false);
      } else {
        setState(() {
          sugestoesOrigem = [];
        });
      }
    });
  }

  /// MÉTODO PARA BUSCAR SUGESTÕES DE ENDEREÇOS
  /// Usa API de geocoding para encontrar endereços similares ao texto digitado
  /// Parâmetros:
  /// - texto: texto digitado pelo usuário
  /// - isDestino: se true busca para destino, se false para origem
  Future<void> _buscarSugestoes(String texto, {required bool isDestino}) async {
    // Monta URL da API Geoapify para autocomplete de endereços
    final url = Uri.parse(
      'https://api.geoapify.com/v1/geocode/autocomplete?text=$texto&apiKey=203ba4a0a4304d349299a8aa22e1dcae&limit=5',
    );

    try {
      // Faz requisição HTTP
      final response = await http.get(url);
      if (response.statusCode == 200) {
        // Decodifica resposta JSON
        final data = jsonDecode(response.body);
        final features = data['features'] as List<dynamic>;
        
        // Atualiza estado com sugestões encontradas
        setState(() {
          if (isDestino) {
            // Extrai endereços formatados para lista de destinos
            sugestoesDestino = features
                .map((f) => f['properties']['formatted'] as String)
                .toList();
          } else {
            // Extrai endereços formatados para lista de origem
            sugestoesOrigem = features
                .map((f) => f['properties']['formatted'] as String)
                .toList();
          }
        });
      }
    } catch (e) {
      // Em caso de erro, limpa sugestões
      setState(() {
        if (isDestino) {
          sugestoesDestino = [];
        } else {
          sugestoesOrigem = [];
        }
      });
    }
  }

  /// MÉTODO EXECUTADO QUANDO USUÁRIO SELECIONA UM ENDEREÇO DAS SUGESTÕES
  /// Preenche o campo correspondente e inicia cálculo de rota
  /// Parâmetros:
  /// - endereco: endereço selecionado pelo usuário
  /// - isDestino: indica se é para destino ou origem
  void _onEnderecoSelecionado(String endereco, {required bool isDestino}) {
    setState(() {
      if (isDestino) {
        destinoController.text = endereco;        // Preenche campo destino
        sugestoesDestino = [];                    // Esconde sugestões
        destinoFocus.unfocus();                   // Remove foco do campo
        enderecoSelecionado = true;               // Marca como selecionado
      } else {
        origemController.text = endereco;         // Preenche campo origem
        sugestoesOrigem = [];                     // Esconde sugestões
        origemFocus.unfocus();                    // Remove foco do campo
      }
    });
    // Calcula rota automaticamente após seleção
    _calcularRota();
  }

  /// MÉTODO PRINCIPAL PARA CALCULAR ROTA E PREÇO
  /// Processo completo de cálculo:
  /// 1. Obtém coordenadas dos endereços de origem e destino
  /// 2. Calcula distância entre os pontos
  /// 3. Aplica fórmula de preço baseada em tarifa base + km rodado
  /// 4. Considera paradas extras e corrida compartilhada
  /// 5. Atualiza interface com valor calculado
  Future<void> _calcularRota() async {
    // Só calcula se tem todos os dados necessários
    if (posicaoAtual == null || destinoController.text.isEmpty || origemController.text.isEmpty) return;

    // 1. Obtém coordenadas dos endereços via geocoding
    final origem = await _obterCoordenadas(origemController.text);
    final destino = await _obterCoordenadas(destinoController.text);
    if (origem == null || destino == null) return; // Sai se não conseguiu coordenadas

    // 2. Calcula distância euclidiana entre origem e destino
    final distancia = Geolocator.distanceBetween(
      origem.latitude,
      origem.longitude,
      destino.latitude,
      destino.longitude,
    );

    // 3. Converte distância de metros para quilômetros
    final distanciaKm = distancia / 1000;
    
    // 4. Aplica fórmula de preço
    final precoBase = 15.0;      // Tarifa base: R$ 15,00
    final precoPorKm = 3.5;      // Preço por km: R$ 3,50
    var precoTotal = precoBase + (distanciaKm * precoPorKm);

    // 5. Adiciona custo por paradas extras (R$ 8,00 por parada)
    if (_useMultipleDestinations) {
      precoTotal += (_additionalDestinations.length * 8.0);
    }

    // 6. Atualiza interface com valor calculado
    setState(() {
      if (_useSharedRide && _maxPassengers > 1) {
        // Para corrida compartilhada: divide preço pelo número de passageiros
        _individualPrice = precoTotal / _maxPassengers;
        valorEstimado = "R\$ ${_individualPrice.toStringAsFixed(2).replaceAll('.', ',')} por pessoa";
      } else {
        // Para corrida normal: mostra preço total
        valorEstimado = "R\$ ${precoTotal.toStringAsFixed(2).replaceAll('.', ',')}";
      }
    });
  }

  /// MÉTODO PARA OBTER COORDENADAS DE UM ENDEREÇO
  /// Converte endereço de texto em coordenadas lat/lng via geocoding
  /// Parâmetro endereco: endereço em texto (ex: "Av Paulista, 1000")
  /// Retorna: LatLng com coordenadas ou null se não encontrar
  Future<LatLng?> _obterCoordenadas(String endereco) async {
    // Monta URL da API Geoapify para search/geocoding
    final url = Uri.parse(
      'https://api.geoapify.com/v1/geocode/search?text=$endereco&apiKey=203ba4a0a4304d349299a8aa22e1dcae&limit=1',
    );

    try {
      // Faz requisição HTTP
      final response = await http.get(url);
      if (response.statusCode == 200) {
        // Decodifica resposta JSON
        final data = jsonDecode(response.body);
        final features = data['features'] as List<dynamic>;
        
        // Se encontrou coordenadas, extrai lat/lng
        if (features.isNotEmpty) {
          final coords = features[0]['geometry']['coordinates'] as List<dynamic>;
          // API retorna [longitude, latitude], então inverte para LatLng
          return LatLng(coords[1], coords[0]);
        }
      }
    } catch (e) {
      // Loga erro mas não quebra funcionalidade
      LoggerService.info('Erro ao obter coordenadas: $e', context: 'Service');
    }
    return null; // Retorna null se não conseguiu obter coordenadas
  }

  /// MÉTODOS PARA FUNCIONALIDADE DE MÚLTIPLOS DESTINOS

  /// Alterna o modo de múltiplos destinos on/off
  /// Quando desativado, limpa todas as paradas extras
  void _toggleMultipleDestinations() {
    setState(() {
      _useMultipleDestinations = !_useMultipleDestinations;
      
      // Se desativou múltiplos destinos, limpa dados relacionados
      if (!_useMultipleDestinations) {
        _additionalDestinations.clear();           // Limpa lista de paradas
        
        // Libera controladores de texto das paradas extras
        for (var controller in _destinationControllers) {
          controller.dispose();
        }
        _destinationControllers.clear();
      }
      
      // Recalcula rota com nova configuração
      _calcularRota();
    });
  }

  /// Adiciona uma nova parada à lista de múltiplos destinos
  /// Máximo de 3 paradas extras além do destino principal
  void _addDestination() {
    if (_additionalDestinations.length < 3) {
      setState(() {
        _additionalDestinations.add('');                    // Adiciona parada vazia
        _destinationControllers.add(TextEditingController()); // Adiciona controller
      });
    }
  }

  /// Remove uma parada específica da lista
  /// Parâmetro index: índice da parada a ser removida
  void _removeDestination(int index) {
    setState(() {
      _additionalDestinations.removeAt(index);           // Remove da lista
      _destinationControllers[index].dispose();          // Libera controller da memória
      _destinationControllers.removeAt(index);           // Remove da lista de controllers
      _calcularRota();                                    // Recalcula com nova configuração
    });
  }

  /// Recalcula rota considerando múltiplos destinos
  /// Wrapper para _calcularRota() usado pelos campos de paradas extras
  void _calculateMultipleDestinationsRoute() {
    _calcularRota();
  }

  /// MÉTODO PARA FUNCIONALIDADE DE CORRIDA COMPARTILHADA

  /// Alterna o modo de corrida compartilhada on/off  
  /// Afeta o cálculo do preço (individual vs total)
  void _toggleSharedRide() {
    setState(() {
      _useSharedRide = !_useSharedRide;
      _calcularRota(); // Recalcula preço com nova configuração
    });
  }

  /// MÉTODO DE NAVEGAÇÃO PARA PAGAMENTO
  /// Executado quando usuário confirma a corrida
  /// Por enquanto apenas mostra snackbar, mas deveria navegar para tela de pagamento
  void _navegarParaPagamento() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Navegando para pagamento...'),
        backgroundColor: Colors.green,
      ),
    );
  }

  /// MÉTODO BUILD - CONSTRÓI A INTERFACE VISUAL DA TELA
  /// Executado toda vez que setState() é chamado
  /// Retorna a estrutura completa da tela com todos os componentes
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Cor de fundo cinza claro da identidade visual
      backgroundColor: velloLightGray,
      
      /// APP BAR CUSTOMIZADA
      appBar: AppBar(
        title: const Text(
          'Confirmar Corrida',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: velloCardBackground, // Fundo branco
        elevation: 0, // Remove sombra
        foregroundColor: velloBlue, // Texto e ícones em azul
        
        // Botão de voltar customizado com container laranja
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: velloOrange.withOpacity(0.1), // Fundo laranja claro
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(
              Icons.arrow_back,
              color: velloOrange, // Ícone laranja
              size: 20,
            ),
          ),
          onPressed: () => Navigator.of(context).pop(), // Volta para tela anterior
        ),
      ),
      
      /// CORPO PRINCIPAL DA TELA
      body: Stack(
        children: [
          Column(
            children: [
              /// SEÇÃO 1: CARD DE ORIGEM (EDITÁVEL)
              /// Container branco com campo para editar endereço de origem
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: velloCardBackground, // Fundo branco
                  borderRadius: BorderRadius.circular(16),
                  // Sombra sutil para elevar o card
                  boxShadow: [
                    BoxShadow(
                      color: VelloTokensPremium.black.withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// Header do card origem
                    Row(
                      children: [
                        // Ícone de localização atual
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: velloBlue, // Fundo azul
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: const Icon(
                            Icons.my_location, // Ícone de localização atual
                            color: VelloTokensPremium.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Título "Origem"
                        const Text(
                          'Origem',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: velloBlue,
                          ),
                        ),
                        const Spacer(), // Empurra loading indicator para direita
                        
                        // Loading indicator quando está obtendo localização
                        if (carregandoLocalizacao)
                          SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: velloOrange, // Cor laranja da marca
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    /// Campo de texto editável para origem
                    TextField(
                      controller: origemController, // Liga ao controller
                      focusNode: origemFocus,       // Liga ao focus node
                      decoration: InputDecoration(
                        hintText: carregandoLocalizacao 
                            ? 'Obtendo localização...'  // Texto durante loading
                            : 'Digite o endereço de origem', // Texto normal
                        hintStyle: TextStyle(color: Colors.grey[500]),
                        
                        // Bordas em diferentes estados
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey[200]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: velloOrange, width: 2), // Laranja quando focado
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey[200]!),
                        ),
                        filled: true,
                        fillColor: velloLightGray, // Fundo cinza claro
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                      enabled: !carregandoLocalizacao, // Desabilita durante loading
                    ),
                    
                    /// Botão para atualizar localização (quando não está carregando)
                    if (!carregandoLocalizacao)
                      TextButton.icon(
                        onPressed: _verificarPermissoesEObterLocalizacao, // Reobter localização
                        icon: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: velloOrange.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Icon(
                            Icons.refresh, // Ícone de atualizar
                            color: velloOrange,
                            size: 16,
                          ),
                        ),
                        label: Text(
                          'Atualizar localização',
                          style: TextStyle(color: velloOrange),
                        ),
                      ),
                  ],
                ),
              ),

              /// LISTA DE SUGESTÕES DE ORIGEM
              /// Aparece quando usuário está digitando no campo origem
              if (sugestoesOrigem.isNotEmpty && origemFocus.hasFocus)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: velloCardBackground,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: velloOrange.withOpacity(0.2)), // Borda laranja sutil
                    boxShadow: [
                      BoxShadow(
                        color: VelloTokensPremium.black.withOpacity(0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ListView.builder(
                    shrinkWrap: true, // Não expande além do necessário
                    physics: const NeverScrollableScrollPhysics(), // Desabilita scroll interno
                    itemCount: sugestoesOrigem.length,
                    itemBuilder: (context, index) {
                      return ListTile(
                        // Ícone de localização para cada sugestão
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: velloBlue.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.my_location,
                            color: velloBlue,
                            size: 16,
                          ),
                        ),
                        // Texto da sugestão
                        title: Text(
                          sugestoesOrigem[index],
                          style: const TextStyle(fontSize: 14),
                        ),
                        // Seta indicando que pode selecionar
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        // Ação ao tocar na sugestão
                        onTap: () {
                          _onEnderecoSelecionado(sugestoesOrigem[index], isDestino: false);
                        },
                      );
                    },
                  ),
                ),

              /// SEÇÃO 2: CARD DE DESTINO COM MÚLTIPLOS DESTINOS
              /// Container principal para destino + paradas extras
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: velloCardBackground,
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: VelloTokensPremium.black.withOpacity(0.04),
                      blurRadius: 10,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    /// Header do card destino
                    Row(
                      children: [
                        // Ícone de destino
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: velloOrange.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.location_on, // Ícone de pin de localização
                            color: velloOrange,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        // Título pergunta
                        const Expanded(
                          child: Text(
                            'Para onde você vai?',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: velloBlue,
                            ),
                          ),
                        ),
                        
                        /// Botão toggle para ativar múltiplos destinos
                        IconButton(
                          onPressed: _toggleMultipleDestinations,
                          icon: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              // Cor muda baseado se está ativo ou não
                              color: _useMultipleDestinations
                                  ? velloOrange.withOpacity(0.2)  // Laranja se ativo
                                  : Colors.grey.withOpacity(0.1), // Cinza se inativo
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Icon(
                              Icons.add_location_alt, // Ícone de adicionar localização
                              color: _useMultipleDestinations ? velloOrange : Colors.grey,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    
                    /// Campo de texto principal para destino
                    TextField(
                      controller: destinoController,
                      focusNode: destinoFocus,
                      decoration: InputDecoration(
                        hintText: 'Digite o endereço de destino',
                        hintStyle: TextStyle(color: Colors.grey[500]),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey[200]!),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: velloOrange, width: 2),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide(color: Colors.grey[200]!),
                        ),
                        filled: true,
                        fillColor: velloLightGray,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      ),
                    ),

                    /// SEÇÃO DE MÚLTIPLOS DESTINOS
                    /// Aparece quando usuário ativa a funcionalidade
                    if (_useMultipleDestinations) ...[
                      const SizedBox(height: 16),
                      
                      /// Lista dinâmica de campos para paradas extras
                      ...List.generate(_destinationControllers.length, (index) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 12),
                          child: Row(
                            children: [
                              // Campo de texto para a parada
                              Expanded(
                                child: TextField(
                                  controller: _destinationControllers[index],
                                  decoration: InputDecoration(
                                    hintText: 'Parada ${index + 1}', // Numeração automática
                                    hintStyle: TextStyle(color: Colors.grey[500]),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide(color: Colors.grey[200]!),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide(color: velloOrange, width: 2),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(12),
                                      borderSide: BorderSide(color: Colors.grey[200]!),
                                    ),
                                    filled: true,
                                    fillColor: velloLightGray,
                                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                                  ),
                                  // Atualiza lista e recalcula quando usuário digita
                                  onChanged: (value) {
                                    _additionalDestinations[index] = value;
                                    _calculateMultipleDestinationsRoute();
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                              
                              // Botão para remover esta parada
                              IconButton(
                                onPressed: () => _removeDestination(index),
                                icon: const Icon(Icons.remove_circle, color: Colors.red),
                              ),
                            ],
                          ),
                        );
                      }),

                      /// Botão para adicionar nova parada (máximo 3)
                      if (_additionalDestinations.length < 3)
                        TextButton.icon(
                          onPressed: _addDestination,
                          icon: Icon(Icons.add, color: velloOrange),
                          label: Text(
                            'Adicionar parada',
                            style: TextStyle(color: velloOrange),
                          ),
                        ),
                    ],
                  ],
                ),
              ),

              /// LISTA DE SUGESTÕES DE DESTINO
              /// Similar às sugestões de origem, mas para destino
              if (sugestoesDestino.isNotEmpty && destinoFocus.hasFocus)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  decoration: BoxDecoration(
                    color: velloCardBackground,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: velloOrange.withOpacity(0.2)),
                    boxShadow: [
                      BoxShadow(
                        color: VelloTokensPremium.black.withOpacity(0.04),
                        blurRadius: 10,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: sugestoesDestino.length,
                    itemBuilder: (context, index) {
                      return ListTile(
                        leading: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: velloOrange.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.location_on,
                            color: velloOrange,
                            size: 16,
                          ),
                        ),
                        title: Text(
                          sugestoesDestino[index],
                          style: const TextStyle(fontSize: 14),
                        ),
                        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                        onTap: () {
                          _onEnderecoSelecionado(sugestoesDestino[index], isDestino: true);
                        },
                      );
                    },
                  ),
                ),

              const Spacer(), // Empurra conteúdo abaixo para o final da tela

              /// SEÇÃO 3: CARD DE VALOR ESTIMADO
              /// Container com gradiente laranja mostrando preço calculado
              Container(
                margin: const EdgeInsets.all(16),
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  // Gradiente laranja elegante
                  gradient: LinearGradient(
                    colors: [velloOrange, velloOrange.withOpacity(0.8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(16),
                  // Sombra laranja para destacar
                  boxShadow: [
                    BoxShadow(
                      color: velloOrange.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Label do valor
                    Text(
                      'Valor estimado da corrida',
                      style: TextStyle(
                        fontSize: 14,
                        color: VelloTokensPremium.white.withOpacity(0.9),
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    const SizedBox(height: 8),
                    
                    // Valor em destaque
                    Text(
                      valorEstimado, // Valor calculado dinamicamente
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: VelloTokensPremium.white,
                      ),
                    ),
                  ],
                ),
              ),

              /// SEÇÃO 4: BOTÃO DE CONFIRMAR CORRIDA
              /// Botão principal que só fica ativo quando todos os dados estão completos
              Container(
                margin: const EdgeInsets.all(16),
                width: double.infinity,
                height: 56,
                decoration: BoxDecoration(
                  // Cor muda baseado se dados estão completos
                  color: _dadosCompletos ? velloOrange : Colors.grey[400],
                  borderRadius: BorderRadius.circular(16),
                  // Sombra só aparece quando botão está ativo
                  boxShadow: _dadosCompletos ? [
                    BoxShadow(
                      color: velloOrange.withOpacity(0.3),
                      blurRadius: 12,
                      offset: const Offset(0, 4),
                    ),
                  ] : null,
                ),
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent, // Transparente para mostrar cor do container
                    shadowColor: Colors.transparent,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  // Só funciona se dados estão completos
                  onPressed: _dadosCompletos ? _navegarParaPagamento : null,
                  child: const Text(
                    'Confirmar Corrida',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: VelloTokensPremium.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}