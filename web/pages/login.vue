<script setup>
// disable default layout for login page
definePageMeta({
  layout: false
})

import { ref } from 'vue'
import { Vue3Lottie } from 'vue3-lottie'

const form = ref({
  email: '',
  password: '',
  rememberMe: false
})

const showPassword = ref(false)
const loading = ref(false)
const errorMessage = ref('')
const config = useRuntimeConfig()
const router = useRouter()
const token = useCookie('access_token', { maxAge: 60 * 60 * 24 * 7, sameSite: 'lax' })

const handleLogin = async () => {
  errorMessage.value = ''
  loading.value = true

  try {
    const response = await $fetch('/auth/login', {
      baseURL: `${config.public.apiBase}/api/v1/web`,
      method: 'POST',
      body: {
        username: form.value.email,
        password: form.value.password
      }
    })

    token.value = response.data.auth.token
    console.log('Login Success:', response)
    router.push('/')

  } catch (error) {
    errorMessage.value = error.data?.message || 'Login failed. Please check your credentials and try again!'
  } finally {
    loading.value = false
  }
}
</script>
<template>
  <div class="page-container">
    <!-- Main Card Container -->
    <div class="login-card-container">
      
      <!-- Left Side: Login Form -->
      <div class="form-section">
        <div class="form-content">
          
          <!-- Form Header (Logo + Title + Subtitle Centered) -->
          <div class="form-header">
            <div class="logo-container">
              <img :src="'/images/logo.png'" alt="Logo" class="brand-logo">
            </div>
            <h2 class="title">Welcome back to E-Learning Social Platform</h2>
            <p class="subtitle">Sign in to continue to your account</p>
          </div>

          <form @submit.prevent="handleLogin">
           
            <!-- Email or Phone -->
            <div class="input-group">
              <label>Email or Username</label>
              <input 
                v-model="form.email" 
                type="text" 
                placeholder="Enter your email or Username" 
                required 
              >
            </div>

            <!-- Password -->
            <div class="input-group">
              <label>Password</label>
              <div class="password-wrapper">
                <input 
                  v-model="form.password" 
                  :type="showPassword ? 'text' : 'password'" 
                  placeholder="Enter your password" 
                  required 
                >
                <span class="toggle-password" @click="showPassword = !showPassword">
                  👁️
                </span>
              </div>
            </div>

            <!-- Remember me & Forgot Password -->
            <div class="options-row">
              <label class="checkbox-label">
                <input type="checkbox" v-model="form.rememberMe">
                <span>Remember me</span>
              </label>
              <a href="#" class="forgot-link">Forgot Password?</a>
            </div>

            <p v-if="errorMessage" class="error-msg">{{ errorMessage }}</p>

            <!-- Sign In Button -->
            <button type="submit" :disabled="loading" class="login-btn">
              <span>{{ loading ? 'Signing in...' : 'Sign In' }}</span>
              <span class="arrow-icon">→</span>
            </button>
          </form>

          <!-- Footer Signup -->
          <p class="signup-footer">
            Don't have an account? <NuxtLink to="/signup">Sign Up</NuxtLink>
          </p>
        </div>
      </div>

      <!--Blue Background with Quote and Animation -->
      <div class="visual-section">
        <div class="content-wrapper">
          <div class="quote-container">
           
            <h3>Connect, Learn, and Grow.</h3>
            <p class="subtitle-text">
                Connect with friends, share your everyday moments, and discover new skills together.
            </p>

          </div>
          
          <div class="animation-container">
            <ClientOnly>
                <Vue3Lottie
                    animationLink="/animations/social_media.json"
                    :width="480"
                    :height="450"
                    :loop="true"
                    :autoplay="true"
                />
            </ClientOnly>
          </div>
        </div>
      </div>

    </div>
  </div>
</template>

<style scoped>
.form-header {
  text-align: center;
  margin-bottom: 20px;
}

.page-container {
  display: flex;
  justify-content: center;
  align-items: center;
  min-height: 100vh;

  font-family: sans-serif;
  padding: 20px;
  box-sizing: border-box;
}

.login-card-container {
  display: flex;
  width: 100%;
  max-width: 1050px;
  min-height: 650px;
  background: #ffffff;
  border-radius: 24px;
  overflow: hidden;
  box-shadow: 0 25px 50px -12px rgba(0, 0, 0, 0.25);
}

/* Left Section */
.form-section {
  flex: 1;
  display: flex;
  justify-content: center;
  align-items: center;
  padding: 40px;
  overflow-y: auto;
  max-height: 90vh;
  padding-top: 20px;
}

.form-content {
  width: 100%;
  max-width: 400px;
}

.logo-container {
  display: flex;
  justify-content: center;
  align-items: center;
  margin-bottom: 12px;
}

