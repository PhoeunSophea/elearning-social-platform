<script setup>
import { ref } from 'vue'

/* Mock data — later this should come from course.tools once available via API/composable */
const props = defineProps({
  course: { type: Object, default: null },
})

/* Mock fallback data — once course.tools is provided by the API/composable, that will be used instead. */
const defaultTools = [
  { id: 1, name: 'Visual Studio Code', icon: '/images/tools/vscode.png', platforms: ['Mac', 'Window'] },
  { id: 2, name: 'Figma', icon: '/images/tools/figma.png', platforms: ['Mac', 'Window'] },
]

const tools = computed(() => props.course?.tools?.length ? props.course.tools : defaultTools)

const activePlatform = ref({})

function selectPlatform(tool, platform) {
  activePlatform.value[tool.id] = platform
}

function download(tool) {
  const platform = activePlatform.value[tool.id] || tool.platforms[0]
  // TODO: replace with real download link logic
  console.log(`Downloading ${tool.name} for ${platform}`)
}
</script>

<template>
  <div class="tools-content">
    <div class="tools-header">All Tools use for course</div>

    <div class="tool-list">
      <div v-for="tool in tools" :key="tool.id" class="tool-card">
        <img v-if="tool.icon" :src="tool.icon" :alt="tool.name" class="tool-icon" />
        <div v-else class="tool-icon-fallback">{{ tool.name.charAt(0) }}</div>

        <span class="tool-name">{{ tool.name }}</span>

        <div class="tool-actions">
          <button class="tool-download-btn" @click="download(tool)">
            <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="13" height="13">
              <path d="M21 15v4a2 2 0 0 1-2 2H5a2 2 0 0 1-2-2v-4" /><polyline points="7 10 12 15 17 10" /><line x1="12" y1="15" x2="12" y2="3" />
            </svg>
            Download
          </button>
          <button
            v-for="platform in tool.platforms"
            :key="platform"
            class="tool-platform-btn"
            :class="{ active: (activePlatform[tool.id] || tool.platforms[0]) === platform }"
            @click="selectPlatform(tool, platform)"
          >
            {{ platform }}
          </button>
        </div>
      </div>
    </div>
  </div>
</template>

<style scoped>
.tools-content {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.tools-header {
  background: #f1f5f9;
  color: #0f172a;
  font-size: 13px;
  font-weight: 700;
  text-align: center;
  padding: 12px;
  border-radius: 12px;
}

.tool-list {
  display: flex;
  flex-direction: column;
  gap: 12px;
}

.tool-card {
  display: flex;
  align-items: center;
  gap: 14px;
  background: #ffffff;
  border: 1px solid #f1f5f9;
  border-radius: 14px;
  padding: 14px 16px;
  flex-wrap: wrap;
}

.tool-icon {
  width: 36px;
  height: 36px;
  border-radius: 50%;    
  
  flex-shrink: 0;
}

.tool-icon-fallback {
  width: 36px;
  height: 36px;
  border-radius: 50%; 
  background: #dbeafe;
  color: #2563eb;
  font-weight: 800;
  font-size: 15px;
  display: flex;
  align-items: center;
  justify-content: center;
  flex-shrink: 0;
}

.tool-name {
  font-size: 13.5px;
  font-weight: 700;
  color: #0f172a;
  flex: 1;
  min-width: 120px;
}

.tool-actions {
  display: flex;
  align-items: center;
  gap: 8px;
}

.tool-download-btn {
  display: inline-flex;
  align-items: center;
  gap: 6px;
  background: #2563eb;
  color: #ffffff;
  border: none;
  font-size: 12px;
  font-weight: 700;
  padding: 8px 14px;
  border-radius: 9px;
  cursor: pointer;
}

.tool-platform-btn {
  background: #f1f5f9;
  color: #475569;
  border: none;
  font-size: 12px;
  font-weight: 700;
  padding: 8px 14px;
  border-radius: 9px;
  cursor: pointer;
}

.tool-platform-btn.active {
  background: #dbeafe;
  color: #2563eb;
}

/* ---- Responsive ---- */
@media (max-width: 480px) {
  .tool-card { flex-direction: column; align-items: flex-start; }
  .tool-actions { width: 100%; }
}
</style>