import 'package:flutter/material.dart';
import '../../models/address_model.dart';
import '../../services/pricing_service.dart';
import '../../services/schedule_service.dart';
import '../../services/promotions_service.dart';
import '../../theme/vello_tokens_premium.dart';

/// 📅 TELA DE AGENDAMENTO SIMPLES
/// Classe principal para agendar corridas básicas
/// ✅ Funciona com seleção de data, horário e observações
class ScheduleRideScreen extends StatefulWidget {
  final AddressModel origin;
  final AddressModel destination;
  final List<AddressModel> waypoints;
  final VehicleType selectedVehicleType;
  final PriceEstimate priceEstimate;
  final Promotion? appliedCoupon;
  
  const ScheduleRideScreen({
    Key? key,
    required this.origin,
    required this.destination,
    required this.waypoints,
    required this.selectedVehicleType,
    required this.priceEstimate,
    this.appliedCoupon,
  }) : super(key: key);
  
  @override
  State<ScheduleRideScreen> createState() => _ScheduleRideScreenState();
}

/// 🔧 ESTADO DA TELA DE AGENDAMENTO SIMPLES
/// Gerencia formulário básico de agendamento
/// ⚠️ Importante: Validações de data/hora e controlers
class _ScheduleRideScreenState extends State<ScheduleRideScreen> {
  // 📅 DADOS DE DATA E HORA
  /// 📅 Data selecionada para a corrida (1 hora no futuro por padrão)
  DateTime _selectedDate = DateTime.now().add(Duration(hours: 1));
  /// 🕐 Horário selecionado para a corrida
  TimeOfDay _selectedTime = TimeOfDay.now();
  
  // 📝 CONTROLADOR DE FORMULÁRIO
  /// 📝 Controlador para campo de observações
  final TextEditingController _notesController = TextEditingController();
  
  // 🔧 ESTADOS DE CONTROLE
  /// ⏳ Estado de carregamento do agendamento
  bool _isScheduling = false;
  
  // 🎨 CORES DA IDENTIDADE VISUAL VELLO
  /// 🔵 Cor azul principal do tema
  static const Color velloBlue = VelloTokensPremium.brandPrimaryBlue;
  /// 🟠 Cor laranja de destaque
  static const Color velloOrange = VelloTokensPremium.brandPrimaryOrange;
  /// 🔘 Cor cinza claro para backgrounds
  static const Color velloLightGray = VelloTokensPremium.grayLight;
  
  /// 🔧 INICIALIZAÇÃO DO ESTADO
  /// Define horário mínimo como próxima hora
  /// ✅ Executa automaticamente ao carregar a tela
  @override
  void initState() {
    super.initState();
    // 🕐 Definir horário mínimo como próxima hora
    final now = DateTime.now();
    _selectedTime = TimeOfDay(hour: now.hour + 1, minute: 0);
  }
  
