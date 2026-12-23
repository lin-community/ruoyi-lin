<template>
  <div class="page-stack">
    <div class="page-header">
      <div>
        <h2 class="page-title">Runtime Overview</h2>
        <p class="page-subtitle">
          Live Lin runtime telemetry from <code>/monitor/server</code> and <code>/monitor/cache</code>
        </p>
      </div>
      <div class="toolbar-actions">
        <el-tag effect="plain" type="info" class="tabular-nums">
          Last synced: {{ lastUpdated || '—' }}
        </el-tag>
        <el-button type="primary" :loading="loading" @click="refreshMetrics">
          <el-icon><Refresh /></el-icon>
          <span>Refresh</span>
        </el-button>
      </div>
    </div>

    <div class="kpi-grid">
      <div class="lin-card kpi-card">
        <div class="kpi-label">Process Memory</div>
        <div class="kpi-value tabular-nums">{{ memoryDisplay }}</div>
        <div class="kpi-foot tabular-nums">{{ memoryFoot }}</div>
      </div>

      <div class="lin-card kpi-card">
        <div class="kpi-label">Goroutines &amp; Uptime</div>
        <div class="kpi-value tabular-nums">{{ goroutinesDisplay }}</div>
        <div class="kpi-foot tabular-nums">Uptime: {{ uptimeDisplay }}</div>
      </div>

      <div class="lin-card kpi-card">
        <div class="kpi-label">Throughput (QPS)</div>
        <div class="kpi-value tabular-nums">{{ qpsDisplay }}</div>
        <div class="kpi-foot tabular-nums">Total requests: {{ totalRequestsDisplay }}</div>
      </div>

      <div class="lin-card kpi-card">
        <div class="kpi-label">Cache Hit Rate</div>
        <div class="kpi-value tabular-nums">{{ cacheHitDisplay }}</div>
        <div class="kpi-foot tabular-nums">{{ cacheFoot }}</div>
      </div>
    </div>

    <div class="overview-grid">
      <div class="lin-card">
        <div class="section-head">
          <h3>Runtime &amp; Host Snapshot</h3>
          <el-button link type="primary" @click="router.push('/monitor/server')">Details</el-button>
        </div>
        <el-descriptions :column="2" border size="small">
          <el-descriptions-item label="Runtime">
            {{ serverData.runtime?.name || serverData.jvm?.name || 'Lin Native Runtime' }}
          </el-descriptions-item>
          <el-descriptions-item label="Version">
            <span class="tabular-nums">{{ serverData.runtime?.version || serverData.jvm?.version || '0.20.2' }}</span>
          </el-descriptions-item>
          <el-descriptions-item label="OS / Arch">
            {{ serverData.sys?.osName || '—' }} {{ serverData.sys?.osArch || '' }}
          </el-descriptions-item>
          <el-descriptions-item label="CPU Cores">
            <span class="tabular-nums">{{ serverData.cpu?.cpuNum ?? '—' }}</span>
          </el-descriptions-item>
          <el-descriptions-item label="Store Backend">
            {{ serverData.runtime?.store || 'MemoryStore' }}
          </el-descriptions-item>
          <el-descriptions-item label="Cache Backend">
            {{ cacheData.backend || serverData.runtime?.cache || cacheData.info?.cache_mode || 'MemoryCache' }}
          </el-descriptions-item>
        </el-descriptions>
      </div>

      <div class="lin-card">
        <div class="section-head">
          <h3>Quick Navigation</h3>
          <span class="muted-note">14 RuoYi-Vue v3.9.2 Modules</span>
        </div>
        <div class="quick-grid">
          <button
            v-for="item in quickLinks"
            :key="item.path"
            type="button"
            class="quick-tile"
            @click="router.push(item.path)"
          >
            <div class="quick-title">{{ item.label }}</div>
            <div class="quick-desc">{{ item.desc }}</div>
          </button>
        </div>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { computed, onMounted, ref } from 'vue'
import { useRouter } from 'vue-router'
import { getCacheMetrics, getServerMetrics } from '@/api/monitor'
import type { CacheMetrics, ServerMetrics } from '@/types/api'
import { extractData } from '@/utils/request'

const router = useRouter()
const loading = ref(false)
const lastUpdated = ref('')
const serverData = ref<ServerMetrics>({})
const cacheData = ref<CacheMetrics>({})

const quickLinks = [
  { label: 'Users & XLSX Export', desc: 'RBAC accounts, status, Excel export', path: '/system/user' },
  { label: 'Roles & DataScope', desc: '5-level parameterized data scope', path: '/system/role' },
  { label: 'Online Sessions', desc: 'Active JWT sessions & jti forceLogout', path: '/monitor/online' },
  { label: 'Scheduled Jobs', desc: 'Whitelist cron tasks, zero reflection', path: '/monitor/job' },
  { label: 'Operation Audit', desc: 'Redacted UUIDv7 audit trail', path: '/monitor/operlog' },
  { label: 'Cache Inspector', desc: 'Live keys, hit ratio & eviction', path: '/monitor/cache' }
]

