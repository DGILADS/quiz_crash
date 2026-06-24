export interface Game {
	id: string;
	title: string;
	description: string;
	category: string;
	accentColor: string;
	available: boolean;
	src?: string;
	icon: string;
}

export const games: Game[] = [
	{
		id: 'impact-quiz',
		title: 'Impact Quiz',
		description: 'Teste seus conhecimentos sobre temas de ciência e responda antes do impacto do meteóro.',
		category: 'Quiz',
		accentColor: '#e63946',
		available: true,
		src: '/game/index.html',
		icon: '🧠'
	},
	{
		id: 'game-2',
		title: 'Em Breve',
		description: 'Um novo jogo chegando em breve. Fique ligado!',
		category: 'Aventura',
		accentColor: '#6e40c9',
		available: false,
		icon: '⚔️'
	},
	{
		id: 'game-3',
		title: 'Em Breve',
		description: 'Mais um jogo em desenvolvimento. Aguarde!',
		category: 'Puzzle',
		accentColor: '#1a8fe3',
		available: false,
		icon: '🧩'
	},
	{
		id: 'game-4',
		title: 'Em Breve',
		description: 'Novidade chegando em breve. Prepare-se!',
		category: 'Estratégia',
		accentColor: '#3fb950',
		available: false,
		icon: '🏆'
	}
];

export function getGameById(id: string): Game | undefined {
	return games.find((g) => g.id === id);
}
