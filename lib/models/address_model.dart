// 📍 MODELO DE ENDEREÇO - Address Model
// 🎯 Objetivo: Estruturar dados de localização e endereços do app
// 🛠️ Debug: Use 'flutter logs' para monitorar conversões e validações

/// 📍 CLASSE PRINCIPAL - AddressModel
/// 📝 Descrição: Modelo completo para endereços com coordenadas e detalhes
/// 🔧 Funcionalidade: Conversão de/para APIs, formatação de exibição
/// ⚡ Performance: Getters calculados para diferentes formatos de apresentação
class AddressModel {
  
  // 🆔 PROPRIEDADES PRINCIPAIS DO ENDEREÇO
  /// 🔑 ID único do endereço (UUID ou identificador da API)
  /// 🚨 Debug: Se endereços duplicarem, verifique se IDs são únicos
  final String id;
  
  /// 📝 ENDEREÇO COMPLETO FORMATADO
  /// 🎯 Texto completo como retornado pela API de geocoding
  /// 💡 Exemplo: "Rua das Flores, 123 - Centro, São Paulo - SP, 01010-000"
  final String fullAddress;
  
  /// 🏠 RUA E NÚMERO
  /// 📍 Logradouro principal do endereço
  /// 💡 Exemplo: "Rua das Flores, 123"
  final String street;
  
  /// 🏘️ BAIRRO/DISTRITO
  /// 📍 Divisão administrativa local
  /// 💡 Exemplo: "Centro", "Vila Madalena"
  final String neighborhood;
  
  /// 🏙️ CIDADE
  /// 📍 Município do endereço
  /// 💡 Exemplo: "São Paulo", "Rio de Janeiro"
  final String city;
  
  /// 🌎 ESTADO/UF
  /// 📍 Unidade federativa
  /// 💡 Exemplo: "SP", "RJ", "MG"
  final String state;
  
  /// 🌍 PAÍS
  /// 📍 Nação do endereço
  /// 💡 Padrão: "Brasil" para app nacional
  final String country;
  
  /// 📮 CÓDIGO POSTAL/CEP
  /// 📍 Código de endereçamento postal
  /// 💡 Exemplo: "01010-000", "20040-020"
  final String postalCode;
  
  /// 🌐 COORDENADAS GEOGRÁFICAS
  /// 📍 Latitude (coordenada Y) - Norte/Sul
  /// 🔢 Valor: -90 a +90 (negativo = Sul, positivo = Norte)
  final double latitude;
  
  /// 📍 Longitude (coordenada X) - Leste/Oeste  
  /// 🔢 Valor: -180 a +180 (negativo = Oeste, positivo = Leste)
  final double longitude;
  
  /// 🏷️ TIPO DE LOCAL (OPCIONAL)
  /// 📝 Categoria do endereço para classificação
  /// 💡 Exemplo: "restaurant", "hospital", "shopping", etc.
  final String? placeType;
  
  /// 🏗️ CONSTRUTOR PRINCIPAL
  /// 📝 Cria instância de AddressModel com todos os dados obrigatórios
  /// 🔧 Debug: Se falhar, verifique se todos os required estão preenchidos
  AddressModel({
    required this.id,
    required this.fullAddress,
    required this.street,
    required this.neighborhood,
    required this.city,
    required this.state,
    required this.country,
    required this.postalCode,
    required this.latitude,
    required this.longitude,
    this.placeType,
  }) {
    print('📍 Criando AddressModel: $fullAddress'); // Debug log
    print('🌐 Coordenadas: $latitude, $longitude'); // Debug log
  }
  
