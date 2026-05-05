import type { ApiResponse } from "./api-types";

// Default to local API. Stored in localStorage so power-users can override at runtime.
const DEFAULT_BASE_URL = "http://localhost:8080";
const BASE_URL_KEY = "jyb.apiBaseUrl";
const ACCESS_KEY = "jyb.accessToken";
const REFRESH_KEY = "jyb.refreshToken";

export function getBaseUrl(): string {
  if (typeof window === "undefined") return DEFAULT_BASE_URL;
  return localStorage.getItem(BASE_URL_KEY) || DEFAULT_BASE_URL;
}
export function setBaseUrl(url: string) {
  localStorage.setItem(BASE_URL_KEY, url.replace(/\/+$/, ""));
}

export const tokenStore = {
  getAccess: () => localStorage.getItem(ACCESS_KEY),
  getRefresh: () => localStorage.getItem(REFRESH_KEY),
  set: (access: string, refresh: string) => {
    localStorage.setItem(ACCESS_KEY, access);
    localStorage.setItem(REFRESH_KEY, refresh);
  },
  clear: () => {
    localStorage.removeItem(ACCESS_KEY);
    localStorage.removeItem(REFRESH_KEY);
  },
};

export class ApiError extends Error {
  status: number;
  body: unknown;
  constructor(status: number, message: string, body?: unknown) {
    super(message);
    this.status = status;
    this.body = body;
  }
}

interface RequestOptions {
  method?: string;
  body?: unknown;
  query?: Record<string, string | number | boolean | undefined | null>;
  formData?: FormData;
  skipAuth?: boolean;
  /** raw=true returns the parsed response without unwrapping `data` */
  raw?: boolean;
}

let refreshPromise: Promise<boolean> | null = null;

async function tryRefresh(): Promise<boolean> {
  const refreshToken = tokenStore.getRefresh();
  if (!refreshToken) return false;
  if (refreshPromise) return refreshPromise;
  refreshPromise = (async () => {
    try {
      const res = await fetch(`${getBaseUrl()}/api/auth/refresh`, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ refreshToken }),
      });
      if (!res.ok) return false;
      const json = await res.json();
      const data = json?.data ?? json;
      if (data?.accessToken && data?.refreshToken) {
        tokenStore.set(data.accessToken, data.refreshToken);
        return true;
      }
      return false;
    } catch {
      return false;
    } finally {
      refreshPromise = null;
    }
  })();
  return refreshPromise;
}

async function doFetch(path: string, opts: RequestOptions, retried = false): Promise<Response> {
  const url = new URL(path, getBaseUrl());
  if (opts.query) {
    for (const [k, v] of Object.entries(opts.query)) {
      if (v !== undefined && v !== null && v !== "") url.searchParams.set(k, String(v));
    }
  }
  const headers: Record<string, string> = {};
  if (!opts.formData && opts.body !== undefined) headers["Content-Type"] = "application/json";
  if (!opts.skipAuth) {
    const t = tokenStore.getAccess();
    if (t) headers["Authorization"] = `Bearer ${t}`;
  }

  const res = await fetch(url.toString(), {
    method: opts.method || "GET",
    headers,
    body: opts.formData ? opts.formData : opts.body !== undefined ? JSON.stringify(opts.body) : undefined,
  });

  if (res.status === 401 && !retried && !opts.skipAuth) {
    const ok = await tryRefresh();
    if (ok) return doFetch(path, opts, true);
  }
  return res;
}

export async function apiRequest<T = unknown>(path: string, opts: RequestOptions = {}): Promise<T> {
  let res: Response;
  try {
    res = await doFetch(path, opts);
  } catch (e) {
    throw new ApiError(0, `Network error: cannot reach ${getBaseUrl()}. Is the API running?`);
  }

  let parsed: unknown = null;
  const text = await res.text();
  if (text) {
    try { parsed = JSON.parse(text); } catch { parsed = text; }
  }

  if (!res.ok) {
    const env = (parsed && typeof parsed === "object" ? parsed : {}) as ApiResponse<unknown>;
    const msg = env.message || (typeof parsed === "string" ? parsed : `Request failed (${res.status})`);
    throw new ApiError(res.status, msg, parsed);
  }

  if (opts.raw) return parsed as T;
  // Unwrap ApiResponse<T> envelope when present
  if (parsed && typeof parsed === "object" && "data" in (parsed as Record<string, unknown>)) {
    return (parsed as ApiResponse<T>).data as T;
  }
  return parsed as T;
}

// ---- Pageable helper ----
export interface PageQuery {
  page?: number;
  size?: number;
  sort?: string; // e.g. "createdAt,desc"
}
export function pageableQuery(p?: PageQuery): Record<string, string | number | undefined> {
  if (!p) return {};
  return { page: p.page, size: p.size, sort: p.sort };
}