const memoryDisplay = computed(() => {
  const rt = serverData.value.runtime
  if (typeof rt?.rssMb === 'number') return `${rt.rssMb.toFixed(1)} MB`
  const mem = serverData.value.mem
  if (typeof mem?.rssMb === 'number') return `${mem.rssMb.toFixed(1)} MB`
  if (mem?.used !== undefined) return `${mem.used} MB`
  if (serverData.value.jvm?.used !== undefined) return `${serverData.value.jvm.used} MB`
  return '—'
})

const memoryFoot = computed(() => {
  const rt = serverData.value.runtime
  if (typeof rt?.heapMb === 'number') return `Heap: ${rt.heapMb.toFixed(1)} MB`
  const usage = serverData.value.mem?.usage ?? serverData.value.jvm?.usage
  if (usage !== undefined) return `Usage: ${usage}%`
  return 'Single native binary footprint'
})

const goroutinesDisplay = computed(() => {
  const g = serverData.value.runtime?.goroutines
  if (typeof g === 'number') return `${g}`
  return '1'
})

const uptimeDisplay = computed(() => {
  const rt = serverData.value.runtime
  if (rt?.uptime) return rt.uptime
  if (typeof rt?.uptimeSeconds === 'number') {
    const sec = Math.floor(rt.uptimeSeconds)
    const h = Math.floor(sec / 3600)
    const m = Math.floor((sec % 3600) / 60)
    const s = sec % 60
    return `${h}h ${m}m ${s}s`
  }
  return serverData.value.jvm?.runTime || '—'
})

const qpsDisplay = computed(() => {
  const qps = serverData.value.runtime?.qps
  if (typeof qps === 'number') return `${qps.toFixed(1)} req/s`
  return '0.0 req/s'
})

const totalRequestsDisplay = computed(() => {
  const total = serverData.value.runtime?.totalRequests
  if (typeof total === 'number') return total.toLocaleString()
  return '—'
})

const cacheHitDisplay = computed(() => {
  const c = cacheData.value
  if (typeof c.hitRate === 'number') {
    const pct = c.hitRate <= 1 ? c.hitRate * 100 : c.hitRate
    return `${pct.toFixed(1)}%`
  }
  const hits = Number(c.hits ?? c.info?.keyspace_hits ?? 0)
  const misses = Number(c.misses ?? c.info?.keyspace_misses ?? 0)
  if (hits + misses > 0) {
    return `${((hits / (hits + misses)) * 100).toFixed(1)}%`
  }
  return '100.0%'
})

const cacheFoot = computed(() => {
  const c = cacheData.value
  const keys = c.dbSize ?? c.info?.dbSize ?? 0
  return `Cached keys: ${keys}`
})

async function refreshMetrics() {
  loading.value = true
  try {
    const [srvRes, cacheRes] = await Promise.allSettled([getServerMetrics(), getCacheMetrics()])
    if (srvRes.status === 'fulfilled') {
      serverData.value = extractData<ServerMetrics>(srvRes.value) || {}
    }
    if (cacheRes.status === 'fulfilled') {
      cacheData.value = extractData<CacheMetrics>(cacheRes.value) || {}
    }
    lastUpdated.value = new Date().toLocaleTimeString()
  } finally {
    loading.value = false
  }
}

onMounted(() => {
  refreshMetrics()
})
</script>

<style scoped>
.kpi-grid {
  display: grid;
  grid-template-columns: repeat(4, minmax(0, 1fr));
  gap: 16px;
}

@media (max-width: 1100px) {
  .kpi-grid {
    grid-template-columns: repeat(2, minmax(0, 1fr));
  }
}

@media (max-width: 640px) {
  .kpi-grid {
    grid-template-columns: 1fr;
  }
}

.kpi-card {
  display: flex;
  flex-direction: column;
  gap: 8px;
  border-top: 2px solid var(--lin-primary);
}

.kpi-label {
  font-size: 12px;
  font-weight: 500;
  color: var(--lin-text-muted);
  text-transform: uppercase;
  letter-spacing: 0.04em;
}

.kpi-value {
  font-size: 26px;
  font-weight: 700;
  color: var(--lin-text);
  letter-spacing: -0.02em;
}

.kpi-foot {
  font-size: 12px;
  color: var(--lin-text-muted);
}

.overview-grid {
  display: grid;
  grid-template-columns: 1.15fr 1fr;
  gap: 16px;
}

@media (max-width: 1024px) {
  .overview-grid {
    grid-template-columns: 1fr;
  }
}

.section-head {
  display: flex;
  align-items: center;
  justify-content: space-between;
  margin-bottom: 14px;
}

.section-head h3 {
  margin: 0;
  font-size: 15px;
  font-weight: 600;
  color: var(--lin-text);
}

.muted-note {
  font-size: 12px;
  color: var(--lin-text-muted);
}

.quick-grid {
  display: grid;
  grid-template-columns: repeat(2, minmax(0, 1fr));
  gap: 10px;
}

.quick-tile {
  text-align: left;
  padding: 12px 14px;
  border-radius: 8px;
  border: 1px solid var(--lin-border);
  background: var(--lin-bg);
  cursor: pointer;
  transition: border-color 0.15s, background 0.15s;
}

.quick-tile:hover {
  border-color: var(--lin-primary);
  background: var(--lin-active-bg);
}

.quick-title {
  font-size: 13px;
  font-weight: 600;
  color: var(--lin-text);
}

.quick-desc {
  font-size: 12px;
  color: var(--lin-text-muted);
  margin-top: 2px;
}
</style>
