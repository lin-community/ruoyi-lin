<template>
  <div class="page-stack">
    <div class="page-header">
      <div>
        <h2 class="page-title">Cache Monitor</h2>
        <p class="page-subtitle">Memory / Redis cache hit ratio, namespaces, key inspector &amp; eviction</p>
      </div>
      <div class="toolbar-actions">
        <el-button type="danger" plain @click="handleClearAll">Clear All</el-button>
        <el-button type="primary" :loading="loading" @click="refreshAll">Refresh</el-button>
      </div>
    </div>

    <div class="cache-kpi-grid">
      <div class="lin-card">
        <div class="kpi-label">Hit Rate</div>
        <div class="kpi-num tabular-nums">{{ hitRateText }}</div>
      </div>
      <div class="lin-card">
        <div class="kpi-label">Total Keys</div>
        <div class="kpi-num tabular-nums">{{ metrics.dbSize ?? 0 }}</div>
      </div>
      <div class="lin-card">
        <div class="kpi-label">Backend Mode</div>
        <div class="kpi-num">{{ metrics.backend || metrics.info?.cache_mode || 'memory' }}</div>
      </div>
    </div>

    <div class="inspector-grid">
      <div class="lin-card">
        <div class="panel-head">Namespaces</div>
        <el-table :data="cacheNames" stripe border highlight-current-row @current-change="onSelectNamespace">
          <el-table-column prop="cacheName" label="Cache Name" class-name="mono-code" />
          <el-table-column prop="remark" label="Description" show-overflow-tooltip />
          <el-table-column label="" width="72" align="center">
            <template #default="{ row }">
              <el-button link type="danger" size="small" @click.stop="handleClearName(row.cacheName)">Clear</el-button>
            </template>
          </el-table-column>
        </el-table>
      </div>

      <div class="lin-card">
        <div class="panel-head">Keys ({{ activeName || 'Select namespace' }})</div>
        <el-table :data="keyRows" stripe border highlight-current-row @current-change="onSelectKey">
          <el-table-column prop="key" label="Key" class-name="mono-code" show-overflow-tooltip />
          <el-table-column label="" width="72" align="center">
            <template #default="{ row }">
              <el-button link type="danger" size="small" @click.stop="handleClearKey(row.key)">Del</el-button>
            </template>
          </el-table-column>
        </el-table>
      </div>

      <div class="lin-card">
        <div class="panel-head">Value Preview</div>
        <div v-if="activeKey" class="value-meta mono-code">{{ activeKey }}</div>
        <pre class="value-pre">{{ activeValue || 'Select a cache key to inspect its payload.' }}</pre>
      </div>
    </div>
  </div>
</template>

<script setup lang="ts">
import { computed, onMounted, ref } from 'vue'
import { ElMessage, ElMessageBox } from 'element-plus'
import {
  clearCacheAll,
  clearCacheKey,
  clearCacheName,
  getCacheMetrics,
  getCacheValue,
  listCacheKeys,
  listCacheNames
} from '@/api/monitor'
import type { CacheMetrics, CacheNameItem } from '@/types/api'
import { extractData } from '@/utils/request'

const loading = ref(false)
const metrics = ref<CacheMetrics>({})
const cacheNames = ref<CacheNameItem[]>([])
const activeName = ref('')
const keyRows = ref<Array<{ key: string }>>([])
const activeKey = ref('')
const activeValue = ref('')

const hitRateText = computed(() => {
  const c = metrics.value
  if (typeof c.hitRate === 'number') {
    const pct = c.hitRate <= 1 ? c.hitRate * 100 : c.hitRate
    return `${pct.toFixed(1)}%`
  }
  const hits = Number(c.hits ?? c.info?.keyspace_hits ?? 0)
  const misses = Number(c.misses ?? c.info?.keyspace_misses ?? 0)
  if (hits + misses > 0) return `${((hits / (hits + misses)) * 100).toFixed(1)}%`
  return '100.0%'
})

async function refreshAll() {
  loading.value = true
  try {
    const [mRes, nRes] = await Promise.allSettled([getCacheMetrics(), listCacheNames()])
    if (mRes.status === 'fulfilled') {
      metrics.value = extractData<CacheMetrics>(mRes.value) || {}
    }
    if (nRes.status === 'fulfilled') {
      const list = extractData<CacheNameItem[]>(nRes.value)
      cacheNames.value = Array.isArray(list) ? list : []
    }
  } finally {
    loading.value = false
  }
}

async function onSelectNamespace(row?: CacheNameItem) {
  if (!row?.cacheName) return
  activeName.value = row.cacheName
  activeKey.value = ''
  activeValue.value = ''
  try {
    const res = await listCacheKeys(row.cacheName)
    const keys = extractData<string[]>(res)
    keyRows.value = Array.isArray(keys) ? keys.map((k) => ({ key: k })) : []
  } catch {
    keyRows.value = []
  }
}

async function onSelectKey(row?: { key: string }) {
  if (!row?.key || !activeName.value) return
  activeKey.value = row.key
  try {
    const res = await getCacheValue(activeName.value, row.key)
    const payload = extractData<{ cacheValue?: string }>(res)
    activeValue.value = payload?.cacheValue ?? JSON.stringify(payload, null, 2)
  } catch {
    activeValue.value = ''
  }
}

async function handleClearName(name: string) {
  await clearCacheName(name)
  ElMessage.success(`Cleared namespace ${name}`)
  if (activeName.value === name) {
    keyRows.value = []
    activeKey.value = ''
    activeValue.value = ''
  }
  refreshAll()
}

async function handleClearKey(key: string) {
  await clearCacheKey(key)
  ElMessage.success(`Deleted key ${key}`)
  if (activeName.value) {
    await onSelectNamespace({ cacheName: activeName.value })
  }
}

async function handleClearAll() {
  try {
    await ElMessageBox.confirm('Flush all cache entries?', 'Confirm', { type: 'warning' })
    await clearCacheAll()
    ElMessage.success('All cache entries cleared')
    keyRows.value = []
    activeKey.value = ''
    activeValue.value = ''
    refreshAll()
  } catch {
    // cancelled
  }
}

onMounted(refreshAll)
</script>

<style scoped>
.cache-kpi-grid {
  display: grid;
  grid-template-columns: repeat(3, minmax(0, 1fr));
  gap: 16px;
}

.kpi-label {
  font-size: 12px;
  color: var(--lin-text-muted);
  text-transform: uppercase;
  letter-spacing: 0.04em;
}

.kpi-num {
  margin-top: 6px;
  font-size: 24px;
  font-weight: 700;
  color: var(--lin-text);
}

.inspector-grid {
  display: grid;
  grid-template-columns: repeat(3, minmax(0, 1fr));
  gap: 16px;
}

@media (max-width: 1100px) {
  .inspector-grid,
  .cache-kpi-grid {
    grid-template-columns: 1fr;
  }
}

.panel-head {
  font-size: 14px;
  font-weight: 600;
  margin-bottom: 12px;
}

.value-meta {
  font-size: 12px;
  color: var(--lin-primary);
  margin-bottom: 8px;
  word-break: break-all;
}

.value-pre {
  margin: 0;
  padding: 12px;
  border-radius: 6px;
  background: var(--lin-bg);
  border: 1px solid var(--lin-border);
  font-size: 12px;
  white-space: pre-wrap;
  word-break: break-all;
  min-height: 180px;
  max-height: 360px;
  overflow: auto;
}
</style>
