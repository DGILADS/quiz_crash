/**
 * Cliente Supabase — singleton compartilhado por toda a aplicação.
 *
 * As variáveis de ambiente PUBLIC_* são expostas ao browser pelo SvelteKit
 * e devem existir no arquivo .env (copie de .env.example).
 */

import { createClient } from '@supabase/supabase-js';
import { PUBLIC_SUPABASE_URL, PUBLIC_SUPABASE_ANON_KEY } from '$env/static/public';
import type { Database } from './database.types';

export const supabase = createClient<Database>(
	PUBLIC_SUPABASE_URL,
	PUBLIC_SUPABASE_ANON_KEY,
	{
		auth: {
			// Persiste a sessão no localStorage para que o jogador continue logado
			// após fechar e reabrir o navegador.
			persistSession: true,
			autoRefreshToken: true
		}
	}
);
