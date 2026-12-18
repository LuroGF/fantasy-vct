# Auditoría SEO Completa – VFantasy
**URL:** https://fantasy-vct-ten.vercel.app/
**Fecha de auditoría:** 16 de diciembre de 2026
**Stack tecnológico:** Next.js 16.1.6 · React 19 · Supabase · Vercel · Tailwind CSS 4

---

## Resumen Ejecutivo

### 🏥 Puntuación de Salud SEO: 35/100

| Categoría | Puntuación | Peso | Ponderado |
|-----------|-----------|------|-----------|
| SEO Técnico | 45/100 | 22% | 9.9 |
| Calidad de Contenido | 30/100 | 23% | 6.9 |
| SEO On-Page | 35/100 | 20% | 7.0 |
| Schema / Datos Estructurados | 10/100 | 10% | 1.0 |
| Rendimiento (CWV estimados) | 55/100 | 10% | 5.5 |
| AI Search Readiness | 20/100 | 10% | 2.0 |
| Imágenes | 55/100 | 5% | 2.75 |
| **TOTAL** | **35/100** | 100% | **35.1** |

### Tipo de Negocio Detectado
**App de Fantasy Esports (Fantasy VCT Valorant)** · En acceso anticipado / beta · Idiomas: ES/EN/FR · Mercado objetivo: comunidad hispanohablante de Valorant/VCT

### Top 5 Problemas Críticos
1. **Sin sitemap.xml** — /sitemap.xml devuelve 404. Google no puede descubrir el sitio.
2. **Sin etiquetas Open Graph** — Ningún preview al compartir en Discord, Twitter, WhatsApp
3. **Páginas legales con placeholders sin rellenar** — Riesgo legal + penalización SEO
4. **Contenido público de solo 112 caracteres** — El sitio es invisible para búsquedas orgánicas
5. **Cero datos estructurados** — Sin posibilidad de Rich Results en Google

### Top 5 Quick Wins
1. ✅ Crear `app/sitemap.ts` con 5 páginas públicas (30 minutos)
2. ✅ Añadir Open Graph metadata en `layout.tsx` (1 hora)
3. ✅ Completar placeholders en páginas legales (2 horas)
4. ✅ Crear imagen og:image 1200×630px (2 horas con Figma/Canva)
5. ✅ Mejorar título homepage con keywords en `app/page.tsx` (15 minutos)

---

## 1. SEO Técnico (45/100)

### ✅ Aspectos Positivos
- **HTTPS + HSTS** correctamente configurado (`max-age=63072000; includeSubDomains; preload`)
- **Cabeceras de seguridad básicas**: X-Frame-Options: DENY, X-Content-Type-Options: nosniff, X-XSS-Protection: 1; mode=block
- **robots.txt** correcto: permite rastreo de `/`, `/aviso-legal`, `/privacidad`, `/terminos`, `/cookies` y bloquea correctamente las rutas de app autenticadas
- **TTFB excelente**: 0.33 segundos (objetivo < 0.6s)
- **Next.js font optimization**: Inter + Oswald con preload automático (sin FOUT)
- **PWA completa**: manifest.json, service worker (`/sw.js`), iconos en múltiples resoluciones
- **`<html lang="es">`** correctamente configurado

### 🔴 Crítico

#### C-1: Sin sitemap.xml
```
GET /sitemap.xml → HTTP 404
```
No existe el fichero `app/sitemap.ts`. El robots.txt tampoco referencia ningún sitemap.

**Impacto**: Google no puede descubrir sistemáticamente las URLs del sitio. Sin sitemap, el rastreo depende completamente de que Google encuentre los enlaces, lo que puede tardar semanas o meses.

**Corrección** — Crear `app/sitemap.ts`:
```ts
import type { MetadataRoute } from "next";

export default function sitemap(): MetadataRoute.Sitemap {
  const baseUrl = process.env.NEXT_PUBLIC_SITE_URL || "https://fantasy-vct-ten.vercel.app";
  return [
    { url: baseUrl, lastModified: new Date(), changeFrequency: "monthly", priority: 1 },
    { url: `${baseUrl}/aviso-legal`, lastModified: new Date(), changeFrequency: "yearly", priority: 0.3 },
    { url: `${baseUrl}/privacidad`, lastModified: new Date(), changeFrequency: "yearly", priority: 0.3 },
    { url: `${baseUrl}/terminos`, lastModified: new Date(), changeFrequency: "yearly", priority: 0.3 },
    { url: `${baseUrl}/cookies`, lastModified: new Date(), changeFrequency: "yearly", priority: 0.2 },
  ];
}
```

