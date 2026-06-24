<script lang="ts">
	import GameContainer from '$components/GameContainer.svelte';
	import type { PageData } from './$types';

	let { data }: { data: PageData } = $props();
	const game = $derived(data.game);
</script>

<svelte:head>
	<title>{game?.title ?? 'Jogo'} — Hub Game Connect</title>
</svelte:head>

{#if game?.available && game.src}
	<div class="game-header">
		<a href="/" class="back-link">← Hub</a>
		<span class="game-name">{game.title}</span>
	</div>
	<GameContainer src={game.src} title={game.title} />
{:else if game}
	<div class="state-screen">
		<span class="state-icon">{game.icon}</span>
		<h2>{game.title}</h2>
		<p>Este jogo ainda está em desenvolvimento. Aguarde novidades!</p>
		<a href="/" class="btn-back">← Voltar ao Hub</a>
	</div>
{:else}
	<div class="state-screen">
		<span class="state-icon">🎮</span>
		<h2>Jogo não encontrado</h2>
		<p>O jogo que você procura não existe ou foi removido.</p>
		<a href="/" class="btn-back">← Voltar ao Hub</a>
	</div>
{/if}

<style>
	.game-header {
		display: flex;
		align-items: center;
		gap: 1rem;
		padding: 0.75rem 1.5rem;
		background: var(--color-surface);
		border-bottom: 1px solid var(--color-border);
	}

	.back-link {
		font-size: 0.875rem;
		color: var(--color-text-muted);
		text-decoration: none;
		transition: color var(--transition);
		white-space: nowrap;
	}

	.back-link:hover {
		color: var(--color-text);
	}

	.game-name {
		font-size: 0.9rem;
		font-weight: 600;
		color: var(--color-text);
	}

	.state-screen {
		display: flex;
		flex-direction: column;
		align-items: center;
		justify-content: center;
		gap: 1rem;
		flex: 1;
		padding: 4rem 1.5rem;
		text-align: center;
	}

	.state-icon {
		font-size: 4rem;
		line-height: 1;
	}

	.state-screen h2 {
		font-size: 1.75rem;
		font-weight: 700;
		color: var(--color-text);
		margin: 0;
	}

	.state-screen p {
		color: var(--color-text-muted);
		max-width: 360px;
	}

	.btn-back {
		display: inline-block;
		margin-top: 0.5rem;
		padding: 0.5rem 1.4rem;
		background: var(--color-surface-alt);
		border: 1px solid var(--color-border);
		color: var(--color-text);
		border-radius: var(--radius-md);
		font-size: 0.9rem;
		font-weight: 600;
		text-decoration: none;
		transition: background var(--transition), border-color var(--transition);
	}

	.btn-back:hover {
		background: var(--color-surface);
		border-color: var(--color-text-muted);
		color: var(--color-text);
	}
</style>
