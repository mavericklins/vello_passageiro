import 'package:pigeon/pigeon.dart';

@ConfigurePigeon(PigeonOptions(
  dartOut: 'lib/pigeon/user_api.g.dart',
  dartOptions: DartOptions(),
  kotlinOut: 'android/app/src/main/kotlin/com/vello/passageiro/pigeon/UserApi.g.kt',
  kotlinOptions: KotlinOptions(
    package: 'com.vello.passageiro.pigeon',
  ),
  swiftOut: 'ios/Runner/pigeon/UserApi.g.swift',
  swiftOptions: SwiftOptions(),
  dartPackageName: 'vello_passa',
))

/// Classe que representa os detalhes do usuário
class UserDetails {
  const UserDetails({
    this.uid,
    this.email,
    this.displayName,
  });

  final String? uid;
  final String? email;
  final String? displayName;
}

/// API do host Android/iOS para funcionalidades do usuário
@HostApi()
abstract class UserHostApi {
  /// Obtém os detalhes do usuário pelo UID
  UserDetails? getUserDetails(String uid);
  
  /// Ativa a funcionalidade de emergência
  void activateEmergency();
  
  /// Cancela a funcionalidade de emergência
  void cancelEmergency();
}