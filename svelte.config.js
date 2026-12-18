import preprocess from 'svelte-preprocess';
import vercel from '@sveltejs/adapter-vercel';

export default {
  kit: {
    adapter: vercel(),
    alias: {
      $docs: 'src/docs',
      $c: 'src/lib/components',
      $utils: 'src/lib/utils',
      $data: 'src/lib/data',
      $store: 'src/lib/store.js',
      $icons: 'src/lib/components/icons/IconSet.ts'
    }
  },

  preprocess: [
    preprocess({
      postcss: true
    })
  ]
};
