<script setup>
import { ref, computed } from 'vue'
import LeftMenu from '~/components/common/LeftMenu.vue'

useHead({ title: 'Group Join' })

const activeTab = ref('join')

// TODO: replace with real API data later
const followerGroups = ref([
  { id: 1, name: 'Frontend Devs', cover: '/images/frontend.png', members: '40K', postsPerDay: 6, friendAvatars: ['/images/men1.png', '/images/women1.png'], isJoined: false },
  { id: 2, name: 'UX/UI Cambodia', cover: '/images/uxui_gp.png', members: '400K', postsPerDay: 8, friendAvatars: ['/images/women2.png'], isJoined: false },
  { id: 3, name: 'Go Fiber Backend', cover: '/images/backend.png', members: '40K', postsPerDay: 10, friendAvatars: ['/images/men2.png', '/images/men3.png'], isJoined: false },
  { id: 4, name: 'Vue.js Learners', cover: '/images/vue_js.png', members: '4K', postsPerDay: 9, friendAvatars: ['/images/women3.png'], isJoined: false },
])

const suggestedGroups = ref([
  { id: 6, name: 'Home Cooking', cover: '/images/cooking.png', members: '400K', postsPerDay: 6, friendAvatars: [], isJoined: false },
  { id: 7, name: 'អ្នកសរសេរកូដ អនាថា', cover: '/images/group_it2.png', members: '10.4K', postsPerDay: 7, friendAvatars: [], isJoined: false },
  { id: 8, name: 'Amazing Nature', cover: '/images/group_nature.png', members: '7.7K', postsPerDay: 6, friendAvatars: [], isJoined: false },
  { id: 9, name: 'IT Support Cambodia', cover: '/images/it_group.png', members: '400K', postsPerDay: 300, friendAvatars: [], isJoined: false },
])

const myGroups = computed(() => {
  return [...followerGroups.value, ...suggestedGroups.value].filter(g => g.isJoined)
})

function toggleJoin(group) {
  group.isJoined = !group.isJoined
}

</script>

<template>
  <div class="page-wrapper">
    <div class="page-layout">
      <aside class="left-col">
        <LeftMenu />
      </aside>

      <main class="group-panel">
        <div class="tabs">
          <button
            class="tab-btn"
            :class="{ active: activeTab === 'join' }"
            @click="activeTab = 'join'"
          >
            Group Join
          </button>
          <button
            class="tab-btn"
            :class="{ active: activeTab === 'my' }"
            @click="activeTab = 'my'"
          >
            My Group
          </button>
        </div>

        <!-- ===== Group Join tab ===== -->
        <div v-if="activeTab === 'join'" class="tab-content">

          <section class="group-section">
            <div class="section-heading">
              <div>
                <h2 class="section-title">Follower's Group</h2>
                <p>Discover communities your friends enjoy.</p>
              </div>
              <span class="group-count">{{ followerGroups.length }} groups</span>
            </div>
              <div class="card-grid">
                <div v-for="g in followerGroups" :key="g.id" class="group-card">
                  <div class="card-cover">
                    <img :src="g.cover" :alt="g.name" />
                  </div>
                  <div class="card-body">
                    <strong class="card-name">{{ g.name }}</strong>
                    <div class="card-meta">
                      <span>{{ g.members }} members</span>
                      <span class="dot">•</span>
                      <span>{{ g.postsPerDay }} posts/day</span>
                    </div>
                    <div class="card-friends" v-if="g.friendAvatars.length">
                      <div class="friend-avatars">
                        <img v-for="(a, i) in g.friendAvatars" :key="i" :src="a" alt="" />
                      </div>
                      <span class="friend-label">Friends are members</span>
                    </div>
                    <button
                      class="join-btn"
                      :class="{ joined: g.isJoined }"
                      @click="toggleJoin(g)"
                    >
                      {{ g.isJoined ? 'Joined' : 'Join Group' }}
                    </button>
                  </div>
                </div>
              </div>
          </section>

          <section class="group-section">
            <div class="section-heading">
              <div>
                <h2 class="section-title">More suggestions</h2>
                <p>Find a group that matches your interests.</p>
              </div>
              <span class="group-count">{{ suggestedGroups.length }} groups</span>
            </div>
              <div class="card-grid">
                <div v-for="g in suggestedGroups" :key="g.id" class="group-card">
                  <div class="card-cover">
                    <img :src="g.cover" :alt="g.name" />
                  </div>
                  <div class="card-body">
                    <strong class="card-name">{{ g.name }}</strong>
                    <div class="card-meta">
                      <span>{{ g.members }} members</span>
                      <span class="dot">•</span>
                      <span>{{ g.postsPerDay }} posts/day</span>
                    </div>
                    <button
                      class="join-btn"
                      :class="{ joined: g.isJoined }"
                      @click="toggleJoin(g)"
                    >
                      {{ g.isJoined ? 'Joined' : 'Join Group' }}
                    </button>
                  </div>
                </div>
              </div>
          </section>

        </div>

        <!-- ===== My Group tab ===== -->
        <div v-else class="tab-content">
          <section class="group-section">
            <h2 class="section-title">Groups you've joined</h2>

            <div v-if="myGroups.length === 0" class="empty-state">
              You haven't joined any group yet — switch to "Group Join" to find one.
            </div>

            <div v-else class="card-grid">
                <div v-for="g in myGroups" :key="g.id" class="group-card">
                  <div class="card-cover">
                    <img :src="g.cover" :alt="g.name" />
                  </div>
                  <div class="card-body">
                    <strong class="card-name">{{ g.name }}</strong>
                    <div class="card-meta">
                      <span>{{ g.members }} members</span>
                      <span class="dot">•</span>
                      <span>{{ g.postsPerDay }} posts/day</span>
                    </div>
                    <button class="join-btn joined" @click="toggleJoin(g)">
                      Joined
                    </button>
                  </div>
                </div>
            </div>
          </section>
        </div>

      </main>
    </div>
  </div>
