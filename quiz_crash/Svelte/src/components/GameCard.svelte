<script lang="ts">
	import type { Game } from '$lib/games';

	interface Props {
		game: Game;
	}

	let { game }: Props = $props();
</script>

<article
	class="card"
	class:unavailable={!game.available}
	style="--accent: {game.accentColor}"
>
	<div class="card-icon">{game.icon}</div>
	<div class="card-body">
		<span class="card-category">{game.category}</span>
		<h2 class="card-title">{game.title}</h2>
		<p class="card-description">{game.description}</p>
	</div>
	<div class="card-footer">
		{#if game.available}
			<a href="/game/{game.id}" class="btn-play">Jogar</a>
		{:else}
			<span class="badge-soon">Em breve</span>
		{/if}
	</div>
</article>

<style>
	.card {
		background: var(--color-surface);
		border: 1px solid var(--color-border);
		border-radius: var(--radius-lg);
		padding: 1.5rem;
		display: flex;
		flex-direction: column;
		gap: 1rem;
		position: relative;
		overflow: hidden;
		transition:
			transform 0.2s ease,
			box-shadow 0.2s ease,
			border-color 0.2s ease;
	}

	.card::before {
		content: '';
		position: absolute;
		top: 0;
		left: 0;
		right: 0;
		height: 3px;
		background: var(--accent);
		opacity: 0.8;
	}

	.card:not(.unavailable):hover {
		transform: translateY(-4px);
		box-shadow: var(--shadow-lg);
		border-color: var(--accent);
	}

	.card.unavailable {
		opacity: 0.55;
	}

	.card-icon {
		font-size: 2.5rem;
		line-height: 1;
	}

	.card-body {
		flex: 1;
		display: flex;
		flex-direction: column;
		gap: 0.4rem;
	}

	.card-category {
		font-size: 0.72rem;
		font-weight: 700;
		text-transform: uppercase;
		letter-spacing: 0.09em;
		color: var(--accent);
	}

	.card-title {
		font-size: 1.2rem;
		font-weight: 700;
		color: var(--color-text);
		margin: 0;
	}

	.card-description {
		font-size: 0.875rem;
		color: var(--color-text-muted);
		line-height: 1.5;
	}

	.card-footer {
		display: flex;
		align-items: center;
	}

	.btn-play {
		display: inline-block;
		padding: 0.5rem 1.4rem;
		background: var(--accent);
		color: #fff;
		border-radius: var(--radius-md);
		font-weight: 700;
		font-size: 0.9rem;
		text-decoration: none;
		transition:
			opacity 0.2s ease,
			transform 0.2s ease;
	}

	.btn-play:hover {
		opacity: 0.85;
		transform: scale(1.04);
		color: #fff;
	}

	.badge-soon {
		display: inline-block;
		padding: 0.35rem 0.9rem;
		background: var(--color-surface-alt);
		color: var(--color-text-muted);
		border-radius: var(--radius-md);
		font-size: 0.78rem;
		font-weight: 700;
		letter-spacing: 0.06em;
		text-transform: uppercase;
		border: 1px solid var(--color-border);
	}
</style>