  /// 🗑️ LIMPEZA DE RECURSOS
  /// Libera controlador de texto
  /// ⚠️ CRÍTICO: Evita memory leaks
  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }
  
  /// 📅 GETTER: DATA E HORA COMBINADAS
  /// Combina data e horário selecionados em DateTime único
  /// ✅ Retorna DateTime completo para agendamento
  DateTime get _scheduledDateTime {
    return DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );
  }
  
  /// ✅ VALIDAÇÃO: PODE AGENDAR CORRIDA
  /// Verifica se agendamento é válido (pelo menos 30min no futuro)
  /// ✅ Retorna true se pode agendar, false caso contrário
  bool get _canSchedule {
    final now = DateTime.now();
    return _scheduledDateTime.isAfter(now.add(Duration(minutes: 30)));
  }
  
  /// 📅 SELEÇÃO DE DATA
  /// Abre seletor de data nativo do sistema
  /// ✅ Funciona com limite de 30 dias no futuro e tema personalizado
  Future<void> _selectDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: now,
      lastDate: now.add(Duration(days: 30)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: velloOrange,
              onPrimary: VelloTokensPremium.white,
              surface: VelloTokensPremium.white,
              onSurface: velloBlue,
            ),
          ),
          child: child!,
        );
      },
    );
    
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }
  
  /// 🕐 SELEÇÃO DE HORÁRIO
  /// Abre seletor de horário nativo do sistema
  /// ✅ Funciona com tema personalizado
  Future<void> _selectTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: velloOrange,
              onPrimary: VelloTokensPremium.white,
              surface: VelloTokensPremium.white,
              onSurface: velloBlue,
            ),
          ),
          child: child!,
        );
      },
    );
    
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }
  
  /// 📅 AGENDAMENTO DA CORRIDA
  /// Valida dados e agenda corrida no ScheduleService
  /// ✅ Funciona com tratamento de erros e feedback visual
  /// ❌ Mostra mensagens específicas de erro ou sucesso
  Future<void> _scheduleRide() async {
    if (!_canSchedule) return;
    
    setState(() {
      _isScheduling = true;
    });
    
    try {
      // 📅 Chamar serviço de agendamento
      final rideId = await ScheduleService.scheduleRide(
        origin: widget.origin,
        destination: widget.destination,
        waypoints: widget.waypoints,
        scheduledTime: _scheduledDateTime,
        vehicleType: widget.selectedVehicleType,
        estimatedPrice: widget.priceEstimate.finalPrice,
        notes: _notesController.text.trim().isNotEmpty ? _notesController.text.trim() : null,
        couponCode: widget.appliedCoupon?.code,
      );
      
      if (rideId != null) {
        if (mounted) {
          // ✅ Sucesso - mostrar confirmação e voltar
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Corrida agendada com sucesso!'),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
            ),
          );
          // 🔙 Voltar para tela inicial
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      } else {
        throw Exception('Falha ao agendar corrida');
      }
    } catch (e) {
      if (mounted) {
        // ❌ Erro - mostrar mensagem
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao agendar corrida: $e'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isScheduling = false;
        });
      }
    }
  }
  
  /// 📱 CONSTRUÇÃO DA INTERFACE
  /// Constrói tela completa de agendamento simples
  /// ✅ Retorna interface com resumo, seletores e botão de confirmação
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: velloLightGray,
      // 🏠 APP BAR CUSTOMIZADA
      appBar: AppBar(
        title: const Text(
          'Agendar Corrida',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: VelloTokensPremium.white,
        elevation: 0,
        foregroundColor: velloBlue,
        // ⬅️ Botão voltar personalizado
        leading: IconButton(
          icon: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: velloOrange.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: const Icon(
              Icons.arrow_back,
              color: velloOrange,
              size: 20,
            ),
          ),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      // 📱 CORPO PRINCIPAL COM SCROLL
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 📊 RESUMO DA CORRIDA
            _buildRideSummaryCard(),
            
            const SizedBox(height: 16),
            
            // 📅 SELEÇÃO DE DATA E HORA
            _buildDateTimeCard(),
            
            const SizedBox(height: 16),
            
            // 📝 OBSERVAÇÕES
            _buildNotesCard(),
            
            const SizedBox(height: 24),
            
            // ✅ BOTÃO DE CONFIRMAÇÃO
            _buildConfirmButton(),
          ],
        ),
      ),
    );
  }
  
  /// 📊 CONSTRUÇÃO DO CARD DE RESUMO
  /// Cria seção com informações básicas da corrida
  /// ✅ Retorna widget com origem, destino, veículo e preço
  Widget _buildRideSummaryCard() {
    return Container(
      decoration: BoxDecoration(
        color: VelloTokensPremium.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: VelloTokensPremium.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🏷️ Cabeçalho da seção
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: velloBlue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.route,
                    color: velloBlue,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Resumo da Corrida',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: velloBlue,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // 📍 ORIGEM
            _buildLocationRow(
              icon: Icons.my_location,
              iconColor: velloBlue,
              label: 'Origem',
              address: widget.origin.shortAddress,
            ),
            
            const SizedBox(height: 12),
            
            // 🛑 PARADAS INTERMEDIÁRIAS (SE HOUVER)
            if (widget.waypoints.isNotEmpty) ...[
              ...widget.waypoints.asMap().entries.map((entry) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: _buildLocationRow(
                    icon: Icons.add_location_alt,
                    iconColor: Colors.green,
                    label: 'Parada ${entry.key + 1}',
                    address: entry.value.shortAddress,
                  ),
                );
              }),
            ],
            
            // 🎯 DESTINO
            _buildLocationRow(
              icon: Icons.location_on,
              iconColor: velloOrange,
              label: 'Destino',
              address: widget.destination.shortAddress,
            ),
            
            const SizedBox(height: 16),
            
            const Divider(),
            
            const SizedBox(height: 16),
            
            // 💰 DETALHES DO VEÍCULO E PREÇO
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 🚗 Nome do veículo
                      Text(
                        widget.selectedVehicleType.name,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: velloBlue,
                        ),
                      ),
                      // 📝 Descrição do veículo
                      Text(
                        widget.selectedVehicleType.description,
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[600],
                        ),
                      ),
                      const SizedBox(height: 4),
                      // 📏 Distância da viagem
                      Text(
                        widget.priceEstimate.formattedDistance,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[500],
                        ),
                      ),
                    ],
                  ),
                ),
                
                // 💰 INFORMAÇÕES DE PREÇO
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    // 💰 Preço total
                    Text(
                      widget.priceEstimate.formattedPrice,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: velloOrange,
                      ),
                    ),
                    // 🎟️ Cupom aplicado (se houver)
                    if (widget.appliedCoupon != null) ...[
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.green[50],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: Colors.green[200]!),
                        ),
                        child: Text(
                          widget.appliedCoupon!.formattedDiscount,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Colors.green[700],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
  
  /// 📍 CONSTRUÇÃO DE LINHA DE LOCALIZAÇÃO
  /// Cria item visual para origem, destino ou parada
  /// ✅ Retorna widget com ícone, label e endereço
  /// @param icon Ícone da localização
  /// @param iconColor Cor do ícone
  /// @param label Rótulo da localização
  /// @param address Endereço da localização
  Widget _buildLocationRow({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String address,
  }) {
    return Row(
      children: [
        // 🎨 Container com ícone colorido
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Icon(
            icon,
            color: iconColor,
            size: 16,
          ),
        ),
        const SizedBox(width: 12),
        // 📝 Informações da localização
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 🏷️ Label da localização
              Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 2),
              // 📍 Endereço completo
              Text(
                address,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: velloBlue,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ],
    );
  }
  
  /// 📅 CONSTRUÇÃO DO CARD DE DATA E HORA
  /// Cria seção para seleção de quando fazer a corrida
  /// ✅ Retorna widget com seletores de data e horário
  Widget _buildDateTimeCard() {
    return Container(
      decoration: BoxDecoration(
        color: VelloTokensPremium.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: VelloTokensPremium.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🏷️ Cabeçalho da seção
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: velloOrange.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.schedule,
                    color: velloOrange,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Quando você quer viajar?',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: velloBlue,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 20),
            
            // 📅 SELETORES DE DATA E HORA
            Row(
              children: [
                Expanded(
                  child: _buildDateTimeSelector(
                    title: 'Data',
                    value: '${_selectedDate.day.toString().padLeft(2, '0')}/${_selectedDate.month.toString().padLeft(2, '0')}/${_selectedDate.year}',
                    icon: Icons.calendar_today,
                    onTap: _selectDate,
                  ),
                ),
                
                const SizedBox(width: 16),
                
                Expanded(
                  child: _buildDateTimeSelector(
                    title: 'Horário',
                    value: _selectedTime.format(context),
                    icon: Icons.access_time,
                    onTap: _selectTime,
                  ),
                ),
              ],
            ),
            
            // ⚠️ AVISO DE ANTECEDÊNCIA (SE NECESSÁRIO)
            if (!_canSchedule) ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.orange[50],
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.orange[200]!),
                ),
                child: Row(
                  children: [
                    Icon(Icons.warning_amber, color: Colors.orange[700], size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'O agendamento deve ser feito com pelo menos 30 minutos de antecedência.',
                        style: TextStyle(
                          fontSize: 13,
                          color: Colors.orange[700],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
  
  /// 📅 CONSTRUÇÃO DE SELETOR DE DATA/HORA
  /// Cria botão clicável para seleção de data ou horário
  /// ✅ Retorna widget com ícone, título e valor
  /// @param title Título do seletor
  /// @param value Valor atual selecionado
  /// @param icon Ícone do seletor
  /// @param onTap Função executada ao tocar
  Widget _buildDateTimeSelector({
    required String title,
    required String value,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: velloLightGray,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🏷️ Cabeçalho com ícone
            Row(
              children: [
                Icon(icon, color: velloBlue, size: 16),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                    color: Colors.grey[600],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            // 📊 Valor selecionado
            Text(
              value,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: velloBlue,
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  /// 📝 CONSTRUÇÃO DO CARD DE OBSERVAÇÕES
  /// Cria seção opcional para notas da corrida
  /// ✅ Retorna widget com campo de texto multilinha
  Widget _buildNotesCard() {
    return Container(
      decoration: BoxDecoration(
        color: VelloTokensPremium.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: VelloTokensPremium.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 🏷️ Cabeçalho da seção
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.blue.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: const Icon(
                    Icons.note_add,
                    color: Colors.blue,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                const Text(
                  'Observações (opcional)',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: velloBlue,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // 📝 CAMPO DE TEXTO PARA OBSERVAÇÕES
            TextField(
              controller: _notesController,
              maxLines: 3,
              decoration: InputDecoration(
                hintText: 'Adicione observações para o motorista...',
                hintStyle: TextStyle(color: Colors.grey[500]),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[200]!),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: const BorderSide(color: velloOrange, width: 2),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide(color: Colors.grey[200]!),
                ),
                filled: true,
                fillColor: velloLightGray,
                contentPadding: const EdgeInsets.all(16),
              ),
            ),
          ],
        ),
      ),
    );
  }
  
  /// ✅ CONSTRUÇÃO DO BOTÃO DE CONFIRMAÇÃO
  /// Cria botão principal para confirmar o agendamento
  /// ✅ Retorna botão responsivo com loading state
  Widget _buildConfirmButton() {
    return SizedBox(
      width: double.infinity,
      height: 56,
      child: ElevatedButton(
        onPressed: (_canSchedule && !_isScheduling) ? _scheduleRide : null,
        style: ElevatedButton.styleFrom(
          backgroundColor: (_canSchedule && !_isScheduling) ? velloOrange : Colors.grey[400],
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          elevation: (_canSchedule && !_isScheduling) ? 8 : 0,
        ),
        child: _isScheduling
            ? // ⏳ Loading indicator
            const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(
                  color: VelloTokensPremium.white,
                  strokeWidth: 2,
                ),
              )
            : // 📝 Texto do botão
            const Text(
                'Confirmar Agendamento',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: VelloTokensPremium.white,
                ),
              ),
      ),
    );
  }
}