</template>

<style scoped>
.page-wrapper {
  width: 100%;
  box-sizing: border-box;
}

.page-layout {
  display: grid;
  grid-template-columns: 260px minmax(0, 1fr);
  align-items: flex-start;
  gap: 24px;
  margin-top: 24px;
}

.group-panel {
  flex: 1;
  background: #fff;
  border: 1px solid #edf2f7;
  border-radius: 20px;
  padding: 28px;
  box-shadow: 0 10px 30px rgba(15, 23, 42, 0.05);
  min-width: 0;
}

.tabs {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 8px;
  margin-bottom: 24px;
  background: #f8fafc;
  padding: 6px;
  border-radius: 16px;
  max-width: 360px;
}

.tab-btn {
  border: 0;
  background: transparent;
  padding: 12px 0;
  border-radius: 12px;
  font-size: 14px;
  font-weight: 700;
  color: #94a3b8;
  cursor: pointer;
  transition: all 0.2s ease;
}

.tab-btn.active {
  background: linear-gradient(135deg, #1d4ed8, #3b82f6);
  color: #fff;
  box-shadow: 0 4px 12px rgba(37, 99, 235, 0.25);
}

.tab-content {
  display: flex;
  flex-direction: column;
  gap: 32px;
}

.group-section {
  display: flex;
  flex-direction: column;
  gap: 16px;
}

.section-heading {
  display: flex;
  align-items: flex-end;
  justify-content: space-between;
  gap: 16px;
}

.section-heading p {
  margin: 5px 0 0;
  color: #94a3b8;
  font-size: 13px;
}

.group-count {
  flex-shrink: 0;
  color: #2563eb;
  background: #eff6ff;
  border-radius: 999px;
  padding: 6px 10px;
  font-size: 12px;
  font-weight: 700;
}

.section-title {
  font-size: 17px;
  font-weight: 800;
  color: #0f172a;
  margin: 0;
}

.card-grid {
  display: grid;
  grid-template-columns: repeat(4, minmax(0, 1fr));
  gap: 16px;
}

.group-card {
  border: 1px solid #edf2f7;
  border-radius: 14px;
  overflow: hidden;
  background: #fff;
  display: flex;
  flex-direction: column;
  transition: box-shadow 0.2s ease, transform 0.2s ease;
}

.group-card:hover {
  box-shadow: 0 8px 20px rgba(15, 23, 42, 0.08);
  transform: translateY(-2px);
}

.card-cover {
  width: 100%;
  height: 128px;
  background: #eef4ff;
  overflow: hidden;
}

.card-cover img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  display: block;
}

.card-body {
  flex: 1;
  padding: 14px;
  display: flex;
  flex-direction: column;
  gap: 8px;
}

.card-name {
  font-size: 14px;
  color: #0f172a;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

.card-meta {
  font-size: 12px;
  color: #94a3b8;
  display: flex;
  align-items: center;
  gap: 4px;
  white-space: nowrap;
}

.card-meta .dot {
  color: #cbd5e1;
}

.card-friends {
  display: flex;
  align-items: center;
  gap: 8px;
}

.friend-avatars {
  display: flex;
}

.friend-avatars img {
  width: 22px;
  height: 22px;
  border-radius: 50%;
  border: 2px solid #fff;
  object-fit: cover;
  margin-left: -8px;
}

.friend-avatars img:first-child {
  margin-left: 0;
}

.friend-label {
  font-size: 11px;
  color: #94a3b8;
}

.join-btn {
  margin-top: auto;
  border: 0;
  border-radius: 10px;
  background: linear-gradient(135deg, #2563eb, #3b82f6);
  color: #fff;
  font-size: 13px;
  font-weight: 700;
  padding: 9px 0;
  cursor: pointer;
  transition: all 0.2s ease;
}

.join-btn:hover {
  box-shadow: 0 4px 12px rgba(37, 99, 235, 0.25);
  transform: translateY(-1px);
}

.join-btn.joined {
  background: #f1f5f9;
  color: #475569;
}

.empty-state {
  text-align: center;
  padding: 40px 0;
  color: #94a3b8;
  font-size: 14px;
}

@media (max-width: 900px) {
  .page-layout {
    grid-template-columns: 1fr;
  }
  .group-panel {
    max-width: 100%;
  }
  .card-grid {
    grid-template-columns: repeat(2, minmax(0, 1fr));
  }
}

@media (max-width: 560px) {
  .group-panel {
    padding: 20px;
    border-radius: 16px;
  }
  .section-heading {
    align-items: flex-start;
  }
  .group-count {
    display: none;
  }
  .card-grid {
    grid-template-columns: 1fr;
  }
}
</style>