Y en `app/robots.ts`, añadir la propiedad `sitemap`:
```ts
return {
  rules: { ... },
  sitemap: `${siteUrl}/sitemap.xml`,
  host: siteUrl, // (opcional, eliminar)
};
```

#### C-2: Sitemap no referenciado en robots.txt
Corollario del punto anterior. Los crawlers comprueban explícitamente el `Sitemap:` en robots.txt para descubrir URLs.

### 🟡 Alto

#### A-1: Cache-Control = no-cache en páginas públicas
```
Cache-Control: private, no-cache, no-store, max-age=0, must-revalidate
X-Vercel-Cache: MISS
```
Cada request al servidor va directamente al origen en Vercel sin pasar por el CDN edge. Para usuarios lejanos del datacenter (iad1), el TTFB puede ser significativamente mayor.

**Corrección** en `app/page.tsx` y páginas legales:
```ts
export const revalidate = 3600; // ISR: reconstruir cada hora máximo
```

#### A-2: Directiva `Host:` no estándar en robots.txt
La directiva `Host: https://fantasy-vct-ten.vercel.app` es un remanente de la sintaxis de Yandex. Google y Bing la ignoran. Eliminar `host: siteUrl` del `robots.ts`.

### 🟠 Medio

#### M-1: Faltan cabeceras HTTP de seguridad
| Cabecera | Estado |
|----------|--------|
| Strict-Transport-Security | ✅ Presente |
| X-Frame-Options | ✅ Presente |
| X-Content-Type-Options | ✅ Presente |
| X-XSS-Protection | ✅ Presente |
| Content-Security-Policy | ❌ Ausente |
| Referrer-Policy | ❌ Ausente |
| Permissions-Policy | ❌ Ausente |

**Corrección** en `next.config.ts`:
```ts
async headers() {
  return [{
    source: '/(.*)',
    headers: [
      { key: 'Referrer-Policy', value: 'strict-origin-when-cross-origin' },
      { key: 'Permissions-Policy', value: 'camera=(), microphone=(), geolocation=()' },
    ],
  }];
}
```

#### M-2: Favicon con query string
La URL del favicon es `/favicon.ico?favicon.74e62123.ico`. Usar URL limpia `/favicon.ico`.

---

## 2. Calidad de Contenido (30/100)

### ✅ Aspectos Positivos
- Meta description bien redactada en 3 idiomas (ES/EN/FR) con keywords relevantes
- Selector de idioma visible y funcional
- Páginas legales bien estructuradas (secciones claras, lenguaje apropiado)
- Sin cookies de seguimiento (buena práctica de privacidad y confianza)

### 🔴 Crítico

#### C-1: Páginas legales con placeholders sin rellenar publicadas en producción

Las siguientes páginas son **indexables** (permitidas en robots.txt) y contienen marcadores de posición:

**`/aviso-legal`**:
- `[NOMBRE Y APELLIDOS PENDIENTES]` — Nombre del titular
- `[PENDIENTE]` — Dirección
- `[CORREO DEFINITIVO PENDIENTE]` — Email de contacto
- `[NOMBRE DE LA APLICACIÓN]` — Nombre de la app

**`/privacidad`**: Nombre del responsable y email de privacidad pendientes

**`/terminos`**: `[NOMBRE DE LA APLICACIÓN]` sin rellenar

> ⚠️ **Riesgo Legal**: El artículo 10 de la LSSI-CE exige identificación completa del prestador. Con placeholders, el sitio incumple la ley. El RGPD también exige datos de contacto completos del responsable.

> ⚠️ **Riesgo SEO**: Google puede penalizar páginas con contenido incompleto o de tipo "lorem ipsum" como bajo valor.

