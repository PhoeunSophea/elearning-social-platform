<script setup>
defineProps({
  categories: { type: Array, default: () => [] },
  activeCategory: { type: String, default: 'general' }
})
defineEmits(['select'])

const topTopics = [
  'WebDevelopment', 'PersonalFinance', 'Travel', 'Fitness', 'Cooking',
  'Startup', 'RemoteWork', 'CareerAdvice', 'Cybersecurity', 'MachineLearning'
]
</script>

<template>
  <aside class="left-col">
    <nav class="quick-access-card">
      <button
        v-for="cat in categories"
        :key="cat.key"
        class="quick-access-item"
        :class="{ active: activeCategory === cat.key }"
        @click="$emit('select', cat.key)"
      >
        <span class="item-accent"></span>
        <span class="item-icon">
          <svg v-if="cat.icon === 'grid'" xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><rect x="3" y="3" width="7" height="7"/><rect x="14" y="3" width="7" height="7"/><rect x="14" y="14" width="7" height="7"/><rect x="3" y="14" width="7" height="7"/></svg>
          <svg v-else-if="cat.icon === 'heart'" xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M2 9.5a5.5 5.5 0 0 1 9.591-3.676.56.56 0 0 0 .818 0A5.49 5.49 0 0 1 22 9.5c0 2.29-1.5 4-3 5.5l-5.492 5.313a2 2 0 0 1-3 .019L5 15c-1.5-1.5-3-3.2-3-5.5"/></svg>
          <svg v-else-if="cat.icon === 'layers'" xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polygon points="12 2 2 7 12 12 22 7 12 2"/><polyline points="2 17 12 22 22 17"/><polyline points="2 12 12 17 22 12"/></svg>
          <svg v-else-if="cat.icon === 'code'" xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><polyline points="16 18 22 12 16 6"/><polyline points="8 6 2 12 8 18"/></svg>
          <svg v-else-if="cat.icon === 'bookmark'" xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M19 21l-7-5-7 5V5a2 2 0 0 1 2-2h10a2 2 0 0 1 2 2z"/></svg>
          <svg v-else xmlns="http://www.w3.org/2000/svg" width="16" height="16" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M8 21h8M12 17v4M7 4h10v5a5 5 0 0 1-10 0V4z"/><path d="M17 4h3a2 2 0 0 1-2 4M7 4H4a2 2 0 0 0 2 4"/></svg>
        </span>
        <span class="item-label">{{ cat.label }}</span>
        <span v-if="cat.count" class="item-count">{{ cat.count }}</span>
      </button>
    </nav>

    <div class="side-card">
      <h4 class="side-title">Top Topics</h4>
      <div class="topic-cloud">
        <span v-for="topic in topTopics" :key="topic" class="topic-chip">#{{ topic }}</span>
      </div>
    </div>
  </aside>
</template>

<style scoped>
.left-col {
  display: flex;
  flex-direction: column;
  gap: 16px;
  position: sticky;
  top: 84px;
}

.quick-access-card {
  background: #ffffff;
  border-radius: 18px;
  border: 1px solid #f1f5f9;
  padding: 10px;
  display: flex;
  flex-direction: column;
  gap: 2px;
}

.quick-access-item {
  display: flex;
  align-items: center;
  gap: 10px;
  padding: 11px 14px;
  border-radius: 12px;
  border: none;
  background: none;
  font-size: 14px;
  font-weight: 600;
  color: #475569;
  cursor: pointer;
  text-align: left;
  transition: background 0.15s ease, color 0.15s ease;
}

.item-icon {
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}

.item-accent {
  display: none;
}

.item-label {
  flex: 1;
  min-width: 0;
}

.item-count {
  font-size: 11px;
  font-weight: 700;
  padding: 2px 8px;
  border-radius: 20px;
  background: #f1f5f9;
  color: #64748b;
  flex-shrink: 0;
}

.quick-access-item.active .item-count {
  background: rgba(255, 255, 255, 0.25);
  color: #ffffff;
}

.quick-access-item:hover {
  background: #f8fafc;
  color: #1e293b;
}

.quick-access-item.active {
  background: linear-gradient(90deg, #2563eb, #3b82f6);
  color: #ffffff;
}

.side-card {
  background: #ffffff;
  border: 1px solid #f1f5f9;
  border-radius: 18px;
  padding: 16px;
}

.side-title {
  font-size: 14px;
  font-weight: 800;
  color: #1e293b;
  margin: 0 0 12px 0;
}

.topic-cloud {
  display: flex;
  flex-wrap: wrap;
  gap: 8px;
}

.topic-chip {
  font-size: 12px;
  font-weight: 700;
  color: #475569;
  background: #f8fafc;
  border: 1px solid #eef2f7;
  padding: 7px 12px;
  border-radius: 20px;
  cursor: pointer;
  transition: background 0.15s ease, color 0.15s ease, border-color 0.15s ease;
}

.topic-chip:hover {
  background: #eff6ff;
  color: #2563eb;
  border-color: #dbeafe;
}
</style>