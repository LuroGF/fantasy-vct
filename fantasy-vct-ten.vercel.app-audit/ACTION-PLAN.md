# Plan de Acción SEO – VFantasy
**Puntuación actual: 35/100 → Objetivo: 65/100 en 4 semanas**

---

## 🔴 FASE 1 — Crítico (Días 1-3, ~7 horas)

### 1. Completar páginas legales [LEGAL + SEO]
**Tiempo:** 2 horas
**Archivos:** `lib/i18n/legal.ts` (o donde estén los textos)
**Qué hacer:** Sustituir todos los placeholders con datos reales:
- `[NOMBRE Y APELLIDOS PENDIENTES]` → Nombre real del titular
- `[PENDIENTE]` → Dirección real
- `[CORREO DEFINITIVO PENDIENTE]` → Email real de contacto
- `[NOMBRE DE LA APLICACIÓN]` → "VFantasy"

### 2. Añadir Open Graph + Twitter Card [SOCIAL SHARING]
**Tiempo:** 1 hora
**Archivo:** `app/layout.tsx`
```ts
// Añadir a la función generateMetadata():
openGraph: {
  title: "VFantasy – Fantasy Valorant VCT",
  description: descriptions[locale],
  url: process.env.NEXT_PUBLIC_SITE_URL || "https://fantasy-vct-ten.vercel.app",
  siteName: "VFantasy",
  images: [{ url: "/og-image.png", width: 1200, height: 630, alt: "VFantasy" }],
  type: "website",
},
twitter: {
  card: "summary_large_image",
  title: "VFantasy – Fantasy Valorant VCT",
  description: descriptions[locale],
  images: ["/og-image.png"],
},
```

### 3. Crear imagen og:image [SOCIAL SHARING]
**Tiempo:** 2 horas
**Destino:** `public/og-image.png`
**Especificaciones:** 1200×630px, fondo #0F1923 (bg-v-navy), logo/título VFantasy en rojo #FF4655, tagline en blanco, opcionalmente una captura de pantalla de la app. Usar Figma o Canva.

### 4. Crear sitemap.xml [INDEXACIÓN]
**Tiempo:** 30 minutos
**Archivo:** Crear `app/sitemap.ts`
```ts
import type { MetadataRoute } from "next";
export default function sitemap(): MetadataRoute.Sitemap {
  const baseUrl = process.env.NEXT_PUBLIC_SITE_URL || "https://fantasy-vct-ten.vercel.app";
  return [
    { url: baseUrl, lastModified: new Date(), changeFrequency: "monthly", priority: 1 },
    { url: `${baseUrl}/aviso-legal`, changeFrequency: "yearly", priority: 0.3 },
    { url: `${baseUrl}/privacidad`, changeFrequency: "yearly", priority: 0.3 },
    { url: `${baseUrl}/terminos`, changeFrequency: "yearly", priority: 0.3 },
    { url: `${baseUrl}/cookies`, changeFrequency: "yearly", priority: 0.2 },
  ];
}
```
Y en `app/robots.ts`, añadir: `sitemap: \`\${siteUrl}/sitemap.xml\``

### 5. Mejorar título de la homepage [ON-PAGE SEO]
**Tiempo:** 15 minutos
**Archivo:** `app/page.tsx`
```ts
export const metadata: Metadata = {
  title: "Fantasy Valorant VCT – Ligas Privadas en Español",
  description: "Crea tu plantilla con jugadores del VCT, compite en ligas privadas y demuestra quién es el mejor entrenador de Valorant.",
};
```

---

## 🟡 FASE 2 — Alto Impacto (Semana 2, ~5 horas)

### 6. Canonical + hreflang [TÉCNICO]
**Tiempo:** 1 hora
**Archivo:** `app/layout.tsx` + páginas individuales
```ts
alternates: {
  canonical: "/",
  languages: { "es": "/", "en": "/", "fr": "/" }
},
```

### 7. Schema JSON-LD [RICH RESULTS]
**Tiempo:** 2 horas
**Archivo:** Crear `components/JsonLd.tsx` y usarlo en `app/page.tsx`
Implementar: WebSite + Organization + SoftwareApplication

### 8. ISR en páginas públicas [RENDIMIENTO]
**Tiempo:** 30 minutos
Añadir `export const revalidate = 3600;` en `app/page.tsx` y en las páginas legales.

### 9. Limpiar robots.ts [TÉCNICO]
**Tiempo:** 5 minutos
Eliminar `host: siteUrl` y añadir `sitemap: \`\${siteUrl}/sitemap.xml\``

### 10. Cabeceras de seguridad adicionales [TÉCNICO]
**Tiempo:** 30 minutos
Añadir en `next.config.ts`:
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

### 11. Enviar a Google Search Console [INDEXACIÓN]
**Tiempo:** 30 minutos
- Verificar propiedad en Search Console
- Enviar sitemap.xml
- Revisar cobertura de indexación

---

## 🟠 FASE 3 — Contenido y Autoridad (Semanas 3-4)

### 12. Landing page pública extendida [CONTENIDO]
Añadir secciones a la homepage sin login:
- "¿Qué es VFantasy?" — descripción clara (100 palabras)
- "¿Cómo funciona?" — 3-4 pasos con iconos
- "¿Qué es el VCT?" — contexto para usuarios nuevos (100 palabras)
- Capturas de pantalla de la app

### 13. Sección FAQ pública [CONTENIDO + SCHEMA]
5-10 preguntas frecuentes:
- ¿Es gratis VFantasy? ✓
- ¿Qué es el VCT? ✓
- ¿Cómo se puntúan los jugadores? ✓
- ¿Cómo creo mi primera liga? ✓
- ¿Puedo jugar sin saber de Valorant? ✓
- ¿Cuándo empieza la próxima temporada? ✓

Añadir FAQPage schema JSON-LD.

### 14. Crear /public/llms.txt [AI SEARCH]
**Tiempo:** 30 minutos
Descripción del sitio para agentes de IA (ver template en hallazgos)

### 15. Optimizar bundle JS [RENDIMIENTO]
- Elegir entre `chart.js` y `recharts`, eliminar la otra
- Evaluar si framer-motion puede reemplazarse por animaciones CSS de Tailwind

---

## 🟢 FASE 4 — Monitorización Continua

### 16. Google Analytics 4
- Instalar GA4 para medir tráfico orgánico
- Configurar conversiones: registro completado, liga creada

### 17. PageSpeed Insights mensual
- `npx lighthouse https://fantasy-vct-ten.vercel.app/ --preset=desktop`
- Objetivo LCP < 2.5s, CLS < 0.1, INP < 200ms

### 18. Drift baseline
- Capturar baseline SEO del sitio con claude-seo para detectar regresiones futuras

### 19. Redes sociales
- Crear perfil en Twitter/X y/o TikTok
- Publicar contenido relacionado con el VCT para construir autoridad de dominio
- Enlazar el sitio web desde los perfiles

---

## Impacto Esperado

| Fase | Puntuación Estimada | Mejora |
|------|--------------------|----|
| Actual | 35/100 | — |
| Tras Fase 1 | 50/100 | +15 pts |
| Tras Fase 2 | 58/100 | +8 pts |
| Tras Fase 3 | 68/100 | +10 pts |
| Tras Fase 4 | 72/100 | +4 pts |

*Las puntuaciones son estimaciones basadas en la importancia ponderada de cada categoría.*
