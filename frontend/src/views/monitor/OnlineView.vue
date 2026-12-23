<template>
  <div class="page-stack">
    <div class="page-header">
      <div>
        <h2 class="page-title">Online Sessions</h2>
        <p class="page-subtitle">Active JWT sessions; Force Logout revokes the token jti in cache/Redis</p>
      </div>
      <el-button type="primary" :loading="loading" @click="fetchList">Refresh</el-button>
    </div>

    <div class="lin-card">
      <div class="toolbar-row">
        <el-form inline :model="query" @submit.prevent="fetchList">
          <el-form-item>
            <el-input v-model="query.userName" placeholder="Username" clearable />
          </el-form-item>
          <el-form-item>
            <el-input v-model="query.ipaddr" placeholder="IP address" clearable />
          </el-form-item>
          <el-form-item>
            <el-button type="primary" @click="fetchList">Search</el-button>
          </el-form-item>
        </el-form>
      </div>

      <el-table :data="rows" v-loading="loading" stripe border>
        <el-table-column prop="tokenId" label="Session / JTI" min-width="200" show-overflow-tooltip class-name="mono-code" />
        <el-table-column prop="userName" label="Username" width="130" />
        <el-table-column prop="deptName" label="Department" width="140" />
        <el-table-column prop="ipaddr" label="IP" width="130" class-name="tabular-nums" />
        <el-table-column prop="browser" label="Browser" width="120" />
        <el-table-column prop="os" label="OS" width="110" />
        <el-table-column prop="loginTime" label="Login Time" width="170" class-name="tabular-nums" />
        <el-table-column label="Actions" width="130" fixed="right">
          <template #default="{ row }">
            <el-button link type="danger" size="small" @click="handleForceLogout(row)">
              Force Logout
            </el-button>
          </template>
        </el-table-column>
      </el-table>
    </div>
  </div>
</template>

<script setup lang="ts">
import { onMounted, reactive, ref } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import { forceLogout, listOnlineUsers } from '@/api/monitor'
import type { OnlineSession } from '@/types/api'
import { extractPage } from '@/utils/request'

const loading = ref(false)
const rows = ref<OnlineSession[]>([])
const query = reactive({ userName: '', ipaddr: '' })

async function fetchList() {
  loading.value = true
  try {
    const res = await listOnlineUsers(query)
    rows.value = extractPage<OnlineSession>(res).rows
  } finally {
    loading.value = false
  }
}

async function handleForceLogout(row: OnlineSession) {
  try {
    await ElMessageBox.confirm(
      `Force logout "${row.userName}" (revoke jti ${row.tokenId.slice(0, 12)}...)?`,
      'Revoke Session',
      { type: 'warning' }
    )
    await forceLogout(row.tokenId)
    ElMessage.success('Session revoked')
    fetchList()
  } catch {
    // cancelled
  }
}

onMounted(fetchList)
</script>
