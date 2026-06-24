/**
 * gameService — camada de comunicação entre Svelte, jogo HTML5 e Supabase.
 *
 * Responsabilidades:
 *  1. Escutar mensagens postMessage vindas do iframe do jogo (HTML5 Export)
 *  2. Enviar comandos ao jogo via postMessage
 *  3. Sincronizar eventos do jogo com o gameStore
 *  4. [Futuro] Persistir dados no Supabase
 *
 * Protocolo de mensagens postMessage:
 *   { type: 'GAME_EVENT', payload: { ... } }  — jogo → Svelte
 *   { type: 'GAME_COMMAND', payload: { ... } } — Svelte → jogo
 */

import { gameStore } from '$stores/gameStore';
import type { RankingEntry } from '$stores/gameStore';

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

	/**
	 * Conecta o serviço ao iframe do jogo e inicia a escuta de eventos.
	 * Chamado pelo GameContainer assim que o iframe termina de carregar.
	 */
	function connectToGame(frame: HTMLIFrameElement | null) {
		disconnectFromGame();
		gameFrame = frame;

		messageHandler = (event: MessageEvent) => {
			// Aceita apenas mensagens do mesmo origem para segurança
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
	 * Expanda os cases conforme o protocolo do seu jogo.
	 */
	function handleGameEvent(data: unknown) {
		if (!isGameMessage(data)) return;

		const msg = data as GameMessage<GameEventType, Record<string, unknown>>;

		switch (msg.type) {
			case 'GAME_STARTED':
				gameStore.update((s) => ({ ...s, isPlaying: true, isGameOver: false }));
				break;

			case 'GAME_OVER':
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
				// Futuramente: salvarResultadoNoSupabase()
				break;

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

	// ── Supabase (stubs para implementação futura) ───────────────────────────

	/**
	 * [FUTURO] Busca o ranking global do Supabase.
	 * Substitua pelo cliente @supabase/supabase-js quando configurado.
	 */
	async function fetchRanking(): Promise<RankingEntry[]> {
		// const { data } = await supabase
		//   .from('leaderboard')
		//   .select('*')
		//   .order('score', { ascending: false })
		//   .limit(100);
		// return data ?? [];
		console.info('[gameService] fetchRanking: Supabase ainda não configurado.');
		return [];
	}

	/**
	 * [FUTURO] Salva o resultado da partida no Supabase.
	 */
	async function saveGameResult(score: number, phase: number): Promise<void> {
		// await supabase.from('game_results').insert({ score, phase, player_id: playerId });
		console.info('[gameService] saveGameResult: Supabase ainda não configurado.', { score, phase });
	}

	/**
	 * [FUTURO] Salva o progresso do jogador.
	 */
	async function saveProgress(): Promise<void> {
		// await supabase.from('player_progress').upsert({ ... });
		console.info('[gameService] saveProgress: Supabase ainda não configurado.');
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
		saveProgress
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
