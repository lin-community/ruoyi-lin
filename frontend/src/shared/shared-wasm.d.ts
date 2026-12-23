/**
 * Type declaration contract matching `lin-community/vite-plugin-lin` / `lin-community/dts`
 * output generated from `shared-wasm/src/shared_wasm.lin`.
 */
export interface SharedWasmExports {
  /** Computes the lowercase 64-char GM/T 0004-2012 SM3 digest of a UTF-8 string. */
  DigestPayloadSm3(payload: string): string
  /** Verifies a payload against an expected SM3 hex digest in constant time. */
  VerifyPayloadSm3(payload: string, expectedHex: string): boolean
  /** Validates a fixed-point decimal amount string within `maxScale` fractional digits. */
  IsValidAmount(raw: string, maxScale: number | bigint, allowNegative: boolean): boolean
  /** Normalizes a non-negative decimal amount string to `maxScale` fractional digits. */
  NormalizeAmount(raw: string, maxScale: number | bigint): string
}

export interface AmountValidationResult {
  valid: boolean
  normalized?: string
  error?: string
}
