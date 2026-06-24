/**
 * gameService — camada de comunicação entre Svelte, jogo HTML5 e Supabase.
 *
 * Responsabilidades:
 *  1. Escutar mensagens postMessage vindas do iframe do jogo (HTML5 Export)
 *  2. Enviar comandos ao jogo via postMessage
 *  3. Sincronizar eventos do jogo com o gameStore
 *  4. Persistir dados no Supabase (ranking, progresso, conquistas)
 *
 * Protocolo de mensagens postMessage:
 *   { type: 'GAME_EVENT', payload: { ... } }  — jogo → Svelte
 *   { type: 'GAME_COMMAND', payload: { ... } } — Svelte → jogo
 */

import { get } from 'svelte/store';
import { supabase } from '$lib/supabase';
import { gameStore } from '$stores/gameStore';
import type { RankingEntry, Achievement } from '$stores/gameStore';

// ── Tipos de mensagem ──────────────────────────────────────────────────────

type GameEventType =
	| 'GAME_STARTED'
	| 'GAME_OVER'
	| 'PHASE_COMPLETE'
	| 'SCORE_UPDATE'
	| 'LIFE_LOST'
	| 'ACHIEVEMENT_UNLOCKED'
	| 'PLAYER_READY';

type GameCommandType =
	| 'START_GAME'
	| 'PAUSE_GAME'
	| 'RESUME_GAME'
	| 'SET_PLAYER_NAME'
	| 'REQUEST_SCORE';

interface GameMessage<T extends GameEventType | GameCommandType, P = unknown> {
	type: T;
	payload?: P;
}

// ── Serviço ────────────────────────────────────────────────────────────────

