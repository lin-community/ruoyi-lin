<template>
  <div class="login-page">
    <div class="login-topbar">
      <div class="login-brand">
        <span class="brand-mark">RL</span>
        <span class="brand-label">RuoYi-Lin</span>
      </div>
      <el-button text @click="appStore.toggleTheme">
        <el-icon :size="18">
          <Sunny v-if="appStore.theme === 'dark'" />
          <Moon v-else />
        </el-icon>
      </el-button>
    </div>

    <div class="login-card lin-card">
      <div class="login-header">
        <h1>Sign in to RuoYi-Lin</h1>
        <p>Single-binary pure-Lin enterprise RBAC console</p>
      </div>

      <el-form ref="formRef" :model="form" :rules="rules" label-position="top" @submit.prevent="handleSubmit">
        <el-form-item label="Username" prop="username">
          <el-input v-model="form.username" placeholder="admin" prefix-icon="User" size="large" />
        </el-form-item>

        <el-form-item label="Password" prop="password">
          <el-input
            v-model="form.password"
            type="password"
            show-password
            placeholder="admin123"
            prefix-icon="Lock"
            size="large"
          />
        </el-form-item>

        <el-form-item v-if="captchaEnabled" label="Verification Code" prop="code">
          <div class="captcha-row">
            <el-input
              v-model="form.code"
              placeholder="Enter captcha"
              prefix-icon="Key"
              size="large"
              @keyup.enter="handleSubmit"
            />
            <button type="button" class="captcha-box" @click="loadCaptcha" title="Refresh captcha">
              <img v-if="captchaImg" :src="captchaImg" alt="captcha" />
              <span v-else class="captcha-placeholder">Reload</span>
            </button>
          </div>
        </el-form-item>

        <el-button type="primary" size="large" class="submit-btn" :loading="submitting" native-type="submit">
          Sign In
        </el-button>
      </el-form>

      <div class="demo-panel">
        <div class="demo-title">Demo Accounts (MemoryStore)</div>
        <div class="demo-pills">
          <button type="button" class="demo-pill" @click="fillDemo('admin', 'admin123')">
            <strong>admin</strong> / admin123 <span class="tag">Argon2id</span>
          </button>
          <button type="button" class="demo-pill" @click="fillDemo('legacy', 'legacy123')">
            <strong>legacy</strong> / legacy123 <span class="tag">BCrypt &rarr; Argon2id</span>
          </button>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { onMounted, reactive, ref } from 'vue'
import { useRoute, useRouter } from 'vue-router'
import { ElMessage, type FormInstance, type FormRules } from 'element-plus'
import { getCaptchaImage } from '@/api/auth'
import { useAppStore } from '@/stores/app'
import { useAuthStore } from '@/stores/auth'

const route = useRoute()
const router = useRouter()
const appStore = useAppStore()
const authStore = useAuthStore()

const formRef = ref<FormInstance>()
const submitting = ref(false)
const captchaEnabled = ref(true)
const captchaImg = ref('')

const form = reactive({
  username: 'admin',
  password: '',
  code: '',
  uuid: ''
})

const rules: FormRules = {
  username: [{ required: true, message: 'Username is required', trigger: 'blur' }],
  password: [{ required: true, message: 'Password is required', trigger: 'blur' }]
}

function normalizeCaptchaImg(raw?: string): string {
  if (!raw) return ''
  if (raw.startsWith('data:')) return raw
  return `data:image/png;base64,${raw}`
}

async function loadCaptcha() {
  try {
    const res = await getCaptchaImage()
    const payload = res.data ?? res
    captchaEnabled.value = payload.captchaEnabled !== false
    form.uuid = payload.uuid || res.uuid || ''
    captchaImg.value = normalizeCaptchaImg(payload.img || res.img)
  } catch {
    captchaImg.value = ''
  }
}

function fillDemo(username: string, password: string) {
  form.username = username
  form.password = password
}

async function handleSubmit() {
  if (!formRef.value) return
  const valid = await formRef.value.validate().catch(() => false)
  if (!valid) return

  submitting.value = true
  try {
    await authStore.login({
      username: form.username.trim(),
      password: form.password,
      code: form.code.trim(),
      uuid: form.uuid
    })
    await authStore.fetchUserInfo()
    ElMessage.success('Signed in')
    const redirect = typeof route.query.redirect === 'string' ? route.query.redirect : '/dashboard'
    router.replace(redirect)
  } catch {
    if (captchaEnabled.value) {
      form.code = ''
      loadCaptcha()
    }
  } finally {
    submitting.value = false
  }
}

onMounted(() => {
  loadCaptcha()
})
</script>

<style scoped>
.login-page {
  min-height: 100vh;
  display: flex;
  flex-direction: column;
  align-items: center;
  justify-content: center;
  padding: 24px;
  background:
    radial-gradient(circle at 18% 15%, rgba(14, 165, 233, 0.12), transparent 40%),
    radial-gradient(circle at 82% 85%, rgba(6, 182, 212, 0.1), transparent 42%),
    var(--lin-bg);
}

.login-topbar {
  position: fixed;
  top: 0;
  left: 0;
  right: 0;
  height: 56px;
  padding: 0 24px;
  display: flex;
  align-items: center;
  justify-content: space-between;
}

.login-brand {
  display: flex;
  align-items: center;
  gap: 10px;
}

.brand-mark {
  width: 30px;
  height: 30px;
  border-radius: 8px;
  background: var(--lin-gradient);
  color: #fff;
  font-weight: 700;
  font-size: 12px;
  display: inline-flex;
  align-items: center;
  justify-content: center;
}

.brand-label {
  font-weight: 650;
  color: var(--lin-text);
}

.login-card {
  width: 100%;
  max-width: 420px;
  padding: 32px;
}

.login-header {
  margin-bottom: 24px;
}

.login-header h1 {
  margin: 0;
  font-size: 22px;
  font-weight: 650;
  letter-spacing: -0.02em;
  color: var(--lin-text);
}

.login-header p {
  margin: 6px 0 0;
  font-size: 13px;
  color: var(--lin-text-muted);
}

.captcha-row {
  display: flex;
  gap: 10px;
  width: 100%;
}

.captcha-box {
  width: 124px;
  height: 40px;
  flex-shrink: 0;
  border-radius: 6px;
  border: 1px solid var(--lin-border);
  background: var(--lin-table-header);
  padding: 0;
  overflow: hidden;
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
}

.captcha-box img {
  width: 100%;
  height: 100%;
  object-fit: cover;
  display: block;
}

.captcha-placeholder {
  font-size: 12px;
  color: var(--lin-text-muted);
}

.submit-btn {
  width: 100%;
  margin-top: 8px;
  background: var(--lin-gradient);
  border: none;
  font-weight: 600;
}

.demo-panel {
  margin-top: 22px;
  padding-top: 16px;
  border-top: 1px solid var(--lin-border);
}

.demo-title {
  font-size: 12px;
  color: var(--lin-text-muted);
  margin-bottom: 8px;
}

.demo-pills {
  display: flex;
  flex-direction: column;
  gap: 8px;
}

.demo-pill {
  width: 100%;
  text-align: left;
  padding: 8px 10px;
  border-radius: 6px;
  border: 1px solid var(--lin-border);
  background: var(--lin-bg);
  color: var(--lin-text);
  font-size: 12px;
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: space-between;
  gap: 8px;
}

.demo-pill:hover {
  border-color: var(--lin-primary);
}

.demo-pill .tag {
  font-size: 11px;
  color: var(--lin-primary);
  background: var(--lin-active-bg);
  padding: 2px 6px;
  border-radius: 4px;
}
</style>
