/**
 * authService — autenticação via Supabase Auth.
 *
 * Expõe métodos para login, cadastro, logout e escuta de mudanças de sessão.
 * Atualiza o gameStore automaticamente quando o estado de autenticação muda.
 */

import { supabase } from '$lib/supabase';
import { gameStore } from '$stores/gameStore';
import type { AuthError, User } from '@supabase/supabase-js';

// ── Tipos ──────────────────────────────────────────────────────────────────

export interface AuthResult {
	success: boolean;
	error?: string;
}

// ── Helpers internos ───────────────────────────────────────────────────────

async function syncUserToStore(user: User | null) {
	if (!user) {
		gameStore.update((s) => ({ ...s, playerId: null, playerName: '', avatarUrl: null }));
		return;
	}

	// Busca o perfil público do jogador
	const { data: profile } = await supabase
		.from('profiles')
		.select('username, avatar_url')
		.eq('id', user.id)
		.single();

	gameStore.setPlayer(
		user.id,
		profile?.username ?? user.email?.split('@')[0] ?? 'Jogador',
		profile?.avatar_url
	);
}

function formatAuthError(error: AuthError): string {
	// Traduz os erros mais comuns do Supabase Auth para português
	const messages: Record<string, string> = {
		'Invalid login credentials': 'E-mail ou senha incorretos.',
		'Email not confirmed': 'Confirme seu e-mail antes de entrar.',
		'User already registered': 'Este e-mail já está cadastrado.',
		'Password should be at least 6 characters': 'A senha deve ter ao menos 6 caracteres.',
		'Email rate limit exceeded': 'Muitas tentativas. Aguarde alguns minutos.'
	};
	return messages[error.message] ?? error.message;
}

// ── Serviço ────────────────────────────────────────────────────────────────

function createAuthService() {
	/**
	 * Inicia a escuta de mudanças de sessão.
	 * Deve ser chamado uma única vez no layout raiz (+layout.svelte).
	 *
	 * Retorna a função de cleanup para ser usada no onDestroy do Svelte.
	 */
	function init(): () => void {
		// Sincroniza a sessão atual ao inicializar
		supabase.auth.getSession().then(({ data }) => {
			syncUserToStore(data.session?.user ?? null);
		});

		// Escuta mudanças futuras (login, logout, refresh de token)
		const { data: listener } = supabase.auth.onAuthStateChange((_event, session) => {
			syncUserToStore(session?.user ?? null);
		});

		return () => listener.subscription.unsubscribe();
	}

	/** Cria uma conta com e-mail e senha */
	async function signUp(email: string, password: string, username: string): Promise<AuthResult> {
		const { data, error } = await supabase.auth.signUp({ email, password });
		if (error) return { success: false, error: formatAuthError(error) };
		if (!data.user) return { success: false, error: 'Erro desconhecido ao criar conta.' };

		// Cria o perfil público vinculado ao usuário
		const { error: profileError } = await supabase
			.from('profiles')
			.insert({ id: data.user.id, username });

		if (profileError) {
			return { success: false, error: 'Conta criada, mas falha ao salvar perfil.' };
		}

		return { success: true };
	}

	/** Faz login com e-mail e senha */
	async function signIn(email: string, password: string): Promise<AuthResult> {
		const { error } = await supabase.auth.signInWithPassword({ email, password });
		if (error) return { success: false, error: formatAuthError(error) };
		return { success: true };
	}

	/** Login social via OAuth (Google, GitHub, etc.) */
	async function signInWithOAuth(provider: 'google' | 'github' | 'discord'): Promise<AuthResult> {
		const { error } = await supabase.auth.signInWithOAuth({
			provider,
			options: {
				redirectTo: `${window.location.origin}/auth/callback`
			}
		});
		if (error) return { success: false, error: formatAuthError(error) };
		return { success: true };
	}

	/** Encerra a sessão do jogador */
	async function signOut(): Promise<void> {
		await supabase.auth.signOut();
	}

	/** Envia e-mail de recuperação de senha */
	async function resetPassword(email: string): Promise<AuthResult> {
		const { error } = await supabase.auth.resetPasswordForEmail(email, {
			redirectTo: `${window.location.origin}/auth/update-password`
		});
		if (error) return { success: false, error: formatAuthError(error) };
		return { success: true };
	}

	/** Atualiza o username exibido do jogador */
	async function updateUsername(username: string): Promise<AuthResult> {
		const { data } = await supabase.auth.getUser();
		if (!data.user) return { success: false, error: 'Usuário não autenticado.' };

		const { error } = await supabase
			.from('profiles')
			.update({ username, updated_at: new Date().toISOString() })
			.eq('id', data.user.id);

		if (error) return { success: false, error: 'Falha ao atualizar nome.' };

		gameStore.update((s) => ({ ...s, playerName: username }));
		return { success: true };
	}

	/** Retorna o usuário autenticado atualmente (null = anônimo) */
	async function getCurrentUser(): Promise<User | null> {
		const { data } = await supabase.auth.getUser();
		return data.user;
	}

	return {
		init,
		signUp,
		signIn,
		signInWithOAuth,
		signOut,
		resetPassword,
		updateUsername,
		getCurrentUser
	};
}

export const authService = createAuthService();