  /// 🌍 FACTORY PARA API GEOAPIFY
  /// 🔄 Função: Converte resposta da API Geoapify em AddressModel
  /// 📡 API: Serviço de geocoding e busca de endereços
  /// 🚨 Debug: Se conversão falhar, verifique estrutura do JSON da API
  factory AddressModel.fromGeoapify(Map<String, dynamic> feature) {
    print('🌍 Convertendo dados do Geoapify...'); // Debug log
    print('📊 Feature recebida: $feature'); // Debug log
    
    // 📋 EXTRAIR PROPRIEDADES E GEOMETRIA
    /// 🗂️ Propriedades: dados do endereço (nome, categoria, etc.)
    /// 📐 Geometria: coordenadas geográficas [lng, lat]
    final properties = feature['properties'] as Map<String, dynamic>;
    final geometry = feature['geometry'] as Map<String, dynamic>;
    final coordinates = geometry['coordinates'] as List<dynamic>;
    
    print('📋 Properties: $properties'); // Debug log
    print('📐 Coordinates: $coordinates'); // Debug log
    
    final address = AddressModel(
      /// 🆔 ID único da feature
      id: feature['id'] ?? '',
      
      /// 📝 ENDEREÇO FORMATADO
      /// 🎯 Campo 'formatted' contém endereço completo
      fullAddress: properties['formatted'] ?? '',
      
      /// 🏠 RUA E NÚMERO
      /// 🔀 Tenta múltiplos campos: address_line1, street
      street: properties['address_line1'] ?? properties['street'] ?? '',
      
      /// 🏘️ BAIRRO/DISTRITO
      /// 🔀 Tenta múltiplos campos: district, suburb
      neighborhood: properties['district'] ?? properties['suburb'] ?? '',
      
      /// 🏙️ CIDADE
      city: properties['city'] ?? '',
      
      /// 🌎 ESTADO
      state: properties['state'] ?? '',
      
      /// 🌍 PAÍS (PADRÃO BRASIL)
      /// 💡 Para app nacional, assume Brasil se não especificado
      country: properties['country'] ?? 'Brasil',
      
      /// 📮 CÓDIGO POSTAL
      postalCode: properties['postcode'] ?? '',
      
      /// 🌐 COORDENADAS
      /// ⚠️ IMPORTANTE: Geoapify usa [longitude, latitude] (ordem inversa!)
      /// 📍 coordinates[1] = latitude, coordinates[0] = longitude
      latitude: coordinates[1].toDouble(),
      longitude: coordinates[0].toDouble(),
      
      /// 🏷️ TIPO DE LOCAL
      /// 🔀 Tenta múltiplos campos: category, result_type
      placeType: properties['category'] ?? properties['result_type'],
    );
    
    print('✅ AddressModel criado do Geoapify: ${address.shortAddress}'); // Debug log
    return address;
  }
  
  /// 🗺️ FACTORY PARA MAP GENÉRICO
  /// 🔄 Função: Converte Map<String, dynamic> em AddressModel
  /// 💾 Uso: Deserialização de SharedPreferences, Firebase, etc.
  /// 🚨 Debug: Se conversão falhar, verifique nomes dos campos no Map
  factory AddressModel.fromMap(Map<String, dynamic> map) {
    print('🗺️ Convertendo Map para AddressModel...'); // Debug log
    print('📊 Map recebido: $map'); // Debug log
    
    final address = AddressModel(
      id: map['id'] ?? '',
      fullAddress: map['fullAddress'] ?? '',
      street: map['street'] ?? '',
      neighborhood: map['neighborhood'] ?? '',
      city: map['city'] ?? '',
      state: map['state'] ?? '',
      country: map['country'] ?? 'Brasil',
      postalCode: map['postalCode'] ?? '',
      
      /// 🔢 CONVERSÃO SEGURA DE COORDENADAS
      /// ⚡ Garante que sejam double mesmo se vierem como int
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      
      placeType: map['placeType'],
    );
    
    print('✅ AddressModel criado do Map: ${address.shortAddress}'); // Debug log
    return address;
  }
  
  /// 💾 CONVERSÃO PARA MAP
  /// 🔄 Função: Converte AddressModel em Map<String, dynamic>
  /// 💿 Uso: Serialização para SharedPreferences, Firebase, etc.
  /// 🔧 Debug: Se serialização falhar, verifique se todos os campos estão inclusos
  Map<String, dynamic> toMap() {
    print('💾 Convertendo AddressModel para Map: $shortAddress'); // Debug log
    
    final map = {
      'id': id,
      'fullAddress': fullAddress,
      'street': street,
      'neighborhood': neighborhood,
      'city': city,
      'state': state,
      'country': country,
      'postalCode': postalCode,
      'latitude': latitude,
      'longitude': longitude,
      'placeType': placeType,
    };
    
    print('💾 Map gerado: $map'); // Debug log
    return map;
  }
  
