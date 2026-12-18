# SEO Técnico – Hallazgos

## Resumen
Puntuación: 45/100

## ✅ Lo que funciona
- HTTPS habilitado con HSTS (max-age=63072000; includeSubDomains; preload)
- Cabeceras de seguridad básicas: X-Frame-Options: DENY, X-Content-Type-Options: nosniff, X-XSS-Protection
- robots.txt correcto y accesible (permite rastreo de las páginas públicas)
- Tiempo de respuesta del servidor: 0.33s (bueno)
- Fuentes optimizadas con next/font (Inter + Oswald con preload)
- Imágenes de equipos y jugadores organizadas en /public/
- Configuración PWA completa (manifest.json, service worker, iconos)
- Next.js App Router con SSR correcto

## 🔴 Crítico

### C-1: No existe sitemap.xml
- `/sitemap.xml` devuelve **HTTP 404**
- No existe ningún fichero `app/sitemap.ts`
- El robots.txt no referencia ningún sitemap
- **Impacto:** Google no puede descubrir ni indexar las URLs del sitio de forma sistemática
- **Corrección:** Crear `app/sitemap.ts` con las páginas públicas (/,  /aviso-legal, /privacidad, /terminos, /cookies) y añadir `sitemap: "https://fantasy-vct-ten.vercel.app/sitemap.xml"` al robots.ts

### C-2: Sitemap no referenciado en robots.txt
- El robots.ts no incluye la propiedad `sitemap`
- **Corrección:** Añadir a robots.ts: `sitemap: \`\${siteUrl}/sitemap.xml\``

## 🟡 Alto

### A-1: Cache-Control = no-cache en todas las páginas
- Todas las páginas devuelven: `Cache-Control: private, no-cache, no-store, max-age=0, must-revalidate`
- `X-Vercel-Cache: MISS` en cada petición
- **Impacto:** Sin caché de CDN → mayor TTFB para todos los usuarios → peor rendimiento percibido por Google
- **Corrección:** Las páginas públicas (landing, legales) deberían usar `Cache-Control: public, s-maxage=3600, stale-while-revalidate=86400`. Revisar la configuración de caché en next.config.ts

### A-2: Directiva Host no estándar en robots.txt
- `Host: https://fantasy-vct-ten.vercel.app` es una directiva no estándar
- La mayoría de crawlers la ignoran; Yandex la usó en el pasado pero ya es irrelevante
- **Corrección:** Eliminar `host: siteUrl` del robots.ts

## 🟠 Medio

### M-1: Faltan cabeceras de seguridad HTTP
- **Content-Security-Policy (CSP):** Ausente → riesgo de XSS
- **Permissions-Policy:** Ausente
- **Referrer-Policy:** Ausente
- **Corrección:** Añadir en next.config.ts, en la sección `headers()`:
  ```ts
  async headers() {
    return [{
      source: '/(.*)',
      headers: [
        { key: 'Content-Security-Policy', value: "default-src 'self'; script-src 'self' 'unsafe-inline'; ..." },
        { key: 'Referrer-Policy', value: 'strict-origin-when-cross-origin' },
        { key: 'Permissions-Policy', value: 'camera=(), microphone=(), geolocation=()' },
      ]
    }]
  }
  ```

### M-2: Favicon con query string
- URL del favicon: `/favicon.ico?favicon.74e62123.ico`
- El parámetro de query en el favicon es inusual y puede confundir a algunos crawlers
- **Corrección:** Usar URL limpia `/favicon.ico` en la metadata de icons[]

### M-3: Turbopack visible en bundle de producción
- Se detecta `turbopack-5c4a11fd52b3234a.js` en los chunks de producción
- Indica posible build de desarrollo desplegado en producción
- **Corrección:** Verificar que el build de Vercel use `next build` y no `next dev`