**Corrección**: Completar INMEDIATAMENTE todos los datos con información real. Si el nombre del titular aún no está decidido, al menos usar el nombre de la empresa/proyecto definitivo.

### 🟡 Alto

#### A-1: Contenido público de 112 caracteres
El texto extraído de la homepage es literalmente:
```
ES
Acceso anticipado
VFantasy
Crea tu equipo de ensueño
Compite contra amigos
Gana
Iniciar sesión →
Crear cuenta
```

Google no tiene prácticamente nada para posicionar. Para búsquedas como:
- "fantasy valorant" — el sitio es invisible
- "VCT fantasy liga" — invisible
- "fantasy esports español" — invisible
- "fantasy valorant champions tour" — invisible

**Corrección**: Añadir a la landing page una sección informativa pública con al menos 300-500 palabras sobre:
- Qué es VFantasy
- Cómo funciona (crear plantilla, competir, ganar)
- Qué es el VCT y por qué importa
- Una FAQ con 5-7 preguntas comunes

### 🟠 Medio

#### M-1: Sin señales E-E-A-T
No existe ninguna señal de Experiencia, Expertise, Autoridad o Confianza:
- Sin página "Acerca de" / "Sobre nosotros"
- Sin información del equipo de desarrollo
- Sin blog ni contenido editorial
- Sin menciones en medios externos verificables

**Corrección**: Añadir al menos una sección "Quiénes somos" en la landing o en `/more`.

---

## 3. SEO On-Page (35/100)

### ✅ Aspectos Positivos
- `<html lang="es">` correcto
- H1 presente en todas las páginas públicas
- Template de título `%s | VFantasy` listo para páginas internas
- `id="main-content"` para navegación de accesibilidad
- `metadataBase` correctamente configurado

### 🔴 Crítico

#### C-1: Sin etiquetas Open Graph en ninguna página
Al revisar `app/layout.tsx`, el objeto `metadata` NO contiene ninguna etiqueta Open Graph:

```ts
// Estado actual — SIN Open Graph
export async function generateMetadata(): Promise<Metadata> {
  return {
    title: { default: "VFantasy", template: "%s | VFantasy" },
    description: descriptions[locale],
    manifest: "/manifest.json",
    // ... ❌ Sin openGraph: {}
    // ... ❌ Sin twitter: {}
  };
}
```

**Consecuencia**: Cuando un usuario comparte el enlace en:
- **Discord** (la plataforma principal de la comunidad VCT) → Sin preview
- **Twitter/X** → Sin imagen, sin título enriquecido
- **WhatsApp** → Sin preview visual
- **LinkedIn** → Sin descripción

Para una app de gaming cuya viralidad depende del boca a boca digital, esto es crítico.

**Corrección** — Añadir a `app/layout.tsx`:
```ts
openGraph: {
  title: "VFantasy – Fantasy Valorant VCT",
  description: descriptions[locale],
  url: "https://fantasy-vct-ten.vercel.app",
  siteName: "VFantasy",
  images: [{
    url: "/og-image.png",
    width: 1200,
    height: 630,
    alt: "VFantasy – Fantasy Valorant VCT",
  }],
  type: "website",
  locale: locale === "es" ? "es_ES" : locale === "en" ? "en_US" : "fr_FR",
},
twitter: {
  card: "summary_large_image",
  title: "VFantasy – Fantasy Valorant VCT",
  description: descriptions[locale],
  images: ["/og-image.png"],
},
```

#### C-2: Sin imagen og:image
No existe ningún archivo `/public/og-image.png` ni similar.

