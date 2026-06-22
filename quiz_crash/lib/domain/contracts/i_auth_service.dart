import 'package:quiz_crash/domain/entities/player_profile.dart';

/// Contrato para autenticação de jogadores.
///
/// Suporta dois modos:
///   1. **Autenticado** (via Supabase Auth): cadastro, login, recovery, sessão.
///   2. **Offline** (via Hive): perfil local sem credenciais.
///
/// Implementações:
///   - [SupabaseAuthService] (remoto)
///   - [HybridAuthService] (Supabase + fallback Hive local)
abstract class IAuthService {
  /// Cria uma nova conta com email/senha/nome.
  /// Retorna o perfil do jogador ou null em caso de erro.
  Future<PlayerProfile?> signUp(String email, String password, String name);

  /// Autentica com email e senha existentes.
  /// Retorna o perfil do jogador ou null se credenciais inválidas.
  Future<PlayerProfile?> signIn(String email, String password);

  /// Encerra a sessão atual.
  Future<void> signOut();

  /// Envia email de recuperação de senha.
  Future<void> resetPassword(String email);

  /// Stream de mudanças no estado de autenticação.
  /// Emite `null` quando o usuário sai.
  Stream<PlayerProfile?> get authStateChanges;

  /// Perfil do jogador atualmente autenticado, ou `null` se offline.
  PlayerProfile? get currentUser;

  /// `true` se o jogador está autenticado no Supabase.
  bool get isAuthenticated;
}
