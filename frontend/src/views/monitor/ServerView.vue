<template>
  <div class="page-stack">
    <div class="page-header">
      <div>
        <h2 class="page-title">Server Runtime</h2>
        <p class="page-subtitle">Native Lin process, memory, CPU and host telemetry from <code>GET /monitor/server</code></p>
      </div>
      <el-button type="primary" :loading="loading" @click="fetchMetrics">Refresh</el-button>
    </div>

    <div class="metrics-grid">
      <div class="lin-card">
        <h3 class="card-title">CPU</h3>
        <el-descriptions :column="1" border size="small">
          <el-descriptions-item label="Cores"><span class="tabular-nums">{{ data.cpu?.cpuNum ?? '—' }}</span></el-descriptions-item>
          <el-descriptions-item label="User Usage"><span class="tabular-nums">{{ data.cpu?.used ?? '—' }}%</span></el-descriptions-item>
          <el-descriptions-item label="System Usage"><span class="tabular-nums">{{ data.cpu?.sys ?? '—' }}%</span></el-descriptions-item>
          <el-descriptions-item label="Idle"><span class="tabular-nums">{{ data.cpu?.free ?? '—' }}%</span></el-descriptions-item>
        </el-descriptions>
      </div>

      <div class="lin-card">
        <h3 class="card-title">Memory</h3>
        <el-descriptions :column="1" border size="small">
          <el-descriptions-item label="Process RSS"><span class="tabular-nums">{{ data.runtime?.rssMb ?? data.mem?.rssMb ?? data.mem?.used ?? '—' }} MB</span></el-descriptions-item>
          <el-descriptions-item label="Heap"><span class="tabular-nums">{{ data.runtime?.heapMb ?? data.mem?.heapMb ?? '—' }} MB</span></el-descriptions-item>
          <el-descriptions-item label="Total"><span class="tabular-nums">{{ data.mem?.total ?? '—' }}</span></el-descriptions-item>
          <el-descriptions-item label="Usage"><span class="tabular-nums">{{ data.mem?.usage ?? '—' }}%</span></el-descriptions-item>
        </el-descriptions>
      </div>

      <div class="lin-card">
        <h3 class="card-title">Lin Runtime</h3>
        <el-descriptions :column="1" border size="small">
          <el-descriptions-item label="Engine">{{ data.runtime?.name || data.jvm?.name || 'Lin Native' }}</el-descriptions-item>
          <el-descriptions-item label="Version"><span class="tabular-nums">{{ data.runtime?.version || data.jvm?.version || '0.20.2' }}</span></el-descriptions-item>
          <el-descriptions-item label="Goroutines"><span class="tabular-nums">{{ data.runtime?.goroutines ?? '—' }}</span></el-descriptions-item>
          <el-descriptions-item label="QPS / Requests"><span class="tabular-nums">{{ data.runtime?.qps ?? 0 }} req/s ({{ data.runtime?.totalRequests ?? 0 }})</span></el-descriptions-item>
          <el-descriptions-item label="Uptime"><span class="tabular-nums">{{ data.runtime?.uptime || data.jvm?.runTime || '—' }}</span></el-descriptions-item>
        </el-descriptions>
      </div>

      <div class="lin-card">
        <h3 class="card-title">Host</h3>
        <el-descriptions :column="1" border size="small">
          <el-descriptions-item label="Host Name">{{ data.sys?.computerName || '—' }}</el-descriptions-item>
          <el-descriptions-item label="IP">{{ data.sys?.computerIp || '—' }}</el-descriptions-item>
          <el-descriptions-item label="OS">{{ data.sys?.osName || '—' }}</el-descriptions-item>
          <el-descriptions-item label="Arch">{{ data.sys?.osArch || '—' }}</el-descriptions-item>
          <el-descriptions-item label="Workdir"><span class="mono-code">{{ data.sys?.userDir || '—' }}</span></el-descriptions-item>
        </el-descriptions>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { onMounted, ref } from 'vue'
import { getServerMetrics } from '@/api/monitor'
import type { ServerMetrics } from '@/types/api'
import { extractData } from '@/utils/request'

const loading = ref(false)
const data = ref<ServerMetrics>({})

async function fetchMetrics() {
  loading.value = true
  try {
    const res = await getServerMetrics()
    data.value = extractData<ServerMetrics>(res) || {}
  } finally {
    loading.value = false
  }
}

onMounted(fetchMetrics)
</script>

<style scoped>
.metrics-grid {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 16px;
}

@media (max-width: 900px) {
  .metrics-grid {
    grid-template-columns: 1fr;
  }
}

.card-title {
  margin: 0 0 12px;
  font-size: 14px;
  font-weight: 600;
  color: var(--lin-text);
}
</style>