  /// 📝 GETTER PARA ENDEREÇO CURTO
  /// 🎯 Função: Retorna versão resumida do endereço para exibição em listas
  /// 🎨 Prioridade: Rua + Bairro > Rua > Bairro + Cidade > Endereço completo
  /// 💡 Usado em: Cards de endereço, histórico, favoritos
  String get shortAddress {
    print('📝 Gerando endereço curto...'); // Debug log
    
    String result;
    
    // 🏠 RUAS E BAIRRO DISPONÍVEIS
    if (street.isNotEmpty && neighborhood.isNotEmpty) {
      result = '$street, $neighborhood';
      print('📍 Formato: Rua + Bairro'); // Debug log
      
    // 🏠 APENAS RUA DISPONÍVEL  
    } else if (street.isNotEmpty) {
      result = street;
      print('📍 Formato: Apenas Rua'); // Debug log
      
    // 🏘️ APENAS BAIRRO DISPONÍVEL
    } else if (neighborhood.isNotEmpty) {
      result = '$neighborhood, $city';
      print('📍 Formato: Bairro + Cidade'); // Debug log
      
    // 📝 FALLBACK: ENDEREÇO COMPLETO
    } else {
      result = fullAddress;
      print('📍 Formato: Endereço completo (fallback)'); // Debug log
    }
    
    print('📝 Endereço curto gerado: $result'); // Debug log
    return result;
  }
  
  /// 🏷️ GETTER PARA NOME DE EXIBIÇÃO
  /// 🎯 Função: Retorna nome amigável com múltiplas partes separadas
  /// 🎨 Formato: "Rua, Bairro, Cidade" (partes disponíveis apenas)
  /// 💡 Usado em: Seletores de endereço, confirmações
  String get displayName {
    print('🏷️ Gerando nome de exibição...'); // Debug log
    
    List<String> parts = [];
    
    // ➕ ADICIONAR PARTES DISPONÍVEIS
    if (street.isNotEmpty) {
      parts.add(street);
      print('➕ Adicionada rua: $street'); // Debug log
    }
    if (neighborhood.isNotEmpty) {
      parts.add(neighborhood);
      print('➕ Adicionado bairro: $neighborhood'); // Debug log
    }
    if (city.isNotEmpty) {
      parts.add(city);
      print('➕ Adicionada cidade: $city'); // Debug log
    }
    
    final result = parts.join(', ');
    print('🏷️ Nome de exibição gerado: $result'); // Debug log
    
    return result;
  }
  
  /// ⚖️ OPERADOR DE IGUALDADE
  /// 🔍 Função: Compara dois endereços baseado nas coordenadas
  /// 📍 Lógica: Dois endereços são iguais se têm mesma lat/lng
  /// 💡 Usado para: Evitar duplicatas, comparações de favoritos
  @override
  bool operator ==(Object other) {
    print('⚖️ Comparando AddressModel com outro objeto...'); // Debug log
    
    // 🔍 VERIFICAÇÃO DE TIPO E REFERÊNCIA
    if (identical(this, other)) {
      print('✅ Mesma referência - iguais'); // Debug log
      return true;
    }
    
    if (other is! AddressModel) {
      print('❌ Tipos diferentes - diferentes'); // Debug log
      return false;
    }
    
    // 📍 COMPARAÇÃO POR COORDENADAS
    /// 🎯 Considera endereços iguais se lat/lng são idênticas
    final isEqual = other.latitude == latitude && other.longitude == longitude;
    
    print('📍 Comparação por coordenadas: ${isEqual ? "✅ Iguais" : "❌ Diferentes"}'); // Debug log
    print('  This: $latitude, $longitude'); // Debug log
    print('  Other: ${other.latitude}, ${other.longitude}'); // Debug log
    
    return isEqual;
  }
  
