<script setup>
import { ref } from 'vue'

const form = ref({
  name: '',
  email: '',
  message: '',
})

const submitting = ref(false)
const submitted = ref(false)
const errorMessage = ref('')

async function handleSubmit() {
  errorMessage.value = ''

  if (!form.value.name.trim() || !form.value.email.trim() || !form.value.message.trim()) {
    errorMessage.value = 'Please fill in all fields.'
    return
  }

  submitting.value = true
  try {
    // TODO: replace with real API call, e.g. await apiFetch('/contact', { method: 'POST', body: form.value })
    await new Promise(resolve => setTimeout(resolve, 600))
    submitted.value = true
    form.value = { name: '', email: '', message: '' }
  } catch (e) {
    errorMessage.value = 'Something went wrong. Please try again.'
  } finally {
    submitting.value = false
  }
}
</script>

<template>
  <div class="contact-page">
    <div class="contact-row">
      <!-- Left: intro -->
      <div class="contact-intro">
        <div class="intro-title-box">
            <svg viewBox="0 0 24 24" fill="currentColor" width="20" height="20"><path d="M21.9 4.6c.3-1.2-.5-1.8-1.5-1.4L2.7 10.4c-1.2.5-1.2 1.2-.2 1.5l4.5 1.4 1.7 5.2c.2.6.4.8.9.8.4 0 .6-.2.9-.5l2.1-2 4.4 3.2c.8.5 1.4.2 1.6-.7l3.3-14.7z" /></svg>
            Let's Get In Touch
        </div>
        <div class="intro-desc-box">
          Have a question, feedback, or just want to say hello? Fill out the form and our team will get back to you as soon as possible.
        </div>
      </div>

      <!-- Right: form -->
      <form class="contact-form" @submit.prevent="handleSubmit">
        <input
          v-model="form.name"
          type="text"
          placeholder="Input your name"
          class="form-input"
        />
        <input
          v-model="form.email"
          type="email"
          placeholder="Input your email"
          class="form-input"
        />
        <textarea
          v-model="form.message"
          placeholder="Input your message"
          class="form-textarea"
          rows="6"
        ></textarea>

        <p v-if="errorMessage" class="form-error">{{ errorMessage }}</p>
        <p v-if="submitted" class="form-success">Thanks! Your message has been sent.</p>

        <button type="submit" class="submit-btn" :disabled="submitting">
          {{ submitting ? 'Sending...' : 'Submit' }}
        </button>
      </form>
    </div>

    <!-- Footer: Visit Us / Follow Us -->
    <div class="contact-footer">
      <div class="footer-left">
        <span class="footer-heading">Visit Us</span>
        <div class="footer-line">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="14" height="14"><path d="M21 10c0 7-9 13-9 13s-9-6-9-13a9 9 0 0 1 18 0z" /><circle cx="12" cy="10" r="3" /></svg>
          #1,3A, St.1, Borey Piphup Thmey Chamkar Doun, Phnom Penh
        </div>
        <div class="footer-line">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" width="14" height="14"><path d="M22 16.92v3a2 2 0 0 1-2.18 2 19.79 19.79 0 0 1-8.63-3.07 19.5 19.5 0 0 1-6-6 19.79 19.79 0 0 1-3.07-8.67A2 2 0 0 1 4.11 2h3a2 2 0 0 1 2 1.72c.127.96.361 1.903.7 2.81a2 2 0 0 1-.45 2.11L8.09 9.91a16 16 0 0 0 6 6l1.27-1.27a2 2 0 0 1 2.11-.45c.907.339 1.85.573 2.81.7A2 2 0 0 1 22 16.92z" /></svg>
          096 738 5255
        </div>
      </div>

      <div class="footer-right">
        <span class="footer-follow-label">Follow Us</span>
        <a href="#" class="social-btn" aria-label="Facebook">
          <svg viewBox="0 0 24 24" fill="currentColor" width="16" height="16"><path d="M22 12a10 10 0 1 0-11.56 9.88v-6.99H7.9V12h2.54V9.8c0-2.5 1.49-3.89 3.78-3.89 1.1 0 2.24.2 2.24.2v2.46h-1.26c-1.24 0-1.63.77-1.63 1.56V12h2.78l-.44 2.89h-2.34v6.99A10 10 0 0 0 22 12z" /></svg>
        </a>
        <a href="#" class="social-btn" aria-label="Telegram">
          <svg viewBox="0 0 24 24" fill="currentColor" width="16" height="16"><path d="M21.9 4.6c.3-1.2-.5-1.8-1.5-1.4L2.7 10.4c-1.2.5-1.2 1.2-.2 1.5l4.5 1.4 1.7 5.2c.2.6.4.8.9.8.4 0 .6-.2.9-.5l2.1-2 4.4 3.2c.8.5 1.4.2 1.6-.7l3.3-14.7z" /></svg>
        </a>
      </div>
    </div>
  </div>
