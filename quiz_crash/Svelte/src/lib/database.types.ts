/**
 * Tipagens do banco de dados Supabase.
 *
 * Geração automática (recomendado após criar as tabelas):
 *   npx supabase gen types typescript --project-id <id> > src/lib/database.types.ts
 *
 * As interfaces abaixo refletem o schema em supabase/schema.sql.
 *
 * Regras do supabase-js v2:
 *  - Todos os campos Update/Insert devem ser Record<string, unknown> (nunca `never`)
 *  - Relationships é obrigatório em cada tabela e view
 *  - CompositeTypes é obrigatório no schema raiz
 */

export interface Database {
	public: {
		Tables: {
			profiles: {
				Row: {
					id: string;
					username: string;
					avatar_url: string | null;
					created_at: string;
					updated_at: string;
				};
				Insert: {
					id: string;
					username: string;
					avatar_url?: string | null;
					created_at?: string;
					updated_at?: string;
				};
				Update: {
					username?: string;
					avatar_url?: string | null;
					updated_at?: string;
				};
				Relationships: [];
			};

			// Tabela imutável de log — nunca recebe UPDATE, apenas INSERT
			game_results: {
				Row: {
					id: string;
					player_id: string;
					score: number;
					phase: number;
					lives_remaining: number;
					correct_answers: number;
					total_questions: number;
					duration_seconds: number | null;
					created_at: string;
				};
				Insert: {
					id?: string;
					player_id: string;
					score: number;
					phase: number;
					lives_remaining?: number;
					correct_answers?: number;
					total_questions?: number;
					duration_seconds?: number | null;
					created_at?: string;
				};
				// Record<string, never> satisfaz Record<string, unknown> sem admitir
				// propriedades reais — previne chamadas acidentais a .update()
				Update: Record<string, never>;
				Relationships: [];
			};

			player_progress: {
				Row: {
					player_id: string;
					highest_phase: number;
					best_score: number;
					total_games_played: number;
					total_correct_answers: number;
					total_questions: number;
					updated_at: string;
				};
				Insert: {
					player_id: string;
					highest_phase?: number;
					best_score?: number;
					total_games_played?: number;
					total_correct_answers?: number;
					total_questions?: number;
					updated_at?: string;
				};
				Update: {
					highest_phase?: number;
					best_score?: number;
					total_games_played?: number;
					total_correct_answers?: number;
					total_questions?: number;
					updated_at?: string;
				};
				Relationships: [];
			};

			// Tabela imutável — conquistas não são editadas após desbloqueio
			achievements: {
				Row: {
					id: string;
					player_id: string;
					achievement_key: string;
					name: string;
					description: string;
					unlocked_at: string;
				};
				Insert: {
					id?: string;
					player_id: string;
					achievement_key: string;
					name: string;
					description: string;
					unlocked_at?: string;
				};
				Update: Record<string, never>;
				Relationships: [];
			};
		};

		Views: {
			leaderboard: {
				Row: {
					rank: number;
					player_id: string;
					username: string;
					avatar_url: string | null;
					best_score: number;
					highest_phase: number;
					total_games_played: number;
				};
				Relationships: [];
			};
		};

		Functions: Record<string, never>;
		Enums: Record<string, never>;
		CompositeTypes: Record<string, never>;
	};
}