**Especificaciones**:
- Tamaño: **1200×630px** (ratio 1.91:1)
- Formato: PNG o JPG
- Peso: < 1MB (idealmente < 500KB)
- Contenido: Fondo bg-v-navy (#0F1923), logo VFantasy, tagline, opcionalmente captura de la interfaz

#### C-3: Sin metadata Open Graph en app/page.tsx (homepage)
La homepage no exporta ningún objeto `metadata` propio, por lo que usa solo los defaults del layout. Crear metadata específica para la homepage es especialmente importante ya que es la URL más compartida.

### 🟡 Alto

#### A-1: Sin canonical tags
Ninguna página incluye `<link rel="canonical">`. El metadata de Next.js tampoco incluye `alternates`.

**Corrección** en `layout.tsx`:
```ts
alternates: {
  canonical: "/",
},
```

Y en cada página que tenga URL propia:
```ts
// app/aviso-legal/page.tsx
export const metadata: Metadata = {
  title: "Aviso Legal",
  alternates: { canonical: "/aviso-legal" },
};
```

#### A-2: Sin hreflang a pesar de tener 3 idiomas
El sitio soporta ES/EN/FR mediante i18n pero no declara las versiones de idioma a Google.

**Corrección**: Implementar rutas por idioma (`/es/`, `/en/`, `/fr/`) o al menos añadir en metadata:
```ts
alternates: {
  languages: {
    "es": "https://fantasy-vct-ten.vercel.app",
    "en": "https://fantasy-vct-ten.vercel.app",
    "fr": "https://fantasy-vct-ten.vercel.app",
  }
}
```

### 🟠 Medio

#### M-1: Título de homepage demasiado genérico
| | Actual | Recomendado |
|--|--------|-------------|
| **Título** | `VFantasy` (8 chars) | `Fantasy Valorant VCT – Ligas Privadas en Español \| VFantasy` |
| **Longitud** | 8 caracteres | 60 caracteres |
| **Keywords** | 0 | 3-4 keywords relevantes |

#### M-2: H1 sin keywords de búsqueda
El H1 visible es solo "VFantasy". Un H1 más descriptivo ayudaría al posicionamiento:
- Alternativa 1: "Fantasy Valorant VCT"
- Alternativa 2: Mantener "VFantasy" pero añadir H2 "Ligas privadas del Valorant Champions Tour"

---

## 4. Schema / Datos Estructurados (10/100)

### Estado Actual
**0 bloques de JSON-LD** detectados en todo el sitio rastreable.

### Implementación Recomendada

**En `app/page.tsx`** — añadir component `<JsonLd>`:

```tsx
// Schema WebSite
const websiteSchema = {
  "@context": "https://schema.org",
  "@type": "WebSite",
  "name": "VFantasy",
  "url": "https://fantasy-vct-ten.vercel.app",
  "description": "Fantasy league para el Valorant Champions Tour",
  "inLanguage": ["es", "en", "fr"],
};

// Schema SoftwareApplication
const appSchema = {
  "@context": "https://schema.org",
  "@type": "SoftwareApplication",
  "name": "VFantasy",
  "applicationCategory": "GameApplication",
  "operatingSystem": "Web",
  "offers": { "@type": "Offer", "price": "0", "priceCurrency": "EUR" },
  "description": "Crea tu plantilla con jugadores del VCT, compite en ligas privadas",
};

// Schema Organization
const orgSchema = {
  "@context": "https://schema.org",
  "@type": "Organization",
  "name": "VFantasy",
  "url": "https://fantasy-vct-ten.vercel.app",
  "logo": "https://fantasy-vct-ten.vercel.app/icon-512.png",
};
```

**Una vez creada la FAQ**, añadir FAQPage schema para aparecer en featured snippets de Google.

---

## 5. Rendimiento (55/100)

> *PageSpeed Insights API devolvió HTTP 429 (rate limit). Métricas estimadas del análisis de código fuente.*

### ✅ Métricas Observadas
| Métrica | Valor | Objetivo |
|---------|-------|---------|
| TTFB | 0.33s | < 0.6s ✅ |
| Tamaño HTML homepage | 16.5 KB | < 50 KB ✅ |
| Fuentes preloaded | Sí (Inter + Oswald) | ✅ |
| Scripts async | Sí | ✅ |

### 🟡 Alto

#### A-1: Video de fondo puede impactar el LCP
El elemento `<video>` con `src="/videos/aimers-2027.mp4"` en el hero desktop puede ser el elemento LCP si es visible antes que cualquier texto. El video tiene:
- ✅ `media="(min-width: 640px) and (prefers-reduced-motion: no-preference)"` — no carga en móvil ni con preferencia de movimiento reducido
- ✅ `poster="/videos/aimers-2027-poster.webp"` — imagen placeholder mientras carga
- ✅ `preload="metadata"` — no descarga el video completo en page load

**Riesgo residual**: En escritorio con conexión rápida, si el video no se cargar rápido, el LCP puede ser lento.

**Acción**: Ejecutar `npx lighthouse https://fantasy-vct-ten.vercel.app/ --preset=desktop` para medir el LCP real.

#### A-2: Sin caché CDN en páginas públicas
`Cache-Control: private, no-cache, no-store` impide que Vercel Edge cachee las páginas. Para usuarios fuera de los datacenter de Vercel, el TTFB puede ser 3-5x mayor.

**Corrección**: Añadir `export const revalidate = 3600` en `app/page.tsx`.

### 🟠 Medio

#### M-1: Dos librerías de gráficas en el bundle
`chart.js` + `react-chartjs-2` + `recharts` — son 3 paquetes de charting. Elegir uno y eliminar los demás puede reducir el bundle ~100KB gzip.

#### M-2: framer-motion para animaciones simples
`framer-motion@12.30.0` (~50KB gzip) para principalmente la animación "bounce-subtle" del badge de acceso anticipado. Tailwind CSS animation puede reemplazar esto.

---

## 6. AI Search Readiness (20/100)

### ✅ Aspectos Positivos
- robots.txt permite acceso a páginas públicas a todos los crawlers (incluyendo GPTBot, Claude-Web, PerplexityBot)

### 🔴 Crítico

**El sitio es prácticamente invisible para sistemas de IA** porque:
1. Solo 112 caracteres de contenido público
2. Sin `/llms.txt`
3. Sin artículos ni guías que los LLMs puedan indexar y citar
4. Toda la información relevante está detrás de autenticación

### Acciones Recomendadas

**1. Crear `/public/llms.txt`:**
```
# VFantasy
> Fantasy league gratuita para el Valorant Champions Tour (VCT)

## Qué es VFantasy
VFantasy es un juego de fantasy esports basado en el VCT de Riot Games.
Los usuarios crean plantillas con jugadores profesionales del VCT y
compiten en ligas privadas acumulando puntos según el rendimiento real.

## Páginas públicas disponibles
- / : Landing page y registro
- /privacidad : Política de privacidad
- /terminos : Términos de uso
- /aviso-legal : Información legal
- /cookies : Política de cookies

## Contacto
[pendiente de completar]
```

**2. Publicar al menos una página de contenido** sobre cómo funciona el VCT Fantasy, accesible sin login.

---

## 7. Imágenes (55/100)

### ✅ Aspectos Positivos
- Poster del video en WebP (`aimers-2027-poster.webp`)
- Iconos PWA en resoluciones adecuadas (192px y 512px)
- Video con `aria-hidden="true"` correctamente

### Hallazgos

| Problema | Severidad | Estado |
|----------|-----------|--------|
| Sin og:image | 🔴 Crítico | No existe /public/og-image.png |
| Imágenes PNG en /players/ y /equipos/ | 🟠 Medio | 70+ PNG convertibles a WebP |
| Favicon con query string | 🟠 Medio | URL no estándar |
| hero-bg.png posiblemente sin uso | 🟢 Bajo | Revisar si se usa |

---

## Plan de Acción Priorizado

### 🔴 Fase 1: Correcciones Críticas (Esta semana — Días 1-3)

| # | Acción | Tiempo | Archivo |
|---|--------|--------|---------|
| 1 | Completar placeholders en páginas legales | 2h | `lib/i18n/legal.ts` o similar |
| 2 | Añadir openGraph y twitter en layout.tsx | 1h | `app/layout.tsx` |
| 3 | Crear og-image.png (1200×630) con branding | 2h | Figma/Canva → `public/og-image.png` |
| 4 | Crear `app/sitemap.ts` con 5 páginas | 30min | `app/sitemap.ts` |
| 5 | Añadir sitemap a robots.ts | 5min | `app/robots.ts` |
| 6 | Mejorar título homepage con keywords | 15min | `app/page.tsx` |

**Tiempo total estimado: 6-7 horas**

### 🟡 Fase 2: Mejoras de Alto Impacto (Semana 2)

| # | Acción | Tiempo | Archivo |
|---|--------|--------|---------|
| 7 | Añadir canonical + hreflang en todas las páginas | 1h | `app/layout.tsx` + páginas |
| 8 | Implementar schema JSON-LD (WebSite + Organization + App) | 2h | Componente nuevo |
| 9 | Configurar ISR en páginas públicas | 30min | `app/page.tsx` + legales |
| 10 | Eliminar directiva Host de robots.ts | 5min | `app/robots.ts` |
| 11 | Añadir Referrer-Policy + Permissions-Policy | 30min | `next.config.ts` |

**Tiempo total estimado: 4-5 horas**

### 🟠 Fase 3: Contenido y Autoridad (Semanas 3-4)

| # | Acción | Tiempo | Impacto |
|---|--------|--------|---------|
| 12 | Crear landing pública extendida (500+ palabras) | 4h | Alto — posicionamiento orgánico |
| 13 | Añadir sección FAQ (5-10 preguntas) | 2h | Alto — featured snippets |
| 14 | Implementar FAQPage schema | 1h | Alto — rich results |
| 15 | Crear `/public/llms.txt` | 30min | Medio — AI search |
| 16 | Elegir entre Chart.js y Recharts, eliminar una | 1h | Medio — bundle size |
| 17 | Convertir imágenes PNG de jugadores/equipos a WebP | 2h | Medio — rendimiento |

### 🟢 Fase 4: Monitorización Continua

| # | Acción | Prioridad |
|---|--------|-----------|
| 18 | Configurar Google Search Console y enviar sitemap | Alta |
| 19 | Configurar Google Analytics 4 | Alta |
| 20 | Ejecutar Lighthouse y medir LCP real | Alta |
| 21 | Crear cuentas en redes sociales (Twitter/X, TikTok) | Media |
| 22 | Capturar drift baseline para detectar regresiones | Media |

---

## Apéndice: Análisis Técnico Detallado

### Cabeceras HTTP Completas (Homepage)
```
HTTP/1.1 200 OK
Age: 0
Cache-Control: private, no-cache, no-store, max-age=0, must-revalidate
Content-Type: text/html; charset=utf-8
Strict-Transport-Security: max-age=63072000; includeSubDomains; preload
X-Content-Type-Options: nosniff
X-Frame-Options: DENY
X-Powered-By: Next.js
X-Vercel-Cache: MISS
X-Xss-Protection: 1; mode=block
```

### robots.txt Completo
```
User-Agent: *
Allow: /
Allow: /aviso-legal
Allow: /privacidad
Allow: /terminos
Allow: /cookies
Disallow: /api/
Disallow: /auth/
Disallow: /dashboard
Disallow: /forgot-password
Disallow: /leagues
Disallow: /login
Disallow: /market
Disallow: /more
Disallow: /players
Disallow: /ranking
Disallow: /register
Disallow: /reset-password
Disallow: /schedule
Disallow: /shop
Disallow: /stats
Disallow: /team
Host: https://fantasy-vct-ten.vercel.app
```

### Páginas Públicas Rastreadas
| URL | Status | Indexable | Contenido |
|-----|--------|-----------|-----------|
| / | 200 | ✅ Sí | Landing page — 112 chars |
| /aviso-legal | 200 | ✅ Sí | Aviso legal — placeholders |
| /privacidad | 200 | ✅ Sí | Privacidad — placeholders |
| /terminos | 200 | ✅ Sí | Términos de uso |
| /cookies | 200 | ✅ Sí | Política de cookies |
| /sitemap.xml | **404** | ❌ | No existe |

### Dependencias con Impacto en SEO/Rendimiento
| Dependencia | Versión | Impacto | Acción |
|-------------|---------|---------|--------|
| next | 16.1.6 | — | ✅ Versión reciente |
| framer-motion | 12.30.0 | Bundle +50KB | Evaluar reemplazar por CSS |
| chart.js | 4.5.1 | Bundle duplicado | Elegir una sola librería |
| recharts | 3.7.0 | Bundle duplicado | Elegir una sola librería |
| cheerio | 1.2.0 | Scraping interno | — |

---

*Auditoría generada con claude-seo · 16 de diciembre de 2026*
*Dominio: fantasy-vct-ten.vercel.app · Stack: Next.js 16 / Vercel*
