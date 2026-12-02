import netlify from '@astrojs/netlify';
import solidJs from '@astrojs/solid-js';
import tailwind from '@astrojs/tailwind';
import { defineConfig } from 'astro/config';

export default defineConfig({
	integrations: [tailwind({ applyBaseStyles: false }), solidJs()],
	site: 'https://example.com',
	output: 'hybrid',
	adapter: netlify(),
});