function createGameService() {
	let gameFrame: HTMLIFrameElement | null = null;
	let messageHandler: ((e: MessageEvent) => void) | null = null;

	// Registra o momento em que a partida começou para calcular duração
	let sessionStartTime: number | null = null;

	/**
	 * Conecta o serviço ao iframe do jogo e inicia a escuta de eventos.
	 * Chamado pelo GameContainer assim que o iframe termina de carregar.
	 */
	function connectToGame(frame: HTMLIFrameElement | null) {
		disconnectFromGame();
		gameFrame = frame;

		messageHandler = (event: MessageEvent) => {
			// Aceita apenas mensagens da mesma origem para segurança
			if (event.origin !== window.location.origin) return;
			handleGameEvent(event.data);
		};

		window.addEventListener('message', messageHandler);
	}

	/** Remove os listeners quando o componente é desmontado */
	function disconnectFromGame() {
		if (messageHandler) {
			window.removeEventListener('message', messageHandler);
			messageHandler = null;
		}
		gameFrame = null;
	}

	/**
	 * Processa eventos vindos do jogo HTML5 e atualiza o gameStore.
	 * Para cada evento relevante também persiste no Supabase.
	 */
	function handleGameEvent(data: unknown) {
		if (!isGameMessage(data)) return;

		const msg = data as GameMessage<GameEventType, Record<string, unknown>>;

		switch (msg.type) {
			case 'GAME_STARTED':
				sessionStartTime = Date.now();
				gameStore.update((s) => ({ ...s, isPlaying: true, isGameOver: false }));
				break;

			case 'GAME_OVER': {
				const state = get(gameStore);
				const duration = sessionStartTime
					? Math.round((Date.now() - sessionStartTime) / 1000)
					: null;
				sessionStartTime = null;

				gameStore.update((s) => ({
					...s,
					isPlaying: false,
					isGameOver: true,
					progress: {
						...s.progress,
						totalGamesPlayed: s.progress.totalGamesPlayed + 1,
						bestScore: Math.max(s.progress.bestScore, s.score)
					}
				}));

				// Persiste resultado e progresso em paralelo
				saveGameResult(state.score, state.currentPhase, {
					livesRemaining: state.lives,
					correctAnswers: state.progress.totalCorrectAnswers,
					totalQuestions: state.progress.totalQuestions,
					durationSeconds: duration
				});
				saveProgress();
				break;
			}

			case 'SCORE_UPDATE': {
				const points = (msg.payload?.points as number) ?? 0;
				gameStore.addScore(points);
				break;
			}

			case 'PHASE_COMPLETE':
				gameStore.nextPhase();
				break;

			case 'LIFE_LOST':
				gameStore.update((s) => ({ ...s, lives: Math.max(0, s.lives - 1) }));
				break;

			case 'ACHIEVEMENT_UNLOCKED': {
				const ach = msg.payload as { id: string; name: string; description: string };
				if (ach) {
					gameStore.unlockAchievement({ ...ach, unlockedAt: null });
					saveAchievement(ach);
				}
				break;
			}
		}
	}

	/** Envia um comando para o jogo via postMessage */
	function sendCommand<T extends GameCommandType>(type: T, payload?: unknown) {
		if (!gameFrame?.contentWindow) {
			console.warn('[gameService] iframe não está disponível.');
			return;
		}
		gameFrame.contentWindow.postMessage({ type, payload }, window.location.origin);
	}

	// ── Comandos públicos ────────────────────────────────────────────────────

	const startGame = (playerName: string) =>
		sendCommand('START_GAME', { playerName });

	const pauseGame = () => sendCommand('PAUSE_GAME');

	const resumeGame = () => sendCommand('RESUME_GAME');

	const setPlayerName = (name: string) =>
		sendCommand('SET_PLAYER_NAME', { name });

	// ── Supabase ─────────────────────────────────────────────────────────────

	/** Busca o ranking global (top 100) e atualiza a store. */
	async function fetchRanking(): Promise<RankingEntry[]> {
		gameStore.update((s) => ({ ...s, isLoading: true, error: null }));

		const { data, error } = await supabase
			.from('leaderboard')
			.select('rank, player_id, username, best_score, highest_phase')
			.order('rank', { ascending: true })
			.limit(100);

		if (error) {
			gameStore.setError('Falha ao carregar o ranking.');
			gameStore.update((s) => ({ ...s, isLoading: false }));
			return [];
		}

		const ranking: RankingEntry[] = (data ?? []).map((row) => ({
			rank: row.rank,
			playerName: row.username,
			score: row.best_score,
			phase: row.highest_phase,
			createdAt: ''
		}));

		gameStore.setRanking(ranking);
		gameStore.update((s) => ({ ...s, isLoading: false }));
		return ranking;
	}

	/** Salva o resultado de uma partida encerrada. */
	async function saveGameResult(
		score: number,
		phase: number,
		extras: {
			livesRemaining?: number;
			correctAnswers?: number;
			totalQuestions?: number;
			durationSeconds?: number | null;
		} = {}
	): Promise<void> {
		const { data: userData } = await supabase.auth.getUser();
		const playerId = userData?.user?.id;
		if (!playerId) return; // Não persiste sessões anônimas

		const { error } = await supabase.from('game_results').insert({
			player_id: playerId,
			score,
			phase,
			lives_remaining: extras.livesRemaining ?? 0,
			correct_answers: extras.correctAnswers ?? 0,
			total_questions: extras.totalQuestions ?? 0,
			duration_seconds: extras.durationSeconds ?? null
		});

		if (error) {
			console.error('[gameService] saveGameResult:', error.message);
		}
	}

	/** Atualiza (upsert) o progresso acumulado do jogador. */
	async function saveProgress(): Promise<void> {
		const { data: userData } = await supabase.auth.getUser();
		const playerId = userData?.user?.id;
		if (!playerId) return;

		const state = get(gameStore);

		const { error } = await supabase.from('player_progress').upsert(
			{
				player_id: playerId,
				highest_phase: state.progress.highestPhase,
				best_score: state.progress.bestScore,
				total_games_played: state.progress.totalGamesPlayed,
				total_correct_answers: state.progress.totalCorrectAnswers,
				total_questions: state.progress.totalQuestions,
				updated_at: new Date().toISOString()
			},
			{ onConflict: 'player_id' }
		);

		if (error) {
			console.error('[gameService] saveProgress:', error.message);
		}
	}

	/** Busca e aplica o progresso salvo no Supabase à store local. */
	async function loadProgress(): Promise<void> {
		const { data: userData } = await supabase.auth.getUser();
		const playerId = userData?.user?.id;
		if (!playerId) return;

		const { data, error } = await supabase
			.from('player_progress')
			.select('*')
			.eq('player_id', playerId)
			.single();

		if (error || !data) return;

		gameStore.update((s) => ({
			...s,
			progress: {
				highestPhase: data.highest_phase,
				bestScore: data.best_score,
				totalGamesPlayed: data.total_games_played,
				totalCorrectAnswers: data.total_correct_answers,
				totalQuestions: data.total_questions
			}
		}));
	}

	/** Salva uma conquista desbloqueada (ignora duplicatas via constraint único). */
	async function saveAchievement(ach: Pick<Achievement, 'id' | 'name' | 'description'>): Promise<void> {
		const { data: userData } = await supabase.auth.getUser();
		const playerId = userData?.user?.id;
		if (!playerId) return;

		const { error } = await supabase.from('achievements').insert({
			player_id: playerId,
			achievement_key: ach.id,
			name: ach.name,
			description: ach.description,
			unlocked_at: new Date().toISOString()
		});

		// Código 23505 = unique_violation — conquista já existia, não é erro real
		if (error && error.code !== '23505') {
			console.error('[gameService] saveAchievement:', error.message);
		}
	}

	/** Busca as conquistas do jogador e aplica na store. */
	async function loadAchievements(): Promise<void> {
		const { data: userData } = await supabase.auth.getUser();
		const playerId = userData?.user?.id;
		if (!playerId) return;

		const { data, error } = await supabase
			.from('achievements')
			.select('achievement_key, name, description, unlocked_at')
			.eq('player_id', playerId)
			.order('unlocked_at', { ascending: false });

		if (error || !data) return;

		const achievements: Achievement[] = data.map((row) => ({
			id: row.achievement_key,
			name: row.name,
			description: row.description,
			unlockedAt: row.unlocked_at
		}));

		gameStore.update((s) => ({ ...s, achievements }));
	}

	return {
		connectToGame,
		disconnectFromGame,
		startGame,
		pauseGame,
		resumeGame,
		setPlayerName,
		fetchRanking,
		saveGameResult,
		saveProgress,
		loadProgress,
		saveAchievement,
		loadAchievements
	};
}

// ── Helpers ────────────────────────────────────────────────────────────────

function isGameMessage(data: unknown): data is GameMessage<GameEventType> {
	return (
		typeof data === 'object' &&
		data !== null &&
		'type' in data &&
		typeof (data as Record<string, unknown>).type === 'string'
	);
}

// Singleton — uma única instância por sessão de navegador
export const gameService = createGameService();
