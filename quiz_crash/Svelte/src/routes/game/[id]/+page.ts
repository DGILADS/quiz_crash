import { games, getGameById } from '$lib/games';
import type { EntryGenerator, PageLoad } from './$types';

export const prerender = true;

export const entries: EntryGenerator = () => games.map((g) => ({ id: g.id }));

export const load: PageLoad = ({ params }) => {
	return { game: getGameById(params.id) };
};
