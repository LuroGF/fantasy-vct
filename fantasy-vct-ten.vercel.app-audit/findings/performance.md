# Rendimiento – Hallazgos

## Puntuación estimado: 55/100
*Nota: PageSpeed Insights API devolvió HTTP 429 (límite de rate). Las estimaciones se basan en análisis del código fuente, cabeceras HTTP y estructura de la página.*

## ✅ Lo que funciona
- TTFB medido: **0.33 segundos** (excelente — objetivo <0.6s)
- Fuentes optimizadas con `next/font` (Inter + Oswald): preload automático, sin FOUT
- Imágenes de equipos y jugadores en formato PNG (mejorable a WebP/AVIF)
- Poster de video presente (`/videos/aimers-2027-poster.webp`) en formato WebP
- Service worker registrado (`/sw.js`) para caché PWA
- Video con `preload="metadata"` (no precarga el archivo completo)

## 🟡 Alto

### A-1: Video de fondo en hero — Riesgo de LCP alto
- El hero usa un video de fondo (`/videos/aimers-2027.mp4`) como elemento decorativo
- El video tiene media query `(min-width: 640px) and (prefers-reduced-motion: no-preference)` lo cual es BUENO
- Pero en escritorio, la carga del MP4 puede retrasar el LCP
- El tamaño del archivo de video no ha podido medirse pero los MP4 de fondos suelen ser >1MB
- **Corrección:** 
  - Verificar que el video no es el LCP element
  - Considerar reemplazar por un CSS gradient + imagen estática en móvil
  - Comprimir el MP4 con H.265/WebM si el tamaño es >500KB

### A-2: 12+ chunks de JavaScript cargados en paralelo
Detectados en la homepage:
- `bc62e0ea56e2a511.js`, `058b964a73f6b334.js`, `60c8bfec25276194.js`
- `07e55fd82a066cb7.js`, `82abf2d65f5428ae.js`, `turbopack-5c4a11fd52b3234a.js`
- `a333dfe699154663.js`, `5bd52bbfffa09191.js`, `fd7891611a04f1d4.js`
- Y varios más...

**Riesgo:** Bloqueo de render si algún script no tiene async/defer. Todos los scripts observados usan `async` (bueno). Pero la cantidad de requests paralelos puede saturar la conexión en móviles lentos.
- **Corrección:** Revisar el bundle analyzer (`ANALYZE=true next build`) para identificar dependencias grandes

### A-3: Framer Motion importado (peso considerable)
- `framer-motion@12.30.0` en package.json
- Framer Motion añade ~50KB gzip al bundle
- Para una app con animaciones básicas (badge "Acceso anticipado" bouncing), puede ser excesivo
- **Corrección:** Evaluar si Tailwind CSS animations pueden reemplazar las animaciones simples

## 🟠 Medio

### M-1: Sin caché de CDN en páginas públicas
- `Cache-Control: private, no-cache, no-store` impide caché en Vercel Edge
- **Impacto directo en TTFB** para usuarios lejanos al servidor de origen
- **Corrección:** Para la landing page pública, configurar:
```ts
// En app/page.tsx o mediante next.config.ts
export const revalidate = 3600; // ISR cada hora
```

### M-2: Imágenes PNG de jugadores y equipos (no optimizadas)
- `/public/players/*.png` y `/public/equipos/*.png`
- Formato PNG puede ser mayor que WebP/AVIF equivalente
- **Corrección:** Usar `<Image>` de Next.js para conversión automática a WebP/AVIF, o convertir los PNG a WebP al subir

### M-3: recharts y chart.js ambos en dependencias
- `chart.js@4.5.1` + `react-chartjs-2@5.3.1` Y también `recharts@3.7.0`
- Son dos librerías de gráficas distintas cargadas juntas
- **Corrección:** Elegir una sola librería de gráficas y eliminar la otra

## 🟢 Bajo

### B-1: hero-bg.png en public/ no utilizado visiblemente
- Existe `/public/hero-bg.png` pero el hero usa el video
- Si es un asset no usado, puede eliminarse para reducir el tamaño del despliegue
