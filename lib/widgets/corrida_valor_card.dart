import 'package:flutter/material.dart';

/// 💰 Widget simples para exibir valor e tempo da corrida
/// 🔧 Card básico com informações de estimativa da viagem
/// ⚙️ Design minimalista usando Material Design padrão
/// ✅ Componente reutilizável para telas de cotação
class CorridaValorCard extends StatelessWidget {
  /// 💰 Valor estimado da corrida (formato string)
  final String valor;
  /// ⏱️ Tempo estimado da corrida (formato string)
  final String tempo;

  /// 🔧 Construtor do CorridaValorCard
  /// ⚙️ Ambos parâmetros são obrigatórios
  const CorridaValorCard({
    super.key,
    required this.valor,
    required this.tempo,
  });

  @override
  Widget build(BuildContext context) {
    /// 🎯 Retorna card simples com ListTile
    return Card(
      /// 📋 ListTile com informações da corrida
      child: ListTile(
        /// 💰 Título mostra valor estimado
        title: Text("Valor estimado: $valor"),
        /// ⏱️ Subtítulo mostra tempo estimado
        subtitle: Text("Tempo: $tempo"),
        /// 💵 Ícone de dinheiro para identificação visual
        leading: const Icon(Icons.attach_money),
      ),
    );
  }
}