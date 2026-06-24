<script lang="ts">
	import GameCard from '$components/GameCard.svelte';
	import { games } from '$lib/games';
</script>

<svelte:head>
	<title>Hub Game Connect</title>
	<meta name="description" content="Hub Game Connect — escolha seu jogo e mergulhe na experiência." />
</svelte:head>

<section class="hub-hero">
	<h1 class="hub-title">Hub <span>Game Connect</span></h1>
	<p class="hub-subtitle">Escolha seu jogo e mergulhe na experiência</p>
</section>

<section class="games-section" aria-label="Lista de jogos">
	<div class="games-grid">
		{#each games as game}
			<GameCard {game} />
		{/each}
	</div>
</section>

<style>
	.hub-hero {
		text-align: center;
		padding: 3.5rem 1rem 2.5rem;
		background: linear-gradient(180deg, var(--color-surface) 0%, var(--color-bg) 100%);
	}

	.hub-title {
		font-size: clamp(2.5rem, 6vw, 4rem);
		font-weight: 800;
		letter-spacing: -0.02em;
		color: var(--color-text);
		margin: 0 0 0.6rem;
	}

	.hub-title span {
		background: linear-gradient(135deg, #e63946 0%, #f4a261 100%);
		-webkit-background-clip: text;
		-webkit-text-fill-color: transparent;
		background-clip: text;
	}

	.hub-subtitle {
		font-size: clamp(0.9rem, 2vw, 1.1rem);
		color: var(--color-text-muted);
		margin: 0;
	}

	.games-section {
		width: 100%;
		max-width: 1200px;
		margin: 0 auto;
		padding: 2.5rem 1.5rem 4rem;
	}

	.games-grid {
		display: grid;
		grid-template-columns: repeat(auto-fill, minmax(260px, 1fr));
		gap: 1.5rem;
	}

	@media (max-width: 640px) {
		.games-section {
			padding: 1.5rem 1rem 3rem;
		}

		.hub-hero {
			padding: 2rem 1rem 1.5rem;
		}
	}
</style>
