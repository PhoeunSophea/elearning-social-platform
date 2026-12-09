<script setup>
import FeedNavbar from '~/components/common/FeedNavbar.vue'
</script>

<template>
  <div class="layout-container">
    <!-- Navbar  -->
    <FeedNavbar />

    <!--  Content  Page -->
    <main class="page-content">
      <slot />
    </main>
  </div>
</template>

<style scoped>
.layout-container {
  min-height: 100vh;
  background-color: #eef2f7; 
}

.page-content {
  max-width: 1344px;     
  margin: 0 auto;
  padding: 24px 32px;    
  box-sizing: border-box;
}
</style>