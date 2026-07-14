export function useApi() {
  const config = useRuntimeConfig()
  const baseURL = import.meta.server ? config.API_BASE_URL : config.public.PUBLIC_API_BASE_URL

  return {
    get: <T>(url: string) => $fetch<T>(`${baseURL}${url}`, { method: 'GET' }),
    post: <T>(url: string, body: any) => $fetch<T>(`${baseURL}${url}`, { method: 'POST', body }),
    put: <T>(url: string, body: any) => $fetch<T>(`${baseURL}${url}`, { method: 'PUT', body }),
    delete: <T>(url: string) => $fetch<T>(`${baseURL}${url}`, { method: 'DELETE' }),
  }
}
