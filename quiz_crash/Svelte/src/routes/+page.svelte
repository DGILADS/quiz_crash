<script lang="ts">
	import GameContainer from '$components/GameContainer.svelte';
	import { gameStore } from '$stores/gameStore';

	// Estado reativo derivado da store global
	const playerName = $derived($gameStore.playerName);
	const currentPhase = $derived($gameStore.currentPhase);
	const score = $derived($gameStore.score);
</script>

<svelte:head>
	<title>Impact Quiz</title>
	<meta name="description" content="Plataforma web do Impact Quiz — teste seus conhecimentos!" />
</svelte:head>

<section class="hero">
	<h1 class="hero-title">Impact Quiz</h1>
	<p class="hero-subtitle">Teste seus conhecimentos e escale o ranking global</p>

	{#if playerName}
		<div class="player-info">
			<span>Jogador: <strong>{playerName}</strong></span>
			<span>Fase: <strong>{currentPhase}</strong></span>
			<span>Pontuação: <strong>{score}</strong></span>
		</div>
	{/if}
</section>

<GameContainer />

<style>
	.hero {
		text-align: center;
		padding: 2rem 1rem 1rem;
		background: linear-gradient(180deg, var(--color-surface) 0%, var(--color-bg) 100%);
	}

	.hero-title {
		font-size: clamp(2rem, 5vw, 3.5rem);
		font-weight: 800;
		letter-spacing: -0.02em;
		background: linear-gradient(135deg, #e63946 0%, #f4a261 100%);
		-webkit-background-clip: text;
		-webkit-text-fill-color: transparent;
		background-clip: text;
		margin: 0 0 0.5rem;
	}

	.hero-subtitle {
		font-size: clamp(0.9rem, 2vw, 1.1rem);
		color: var(--color-text-muted);
		margin: 0 0 1rem;
	}

	.player-info {
		display: flex;
		gap: 1.5rem;
		justify-content: center;
		flex-wrap: wrap;
		font-size: 0.9rem;
		color: var(--color-text-muted);
		padding: 0.75rem 1rem;
		background: var(--color-surface);
		border-radius: 0.5rem;
		width: fit-content;
		margin: 0 auto;
	}
</style>
