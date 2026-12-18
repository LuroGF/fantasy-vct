# Imágenes – Hallazgos

## Puntuación: 55/100

## ✅ Lo que funciona
- Poster del video de fondo en WebP (formato moderno): `/videos/aimers-2027-poster.webp`
- Iconos PWA en dos resoluciones: icon-192.png y icon-512.png
- Apple touch icon: apple-icon.png (180×180)
- Screenshot para la manifest: screenshot-mobile.png (390×844)
- Logos de equipos disponibles en /public/equipos/
- Fotos de jugadores disponibles en /public/players/

## 🟡 Alto

### A-1: Sin imagen og:image para compartir en redes
- No existe ninguna imagen `/og-image.png`, `/og-image.jpg` o similar
- Esta imagen es ESENCIAL: aparece cuando alguien comparte VFantasy en Discord, Twitter/X, WhatsApp
- **Especificaciones recomendadas:** 1200×630px, <1MB, formato PNG o JPG
- **Contenido sugerido:** Fondo oscuro (bg-v-navy), logo VFantasy en rojo, tagline "Fantasy Valorant VCT", capturas de la interfaz

### A-2: Imágenes de jugadores y equipos en formato PNG
- 70+ imágenes PNG en /public/players/ y /public/equipos/
- PNG puede ser 2-4x más pesado que WebP equivalente
- **Corrección:** Convertir a WebP (herramienta: `cwebp`, o usar la optimización automática de Next.js Image)

## 🟠 Medio

### M-1: Favicon con query string
- `/favicon.ico?favicon.74e62123.ico` — URL de favicon con parámetro inusual
- Puede confundir a herramientas y crawlers
- **Corrección:** En la metadata de icons, usar `/favicon.ico` sin parámetros

### M-2: hero-bg.png posiblemente sin usar
- Existe `/public/hero-bg.png` pero el hero actual usa video
- Si es un asset no utilizado, eliminarlo reduce el tamaño del despliegue

### M-3: Sin dimensiones width/height en imágenes estáticas
- Las imágenes servidas directamente (no mediante next/image) pueden causar CLS
- **Corrección:** Siempre usar el componente `<Image>` de Next.js con width y height declarados

## 🟢 Bajo

### B-1: Alt texts no verificables para imágenes internas
- Las imágenes de jugadores y equipos dentro de la app (detrás de auth) no han podido auditarse
- Asegurarse de que todos los `<Image>` tienen alt="" descriptivo o alt="" vacío si son decorativos
- El video de fondo tiene `aria-hidden="true"` correctamente

### B-2: screenshot-mobile.png en manifest
- Solo hay una screenshot en el manifest (mobile, 390×844)
- Recomendado añadir screenshot desktop para mejor presentación en la prompt de instalación de la PWA
