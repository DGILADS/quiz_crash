<script lang="ts">
	import { gameService } from '$services/gameService';

	// URL do jogo HTML5 exportado — colocado em static/game/index.html
	const GAME_SRC = '/game/index.html';

	let iframeEl = $state<HTMLIFrameElement | null>(null);
	let isLoaded = $state(false);
	let hasError = $state(false);

	function handleLoad() {
		isLoaded = true;
		hasError = false;
		// Conecta o listener de mensagens assim que o jogo carrega
		gameService.connectToGame(iframeEl);
	}

	function handleError() {
		hasError = true;
		isLoaded = false;
	}
</script>

<section class="game-section" aria-label="Área do jogo">
	<div class="game-wrapper">
		{#if hasError}
			<!-- Exibido quando static/game/index.html ainda não existe -->
			<div class="game-placeholder" role="status">
				<span class="placeholder-icon">🚀</span>
				<h2>Jogo não encontrado</h2>
				<p>
					Exporte o Impact Quiz como HTML5 e coloque os arquivos em
					<code>static/game/</code>.
				</p>
				<p class="placeholder-hint">
					O arquivo principal deve se chamar <code>index.html</code>.
				</p>
			</div>
		{:else}
			{#if !isLoaded}
				<div class="game-loading" role="status" aria-live="polite">
					<div class="spinner" aria-hidden="true"></div>
					<span>Carregando o jogo…</span>
				</div>
			{/if}

			<!--
				iframe aponta para /game/index.html (static/game/index.html).
				allow="fullscreen" — necessário para jogos que usam Fullscreen API.
				sandbox com scripts e same-origin habilitados para que o jogo funcione.
			-->
			<iframe
				bind:this={iframeEl}
				src={GAME_SRC}
				title="Impact Quiz"
				class="game-frame"
				class:hidden={!isLoaded}
				allow="fullscreen"
				sandbox="allow-scripts allow-same-origin allow-pointer-lock allow-forms"
				onload={handleLoad}
				onerror={handleError}
			></iframe>
		{/if}
	</div>
</section>

<style>
	.game-section {
		flex: 1;
		display: flex;
		flex-direction: column;
		align-items: center;
		padding: 1.5rem 1rem 2rem;
	}

	.game-wrapper {
		position: relative;
		width: 100%;
		max-width: 960px;

		/* Mantém proporção 16:9; min-height evita que fique minúsculo em mobile */
		aspect-ratio: 16 / 9;
		min-height: 240px;

		background: #000;
		border-radius: var(--radius-lg);
		overflow: hidden;
		box-shadow: var(--shadow-lg), 0 0 0 1px var(--color-border);
	}

	.game-frame {
		position: absolute;
		inset: 0;
		width: 100%;
		height: 100%;
		border: none;
		transition: opacity 0.3s ease;
	}

	.game-frame.hidden {
		opacity: 0;
		pointer-events: none;
	}

	.game-loading,
	.game-placeholder {
		position: absolute;
		inset: 0;
		display: flex;
		flex-direction: column;
		align-items: center;
		justify-content: center;
		gap: 0.75rem;
		color: var(--color-text-muted);
		background: var(--color-surface);
		text-align: center;
		padding: 2rem;
	}

	.placeholder-icon {
		font-size: 3rem;
		line-height: 1;
	}

	.game-placeholder h2 {
		font-size: 1.4rem;
		color: var(--color-text);
		margin: 0;
	}

	.game-placeholder p {
		font-size: 0.9rem;
		max-width: 360px;
	}

	.placeholder-hint {
		color: var(--color-text-muted);
		font-size: 0.8rem !important;
	}

	code {
		background: var(--color-surface-alt);
		border: 1px solid var(--color-border);
		border-radius: var(--radius-sm);
		padding: 0.1em 0.35em;
		font-size: 0.85em;
		color: var(--color-accent);
	}

	.spinner {
		width: 36px;
		height: 36px;
		border: 3px solid var(--color-border);
		border-top-color: var(--color-primary);
		border-radius: 50%;
		animation: spin 0.8s linear infinite;
	}

	@keyframes spin {
		to {
			transform: rotate(360deg);
		}
	}

	/* ── Responsivo ────────────────────────────────────────────────── */

	/* Tablet: reduz padding lateral */
	@media (max-width: 768px) {
		.game-section {
			padding: 1rem 0.5rem 1.5rem;
		}
	}

	/* Mobile: ocupa toda a largura; solta o aspect-ratio para garantir altura mínima jogável */
	@media (max-width: 480px) {
		.game-section {
			padding: 0.25rem 0 0.5rem;
		}

		.game-wrapper {
			border-radius: var(--radius-md);
			max-width: 100%;
			/* Em landscape, o aspect-ratio é suficiente;
			   em portrait a largura é estreita — usa altura mínima maior */
			min-height: 280px;
		}
	}

	/* Telas muito pequenas em portrait (ex: 360×640): libera o aspect-ratio
	   e usa a altura disponível para o jogo não ficar espremido */
	@media (max-width: 400px) and (orientation: portrait) {
		.game-wrapper {
			aspect-ratio: unset;
			height: 72vw;
			min-height: 260px;
		}
	}
</style>
