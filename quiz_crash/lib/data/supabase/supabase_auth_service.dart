import 'dart:async';

import 'package:hive_flutter/hive_flutter.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'package:quiz_crash/data/hive/models/hive_player_profile.dart';
import 'package:quiz_crash/domain/contracts/i_auth_service.dart';
import 'package:quiz_crash/domain/entities/player_profile.dart';

/// Implementação de autenticação via Supabase Auth.
///
/// Implementa [IAuthService] usando [Supabase.instance.client.auth]
/// para operações de autenticação remota (signUp, signIn, signOut,
/// resetPassword) e persiste o perfil do jogador no cache Hive local
/// após login bem-sucedido.
///
/// O perfil é armazenado na box `profiles` do Hive como
/// [HivePlayerProfile] para acesso offline rápido.
class SupabaseAuthService implements IAuthService {
  final GoTrueClient _auth;

  /// Cria o serviço com o cliente auth padrão do Supabase.
  SupabaseAuthService({GoTrueClient? auth})
      : _auth = auth ?? Supabase.instance.client.auth;

  // ---------------------------------------------------------------------------
  // IAuthService
  // ---------------------------------------------------------------------------

  @override
  Future<PlayerProfile?> signUp(
    String email,
    String password,
    String name,
  ) async {
    try {
      final response = await _auth.signUp(
        email: email,
        password: password,
        data: {'name': name},
      );

      final user = response.user;
      if (user == null) return null;

      // Constrói o perfil a partir da resposta do Auth — funciona mesmo
      // sem a tabela 'profiles' no Supabase.
      final profile = PlayerProfile(
        id: user.id,
        name: name,
        email: email,
        createdAt: _parseCreatedAt(user.createdAt),
      );

      // Tenta persistir na tabela 'profiles' do Supabase.
      // Se a tabela não existir ou o schema não corresponder, o cache
      // local (Hive) ainda mantém o perfil — mesma resiliência do signIn.
      try {
        await Supabase.instance.client.from('profiles').insert({
          'id': profile.id,
          'name': profile.name,
          'email': profile.email,
          'created_at': profile.createdAt.toIso8601String(),
        });
      } catch (e) {
        // ignore: avoid_print
        print('SupabaseAuthService.signUp insert profiles erro: $e');
      }

      // Cache local via Hive para acesso offline.
      await _cacheProfile(profile);

      return profile;
    } catch (e) {
      // ignore: avoid_print
      print('SupabaseAuthService.signUp erro: $e');
      return null;
    }
  }

  @override
  Future<PlayerProfile?> signIn(String email, String password) async {
    try {
      final response = await _auth.signInWithPassword(
        email: email,
        password: password,
      );

      final user = response.user;
      if (user == null) return null;

      // Busca o perfil na tabela 'profiles' do Supabase.
      PlayerProfile? profile;
      try {
        final data = await Supabase.instance.client
            .from('profiles')
            .select()
            .eq('id', user.id)
            .maybeSingle();

        if (data != null) {
          profile = PlayerProfile(
            id: data['id'] as String,
            name: data['name'] as String,
            email: data['email'] as String?,
            createdAt: data['created_at'] != null
                ? DateTime.parse(data['created_at'] as String)
                : _parseCreatedAt(user.createdAt),
          );
        }
      } catch (_) {
        // Se a tabela 'profiles' não existir ou a query falhar,
        // constrói o perfil a partir dos metadados do usuário.
        profile = _profileFromMetadata(user);
      }

      // Fallback: constrói a partir dos metadados se a query falhou.
      profile ??= _profileFromMetadata(user);

      // Cache local via Hive.
      await _cacheProfile(profile);

      return profile;
    } catch (e) {
      // ignore: avoid_print
      print('SupabaseAuthService.signIn erro: $e');
      return null;
    }
  }

  @override
  Future<void> signOut() async {
    try {
      await _auth.signOut();
    } catch (e) {
      // ignore: avoid_print
      print('SupabaseAuthService.signOut erro: $e');
    }
  }

  @override
  Future<void> resetPassword(String email) async {
    await _auth.resetPasswordForEmail(email);
  }

  @override
  Stream<PlayerProfile?> get authStateChanges {
    return _auth.onAuthStateChange.map((state) {
      final user = state.session?.user;
      if (user == null) return null;
      return _profileFromMetadata(user);
    });
  }

  @override
  PlayerProfile? get currentUser {
    final user = _auth.currentUser;
    if (user == null) return null;
    return _profileFromMetadata(user);
  }

  @override
  bool get isAuthenticated => _auth.currentUser != null;

  // ---------------------------------------------------------------------------
  // Helpers
  // ---------------------------------------------------------------------------

  /// Constrói um [PlayerProfile] a partir dos metadados do [User] do Supabase.
  ///
  /// Usa o campo `name` dos [User.userMetadata] como nome público.
  /// Fallback para email truncado se o nome não estiver disponível.
  PlayerProfile _profileFromMetadata(User user) {
    final name = user.userMetadata?['name'] as String? ??
        (user.email?.split('@').first ?? 'Jogador');

    return PlayerProfile(
      id: user.id,
      name: name,
      email: user.email,
      createdAt: _parseCreatedAt(user.createdAt),
    );
  }

  /// Armazena o perfil no cache Hive (box `profiles`).
  ///
  /// Substitui a entrada existente com o mesmo [id] se já existir.
  Future<void> _cacheProfile(PlayerProfile profile) async {
    try {
      final box = Hive.box<HivePlayerProfile>('profiles');
      final hiveProfile = HivePlayerProfile.fromDomain(profile);
      await box.put(profile.id, hiveProfile);
    } catch (e) {
      // ignore: avoid_print
      print('SupabaseAuthService._cacheProfile erro: $e');
    }
  }

  /// Converte o campo [createdAt] do usuário Supabase (String ISO 8601)
  /// para [DateTime]. Fallback para [DateTime.now] se for null ou
  /// não for uma string válida.
  DateTime _parseCreatedAt(dynamic raw) {
    if (raw is String) {
      try {
        return DateTime.parse(raw);
      } catch (_) {}
    }
    return DateTime.now();
  }
}