.logo-container img,
.brand-logo {
  max-width: 130px; 
  height: 40px;
  width: auto;
  object-fit: contain;
  display: block;
  flex-shrink: 0;
}
.logo-kai {
  color: #1e1b4b;
}
.logo-finn {
  color: #2563eb;
}

.title {
  margin-bottom: 4px;
  color: #0f172a;
  font-size: 24px;
  font-weight: 700;
}

.subtitle {
  color: #64748b;
  font-size: 13px;
  margin-bottom: 40px;
}

.input-group {
  margin-bottom: 18px;
}

.input-group label {
  display: block;
  font-size: 12px;
  font-weight: 600;
  margin-bottom: 5px;
  color: #334155;
}

.input-group input, 
.select-wrapper select {
  width: 100%;
  padding: 10px 14px;
  border: 1px solid #e2e8f0;
  border-radius: 10px;
  font-size: 13px;
  box-sizing: border-box;
  background-color: #f8fafc;
  color: #0f172a;
  transition: all 0.2s;
}

.select-wrapper select {
  appearance: none;
  background-image: url("data:image/svg+xml;charset=UTF-8,%3csvg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' fill='none' stroke='%2364748b' stroke-width='2' stroke-linecap='round' stroke-linejoin='round'%3e%3cpolyline points='6 9 12 15 18 9'%3e%3c/polyline%3e%3c/svg%3e");
  background-repeat: no-repeat;
  background-position: right 12px center;
  background-size: 16px;
  cursor: pointer;
}

.password-wrapper {
  position: relative;
}

.toggle-password {
  position: absolute;
  right: 12px;
  top: 50%;
  transform: translateY(-50%);
  cursor: pointer;
  font-size: 14px;
}

.input-group input:focus, 
.select-wrapper select:focus {
  outline: none;
  border-color: #2563eb;
  background-color: #fff;
  box-shadow: 0 0 0 3px rgba(37, 99, 235, 0.1);
}

.options-row {
  display: flex;
  justify-content: space-between;
  align-items: center;
  font-size: 12px;
  margin-bottom: 18px;
}

.checkbox-label {
  display: flex;
  align-items: center;
  gap: 6px;
  color: #475569;
  cursor: pointer;
}

.forgot-link {
  color: #2563eb;
  text-decoration: none;
  font-weight: 500;
}
.forgot-link:hover {
  text-decoration: underline;
}

.error-msg {
  color: #ef4444;
  font-size: 12px;
  margin-bottom: 12px;
}

.login-btn {
  width: 100%;
  padding: 11px;
  background: linear-gradient(135deg, #2563eb 0%, #1d4ed8 100%);
  color: white;
  border: none;
  border-radius: 10px;
  font-weight: 600;
  font-size: 14px;
  cursor: pointer;
  display: flex;
  justify-content: center;
  align-items: center;
  gap: 8px;
  transition: opacity 0.2s;
}

.login-btn:hover {
  opacity: 0.9;
}

.divider {
  text-align: center;
  position: relative;
  margin: 18px 0;
}

.divider::before {
  content: "";
  position: absolute;
  top: 50%;
  left: 0;
  right: 0;
  height: 1px;
  background: #e2e8f0;
}

.divider span {
  background: #fff;
  padding: 0 10px;
  position: relative;
  color: #94a3b8;
  font-size: 11px;
}

.signup-footer {
  text-align: center;
  font-size: 12px;
  color: #64748b;
}

.signup-footer a {
  color: #2563eb;
  text-decoration: none;
  font-weight: 600;
}

/* Right Section */
.visual-section {
  flex: 1.1;
  background: linear-gradient(135deg, #1e3a8a 0%, #172554 100%);
  display: flex;
  justify-content: center;
  align-items: center;
  color: white;
  padding: 40px;
  position: relative;
}

.content-wrapper {
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  width: 100%;
}

.quote-container {
  text-align: center;
  max-width: 380px;
  margin: 0 auto 24px auto;
}
.quote-mark {
  font-size: 40px;
  color: #60a5fa;
  line-height: 1;
  display: block;
  margin-bottom: 5px;
}

.quote-container h3 {
  font-size: 29px;
  font-weight: 600;
  line-height: 1.5;
  margin-bottom: 12px;
  color: #f8fafc;
}

.author {
  font-size: 13px;
  color: #93c5fd;
  margin-bottom: 15px;
}

.quote-line {
  width: 40px;
  height: 3px;
  background-color: #60a5fa;
  border-radius: 2px;
}

/*text_quote*/

.subtitle-text {
  color: #93c5fd;
  font-size: 13px;
  line-height: 1.5;
  font-weight: 400;
  margin: 0;
  opacity: 0.9;
}

.animation-container {
  display: flex;
  justify-content: center;
  align-items: center;
}

@media (max-width: 768px) {
  .visual-section {
    display: none;
  }
  .login-card-container {
    max-width: 450px;
  }
}
</style>