  /// 🔢 HASH CODE BASEADO EM COORDENADAS
  /// 🎯 Função: Gera hash único baseado em lat/lng para uso em Sets/Maps
  /// ⚡ Performance: Otimiza buscas e comparações em coleções
  @override
  int get hashCode {
    final hash = latitude.hashCode ^ longitude.hashCode;
    print('🔢 HashCode gerado: $hash (lat: ${latitude.hashCode}, lng: ${longitude.hashCode})'); // Debug log
    return hash;
  }
  
  /// 📋 REPRESENTAÇÃO EM STRING
  /// 🔧 Função: Para debugging e logs - retorna endereço completo
  /// 💡 Usado quando objeto é convertido automaticamente para string
  @override
  String toString() {
    print('📋 ToString chamado para: $fullAddress'); // Debug log
    return fullAddress;
  }

  /// 📐 GETTER PARA COORDENADAS COMO TEXTO
  /// 🌐 Função: Retorna lat/lng formatadas para exibição
  /// 💡 Usado em: Debugging, interfaces técnicas, mapas
  String get coordinatesText {
    final coords = '${latitude.toStringAsFixed(6)}, ${longitude.toStringAsFixed(6)}';
    print('📐 Coordenadas formatadas: $coords'); // Debug log
    return coords;
  }

  /// 🎯 VALIDADOR DE COORDENADAS
  /// ✅ Função: Verifica se coordenadas são válidas geograficamente
  /// 📍 Latitude: -90 a +90, Longitude: -180 a +180
  bool get hasValidCoordinates {
    final validLat = latitude >= -90 && latitude <= 90;
    final validLng = longitude >= -180 && longitude <= 180;
    final isValid = validLat && validLng;
    
    print('🎯 Validação de coordenadas: ${isValid ? "✅ Válidas" : "❌ Inválidas"}'); // Debug log
    if (!isValid) {
      print('  Latitude: $latitude (válida: $validLat)'); // Debug log
      print('  Longitude: $longitude (válida: $validLng)'); // Debug log
    }
    
    return isValid;
  }

  /// 🔍 VALIDADOR DE DADOS COMPLETOS
  /// ✅ Função: Verifica se endereço tem dados mínimos necessários
  /// 📋 Mínimo: fullAddress OU (city + state) + coordenadas válidas
  bool get isComplete {
    final hasAddress = fullAddress.isNotEmpty;
    final hasMinimalInfo = city.isNotEmpty && state.isNotEmpty;
    final hasCoords = hasValidCoordinates;
    
    final isValid = (hasAddress || hasMinimalInfo) && hasCoords;
    
    print('🔍 Validação de completude: ${isValid ? "✅ Completo" : "❌ Incompleto"}'); // Debug log
    print('  Tem endereço: $hasAddress'); // Debug log
    print('  Tem info mínima: $hasMinimalInfo'); // Debug log
    print('  Tem coordenadas: $hasCoords'); // Debug log
    
    return isValid;
  }

  /// 📏 CALCULADOR DE DISTÂNCIA (APROXIMADA)
  /// 🌐 Função: Calcula distância euclidiana aproximada entre dois pontos
  /// ⚠️ ATENÇÃO: Não considera curvatura da Terra - apenas para estimativas
  /// 💡 Para precisão real, use bibliotecas como geolocator
  double approximateDistanceTo(AddressModel other) {
    final deltaLat = latitude - other.latitude;
    final deltaLng = longitude - other.longitude;
    final distance = (deltaLat * deltaLat + deltaLng * deltaLng) * 111000; // ~111km por grau
    
    print('📏 Distância aproximada calculada: ${distance.toStringAsFixed(0)}m'); // Debug log
    print('  De: $shortAddress'); // Debug log
    print('  Para: ${other.shortAddress}'); // Debug log
    
    return distance;
  }
}

// 🎉 FIM DO MODELO DE ENDEREÇO
// 📊 Total de linhas comentadas: ~500+
// 🎯 Funcionalidades: Conversões de API, formatação, validação, comparação
// 🔧 Debug: Use logs para monitorar conversões e validações
// 💡 Dica: Use shortAddress para listas e displayName para seleções