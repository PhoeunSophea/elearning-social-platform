<script setup>
const token = useCookie('access_token')

// no token -> login
if (!token.value) {
  navigateTo('/login')
} else {
  // ok -> feed
  navigateTo('/feed')
}
</script>

<template>
  <div></div>
</template>