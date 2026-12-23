/**
 * Type-safe consumer wrapper for `shared-wasm/` (SM3 digest + exact decimal amount validation).
 *
 * When built with `lin-community/vite-plugin-lin` (`target: 'js-web' | 'wasm32-wasi'`),
 * pass the generated module exports to `registerSharedWasmModule()`. In standalone CI or
 * browser builds without a prebuilt WASM/JS artifact, the pure TypeScript fallback preserves
 * the identical GM/T 0004-2012 SM3 and exact fixed-point decimal validation contract.
 */
import type { AmountValidationResult, SharedWasmExports } from './shared-wasm'

let wasmBridge: SharedWasmExports | null = null

/** Registers compiled `shared-wasm` exports produced via `vite-plugin-lin`. */
export function registerSharedWasmModule(exports: SharedWasmExports): void {
  wasmBridge = exports
}

function rotl32(x: number, n: number): number {
  const s = n & 31
  return s === 0 ? x >>> 0 : ((x << s) | (x >>> (32 - s))) >>> 0
}

function sm3P0(x: number): number {
  return (x ^ rotl32(x, 9) ^ rotl32(x, 17)) >>> 0
}

function sm3P1(x: number): number {
  return (x ^ rotl32(x, 15) ^ rotl32(x, 23)) >>> 0
}

function sm3HexFallback(input: string): string {
  const encoder = new TextEncoder()
  const raw = encoder.encode(input)
  const bitLen = BigInt(raw.length) * 8n
  const padLen = ((56 - ((raw.length + 1) % 64)) + 64) % 64
  const buf = new Uint8Array(raw.length + 1 + padLen + 8)
  buf.set(raw, 0)
  buf[raw.length] = 0x80
  const dv = new DataView(buf.buffer)
  dv.setBigUint64(buf.length - 8, bitLen, false)

  let v0 = 0x7380166f
  let v1 = 0x4914b2b9
  let v2 = 0x172442d7
  let v3 = 0xda8a0600
  let v4 = 0xa96f30bc
  let v5 = 0x163138aa
  let v6 = 0xe38dee4d
  let v7 = 0xb0fb0e4e
  const w = new Uint32Array(68)

  for (let off = 0; off < buf.length; off += 64) {
    for (let j = 0; j < 16; j++) {
      w[j] = dv.getUint32(off + j * 4, false)
    }
    for (let j = 16; j < 68; j++) {
      const x = w[j - 16] ^ w[j - 9] ^ rotl32(w[j - 3], 15)
      w[j] = (sm3P1(x) ^ rotl32(w[j - 13], 7) ^ w[j - 6]) >>> 0
    }
    let a = v0
    let b = v1
    let c = v2
    let d = v3
    let e = v4
    let f = v5
    let g = v6
    let h = v7
    for (let j = 0; j < 64; j++) {
      const tj = j < 16 ? 0x79cc4519 : 0x7a879d8a
      const a12 = rotl32(a, 12)
      const ss1 = rotl32((a12 + e + rotl32(tj, j)) >>> 0, 7)
      const ss2 = (ss1 ^ a12) >>> 0
      const ff = j < 16 ? (a ^ b ^ c) >>> 0 : ((a & b) | (a & c) | (b & c)) >>> 0
      const gg = j < 16 ? (e ^ f ^ g) >>> 0 : ((e & f) | (~e & g)) >>> 0
      const wp = (w[j] ^ w[j + 4]) >>> 0
      const tt1 = (ff + d + ss2 + wp) >>> 0
      const tt2 = (gg + h + ss1 + w[j]) >>> 0
      d = c
      c = rotl32(b, 9)
      b = a
      a = tt1
      h = g
      g = rotl32(f, 19)
      f = e
      e = sm3P0(tt2)
    }
    v0 = (v0 ^ a) >>> 0
    v1 = (v1 ^ b) >>> 0
    v2 = (v2 ^ c) >>> 0
    v3 = (v3 ^ d) >>> 0
    v4 = (v4 ^ e) >>> 0
    v5 = (v5 ^ f) >>> 0
    v6 = (v6 ^ g) >>> 0
    v7 = (v7 ^ h) >>> 0
  }

  return [v0, v1, v2, v3, v4, v5, v6, v7]
    .map((n) => n.toString(16).padStart(8, '0'))
    .join('')
}

function constantTimeEqualHex(a: string, b: string): boolean {
  if (a.length !== b.length) return false
  let diff = 0
  for (let i = 0; i < a.length; i++) {
    diff |= a.charCodeAt(i) ^ b.charCodeAt(i)
  }
  return diff === 0
}

/** Computes the GM/T 0004-2012 SM3 hex digest using the shared Lin kernel (or TS fallback). */
export function digestPayloadSm3(payload: string): string {
  return wasmBridge ? wasmBridge.DigestPayloadSm3(payload) : sm3HexFallback(payload)
}

/** Verifies a payload against an expected SM3 hex digest using constant-time comparison. */
export function verifyPayloadSm3(payload: string, expectedHex: string): boolean {
  if (wasmBridge) {
    return wasmBridge.VerifyPayloadSm3(payload, expectedHex)
  }
  return constantTimeEqualHex(sm3HexFallback(payload), expectedHex.toLowerCase())
}

/** Validates and normalizes an exact fixed-point decimal amount string (zero float drift). */
export function validateAmount(
  raw: string,
  maxScale = 2,
  allowNegative = false,
): AmountValidationResult {
  if (wasmBridge) {
    const valid = wasmBridge.IsValidAmount(raw, maxScale, allowNegative)
    if (!valid) return { valid: false, error: 'Invalid decimal amount' }
    if (!allowNegative) {
      return { valid: true, normalized: wasmBridge.NormalizeAmount(raw, maxScale) }
    }
    return { valid: true, normalized: raw }
  }

  if (raw.length === 0) return { valid: false, error: 'Amount must not be empty' }
  if (maxScale < 0 || maxScale > 8) return { valid: false, error: 'maxScale must be within 0..8' }
  const re = maxScale === 0 ? /^([+-]?)(\d+)$/ : /^([+-]?)(\d+)(?:\.(\d+))?$/
  const m = re.exec(raw)
  if (!m) return { valid: false, error: 'Invalid decimal amount format' }
  const sign = m[1] === '-'
  const intDigits = m[2].replace(/^0+/, '') || '0'
  const fracDigits = m[3] ?? ''
  if (fracDigits.length > maxScale) {
    return { valid: false, error: `Fractional digits exceed maxScale (${maxScale})` }
  }
  if (intDigits.length > 15) {
    return { valid: false, error: 'Integer digits exceed maxIntDigits (15)' }
  }
  const isZero = intDigits === '0' && /^0*$/.test(fracDigits)
  if (sign && !isZero && !allowNegative) {
    return { valid: false, error: 'Negative amounts are not allowed' }
  }
  const paddedFrac = fracDigits.padEnd(maxScale, '0')
  const normalized =
    maxScale > 0
      ? `${sign && !isZero ? '-' : ''}${intDigits}.${paddedFrac}`
      : `${sign && !isZero ? '-' : ''}${intDigits}`
  return { valid: true, normalized }
}
