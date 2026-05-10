import { createApp } from 'vue';
import { createPinia } from 'pinia';
import { createRouter, createWebHistory } from 'vue-router';

import App from './App.vue';
import CameraView from './views/CameraView.vue';

import './assets/styles/main.css';

// ── Router ──
const router = createRouter({
  history: createWebHistory(),
  routes: [
    {
      path: '/',
      name: 'camera',
      component: CameraView,
    },
  ],
});

// ── Pinia ──
const pinia = createPinia();

// ── App ──
const app = createApp(App);
app.use(pinia);
app.use(router);
app.mount('#app');
