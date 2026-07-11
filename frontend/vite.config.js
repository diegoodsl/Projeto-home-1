import { defineConfig } from 'vite';
import react from '@vitejs/plugin-react';

// Em dev, o Vite roda na 5173 e faz proxy de /api para o backend (3001),
// então o frontend chama sempre caminhos relativos (/api/...).
export default defineConfig({
  plugins: [react()],
  server: {
    port: 5173,
    proxy: {
      '/api': {
        target: 'http://localhost:3001',
        changeOrigin: true,
      },
    },
  },
});