</template>

<style scoped>
.contact-page {
  width: 100%;
  box-sizing: border-box;
  display: flex;
  flex-direction: column;
  gap: 20px;
}

/* ---- Main card ---- */
.contact-row {
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 20px;
}

/* ---- Left intro (own card) ---- */
.contact-intro {
  display: flex;
  flex-direction: column;
  gap: 14px;
  background: #ffffff;
  border: 1px solid #f1f5f9;
  border-radius: 22px;
  padding: 24px;
}

.intro-title-box {
  display: flex;
  align-items: center;
  justify-content: center;
  gap: 10px;
  background: #dbeafe;
  color: #1d4ed8;
  font-size: 18px;
  font-weight: 800;
  text-align: center;
  padding: 12px 20px;  
  border-radius: 14px;
}

/* ថ្មី */
.intro-desc-box {
  flex: 1;
  background: #f8fafc;
  border: 1px solid #f1f5f9;
  border-radius: 14px;
  padding: 20px;
  font-size: 14px;
  line-height: 1.7;
  color: #64748b;
  min-height: 380px;  
}

/* ---- Right form (own card) ---- */
.contact-form {
  display: flex;
  flex-direction: column;
  gap: 14px;
  background: #ffffff;
  border: 1px solid #f1f5f9;
  border-radius: 22px;
  padding: 24px;
}

.form-input,
.form-textarea {
  border: 1px solid #f1f5f9;
  background: #f8fafc;
  border-radius: 12px;
  padding: 14px 16px;
  font-size: 13.5px;
  color: #0f172a;
  font-family: inherit;
  outline: none;
  transition: border-color 0.15s;
}

.form-input:focus,
.form-textarea:focus {
  border-color: #2563eb;
  background: #ffffff;
}

.form-textarea {
  resize: vertical;
  min-height: 200px; 
}

.form-error {
  color: #dc2626;
  font-size: 12.5px;
  margin: 0;
}

.form-success {
  color: #16a34a;
  font-size: 12.5px;
  margin: 0;
}

.submit-btn {
  align-self: flex-start;
  background: #2563eb;
  color: #ffffff;
  border: none;
  font-size: 13.5px;
  font-weight: 700;
  padding: 12px 32px;
  border-radius: 12px;
  cursor: pointer;
}

.submit-btn:disabled {
  opacity: 0.6;
  cursor: not-allowed;
}

/* ---- Footer ---- */
.contact-footer {
  display: flex;
  align-items: center;
  justify-content: space-between;
  flex-wrap: wrap;
  gap: 16px;
  background: #ffffff;
  border: 1px solid #f1f5f9;
  border-radius: 18px;
  padding: 20px 24px;
}

.footer-left {
  display: flex;
  flex-direction: column;
  gap: 8px;
}

.footer-heading {
  font-size: 14px;
  font-weight: 800;
  color: #0f172a;
}

.footer-line {
  display: flex;
  align-items: center;
  gap: 8px;
  font-size: 12.5px;
  color: #64748b;
}

.footer-right {
  display: flex;
  align-items: center;
  gap: 10px;
}

.footer-follow-label {
  font-size: 12.5px;
  font-weight: 700;
  color: #0f172a;
  margin-right: 4px;
}

.social-btn {
  width: 32px;
  height: 32px;
  border-radius: 50%;
  background: #dbeafe;
  color: #2563eb;
  display: flex;
  align-items: center;
  justify-content: center;
  text-decoration: none;
}

/* ---- Responsive ---- */
@media (max-width: 800px) {
  .contact-row { grid-template-columns: 1fr; }
  .contact-footer { flex-direction: column; align-items: flex-start; }
}
</style>