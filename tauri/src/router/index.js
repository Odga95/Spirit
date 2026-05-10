import { createRouter, createWebHistory } from 'vue-router';
import CameraView from '../views/CameraView.vue';

const routes = [
  {
    path: '/',
    name: 'camera',
    component: CameraView,
    meta: { title: 'Spirit — Cámara' },
  },
  // Futuras rutas:
  // { path: '/dashboard', name: 'dashboard', component: () => import('../views/DashboardView.vue') },
  // { path: '/studio', name: 'studio', component: () => import('../views/AvatarStudioView.vue') },
  // { path: '/stream', name: 'stream', component: () => import('../views/StreamView.vue') },
  // { path: '/settings', name: 'settings', component: () => import('../views/SettingsView.vue') },
];

const router = createRouter({
  history: createWebHistory(),
  routes,
});

export default router;
