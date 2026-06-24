/**
 * gameStore — estado global da sessão do jogador.
 *
 * Centraliza todos os dados que transitam entre o jogo HTML5 (via postMessage),
 * a interface Svelte e o backend Supabase.
 *
 * Uso:
 *   import { gameStore } from '$stores/gameStore';
 *   const score = $derived($gameStore.score);
 *   gameStore.update(s => ({ ...s, score: 100 }));
 */

import { writable, derived } from 'svelte/store';

// ── Tipos ──────────────────────────────────────────────────────────────────

export interface RankingEntry {
	rank: number;
	playerName: string;
	score: number;
	phase: number;
	createdAt: string;
}

export interface Achievement {
	id: string;
	name: string;
	description: string;
	unlockedAt: string | null;
}

export interface GameProgress {
	highestPhase: number;
	totalGamesPlayed: number;
	totalCorrectAnswers: number;
	totalQuestions: number;
	bestScore: number;
}

export interface GameState {
	// Identidade do jogador
	playerName: string;
	playerId: string | null;       // ID do Supabase Auth (null = anônimo)
	avatarUrl: string | null;

	// Sessão atual
	currentPhase: number;
	score: number;
	lives: number;
	streak: number;
	isPlaying: boolean;
	isPaused: boolean;
	isGameOver: boolean;

	// Persistência / Supabase
	ranking: RankingEntry[];
	achievements: Achievement[];
	progress: GameProgress;

	// UI
	isLoading: boolean;
	error: string | null;
}

// ── Estado inicial ─────────────────────────────────────────────────────────

const INITIAL_STATE: GameState = {
	playerName: '',
	playerId: null,
	avatarUrl: null,

	currentPhase: 1,
	score: 0,
	lives: 3,
	streak: 0,
	isPlaying: false,
	isPaused: false,
	isGameOver: false,

	ranking: [],
	achievements: [],
	progress: {
		highestPhase: 1,
		totalGamesPlayed: 0,
		totalCorrectAnswers: 0,
		totalQuestions: 0,
		bestScore: 0
	},

	isLoading: false,
	error: null
};

// ── Store principal ────────────────────────────────────────────────────────

function createGameStore() {
	const { subscribe, set, update } = writable<GameState>(INITIAL_STATE);

	return {
		subscribe,
		update,
		set,

		/** Reinicia a sessão mantendo dados do jogador */
		resetSession() {
			update((s) => ({
				...s,
				currentPhase: 1,
				score: 0,
				lives: 3,
				streak: 0,
				isPlaying: false,
				isPaused: false,
				isGameOver: false,
				error: null
			}));
		},

		/** Atualiza a pontuação incrementalmente */
		addScore(points: number) {
			update((s) => ({ ...s, score: s.score + points }));
		},

		/** Avança para a próxima fase */
		nextPhase() {
			update((s) => ({
				...s,
				currentPhase: s.currentPhase + 1,
				progress: {
					...s.progress,
					highestPhase: Math.max(s.progress.highestPhase, s.currentPhase + 1)
				}
			}));
		},

		/** Define o jogador após autenticação no Supabase */
		setPlayer(id: string, name: string, avatarUrl?: string | null) {
			update((s) => ({
				...s,
				playerId: id,
				playerName: name,
				avatarUrl: avatarUrl ?? null
			}));
		},

		/** Carrega o ranking vindo do Supabase */
		setRanking(ranking: RankingEntry[]) {
			update((s) => ({ ...s, ranking }));
		},

		/** Registra conquista desbloqueada */
		unlockAchievement(achievement: Achievement) {
			update((s) => ({
				...s,
				achievements: [...s.achievements, { ...achievement, unlockedAt: new Date().toISOString() }]
			}));
		},

		/** Sinaliza erro global */
		setError(error: string | null) {
			update((s) => ({ ...s, error }));
		}
	};
}

export const gameStore = createGameStore();

// ── Stores derivadas ───────────────────────────────────────────────────────

/** Precisão percentual do jogador na sessão atual */
export const accuracy = derived(gameStore, ($g) => {
	if ($g.progress.totalQuestions === 0) return 0;
	return Math.round(($g.progress.totalCorrectAnswers / $g.progress.totalQuestions) * 100);
});

/** Top 10 do ranking */
export const topRanking = derived(gameStore, ($g) => $g.ranking.slice(0, 10));
