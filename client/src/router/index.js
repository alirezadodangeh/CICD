import { createRouter, createWebHistory } from 'vue-router';
import Home from '../views/Home.vue';
import Guide from '../views/Guide.vue';
import Tools from '../views/Tools.vue';

const routes = [
  { path: '/', name: 'Home', component: Home },
  { path: '/guide', name: 'Guide', component: Guide },
  { path: '/tools', name: 'Tools', component: Tools },
];

export default createRouter({
  history: createWebHistory(),
  routes,
});
