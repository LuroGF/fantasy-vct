# SEO On-Page – Hallazgos

## Puntuación: 35/100

## ✅ Lo que funciona
- `<html lang="es">` correctamente configurado (idioma del sitio)
- Meta viewport configurada con maximum-scale=5
- H1 presente en todas las páginas públicas
- Meta description presente (en 3 idiomas con i18n)
- Template de título configurado: `%s | VFantasy` para páginas internas
- Estructura semántica: uso correcto de main, h1, h2, etc. en el dashboard
- id="main-content" para navegación de accesibilidad

## 🔴 Crítico

### C-1: Sin etiquetas Open Graph (ninguna página)
El metadata de layout.tsx no incluye **ninguna** etiqueta Open Graph:
```
❌ og:title      — AUSENTE
❌ og:description — AUSENTE
❌ og:image      — AUSENTE
❌ og:url        — AUSENTE
❌ og:type       — AUSENTE
❌ og:site_name  — AUSENTE
```
**Impacto:** Cuando alguien comparte VFantasy en Twitter/X, Discord, WhatsApp, LinkedIn... no aparece ningún preview. Para una app de gaming cuya comunidad se comunica principalmente por Discord, esto es un **desastre de viralidad**.
**Corrección:** Añadir en layout.tsx:
```ts
openGraph: {
  title: "VFantasy – Fantasy Valorant VCT",
  description: "Crea tu plantilla con jugadores del VCT, compite en ligas privadas y demuestra quién es el mejor entrenador de Valorant.",
  url: "https://fantasy-vct-ten.vercel.app",
  siteName: "VFantasy",
  images: [{ url: "/og-image.png", width: 1200, height: 630, alt: "VFantasy" }],
  type: "website",
  locale: "es_ES",
},
twitter: {
  card: "summary_large_image",
  title: "VFantasy – Fantasy Valorant VCT",
  description: "Crea tu plantilla, compite en ligas privadas.",
  images: ["/og-image.png"],
},
```

### C-2: Sin imagen OG (og:image)
- No existe ninguna imagen `/og-image.png` ni similar en /public/
- Esta imagen es ESENCIAL para que el preview se vea al compartir en redes sociales
- Tamaño recomendado: 1200×630 px
- **Corrección:** Diseñar una imagen OG de marca (fondo oscuro con degradado v-navy, logo VFantasy en rojo v-red, tagline)

## 🟡 Alto

### A-1: Sin canonical tags
- Ninguna página tiene `<link rel="canonical" href="...">`
- El metadata de Next.js no incluye `alternates: { canonical: ... }`
- **Impacto:** Si el sitio es accesible por múltiples URLs (con/sin www, con/sin trailing slash, versión de staging), puede generarse contenido duplicado
- **Corrección:** Añadir a layout.tsx:
```ts
alternates: {
  canonical: "/",
  languages: { "es": "/", "en": "/", "fr": "/" }
}
```

### A-2: Sin hreflang a pesar de tener 3 idiomas
- El sitio tiene selector de idioma (ES/EN/FR) con i18n completo
- NO existen etiquetas `<link rel="alternate" hreflang="...">` en ninguna página
- **Impacto:** Google no sabe que hay versiones del sitio en inglés y francés → no puede dirigir a usuarios internacionales a la versión correcta
- **Corrección:** Añadir en metadata:
```ts
alternates: {
  languages: {
    "es": "https://fantasy-vct-ten.vercel.app/?lang=es",
    "en": "https://fantasy-vct-ten.vercel.app/?lang=en",
    "fr": "https://fantasy-vct-ten.vercel.app/?lang=fr",
  }
}
```
O mejor aún: implementar rutas de idioma tipo `/es/`, `/en/`, `/fr/`

## 🟠 Medio

### M-1: Título de homepage demasiado genérico
- Actual: `VFantasy`
- Ideal: `VFantasy – Fantasy Valorant VCT | Ligas Privadas`
- El título es el factor de ranking on-page más importante
- **Corrección:** En app/page.tsx añadir:
```ts
export const metadata: Metadata = {
  title: "Fantasy Valorant VCT – Ligas Privadas en Español",
  description: "Crea tu plantilla con jugadores del VCT..."
}
```

### M-2: H1 de homepage es solo el nombre de marca
- H1 actual: "VFantasy" — no contiene keywords de búsqueda
- **Corrección:** Cambiar el H1 visible a "Fantasy Valorant VCT" o mantener "VFantasy" pero añadir un H2 con keywords como "Ligas privadas de Valorant Champions Tour"

### M-3: Páginas legales sin metadata propia
- /aviso-legal, /privacidad, /terminos, /cookies no tienen metadata exportada
- Usan solo el título/descripción por defecto ("VFantasy")
- **Corrección:** Añadir metadata específica a cada página legal, ej:
```ts
export const metadata: Metadata = {
  title: "Aviso Legal",
  description: "Información jurídica de VFantasy...",
  robots: { index: false, follow: false } // si se prefiere no indexar
}
```

### M-4: Login y register indexados por error
- `/login` y `/register` están en Disallow de robots.txt (correcto)
- Pero si Google los descubre por enlaces, podría intentar indexarlos
- **Corrección:** Añadir a esas páginas: `export const metadata = { robots: { index: false, follow: false } }`
