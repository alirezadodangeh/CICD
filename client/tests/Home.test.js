import { describe, it, expect } from 'vitest';
import { mount } from '@vue/test-utils';
import Home from '../src/views/Home.vue';

describe('Home.vue', () => {
  it('renders title', () => {
    const wrapper = mount(Home);
    expect(wrapper.text()).toContain('صفحه اصلی');
  });

  it('shows loading state initially', () => {
    const wrapper = mount(Home);
    expect(wrapper.text()).toContain('در حال بارگذاری');
  });
});
