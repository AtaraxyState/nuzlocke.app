// vite.config.js
import { sveltekit } from '@sveltejs/kit/vite'

import path from 'path';
import { visualizer } from 'rollup-plugin-visualizer'
import { plugin as markdown } from 'vite-plugin-markdown'

/** @type {import('vite').UserConfig} */
const config = {
  plugins: [visualizer(), markdown({ mode: ['html'] }), sveltekit()],
  resolve: {
    alias: {
      $docs: path.resolve('./src/docs'),
      $c: path.resolve('./src/lib/components'),
      $utils: path.resolve('./src/lib/utils'),
      $data: path.resolve('./src/lib/data'),
      $store: path.resolve('./src/lib/store.js'),
      $icons: path.resolve('./src/lib/components/icons/IconSet.ts')
    }
  },

  server: {
    fs: {
      allow: [
        '..',
        '.',
        './node_modules',
        '../..',
        process.cwd(),
        path.resolve(process.cwd(), '..'),
        path.resolve(process.cwd(), 'node_modules')
      ],
      strict: false
    },
    host: true,
    port: 5173
  },

  build: {
    sourcemap: true,
    target: ['es2020']
  }
};

export default config;
