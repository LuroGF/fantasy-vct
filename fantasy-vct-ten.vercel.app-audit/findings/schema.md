# Datos Estructurados / Schema.org – Hallazgos

## Puntuación: 10/100

## ✅ Lo que funciona
- El manifest.json declara correctamente `"categories": ["sports", "games"]`
- Next.js metadataBase configurado (necesario para OG con URLs absolutas)

## 🔴 Crítico

### C-1: Cero datos estructurados en todo el sitio
- Análisis del HTML: **0 bloques de JSON-LD** detectados
- Ninguna página implementa Schema.org
- **Impacto:** Sin posibilidad de Rich Results (resultados enriquecidos) en Google. Se pierden: sitelinks search box, breadcrumbs, FAQPage, etc.

## 🟡 Alto

### A-1: Falta schema WebSite con SearchAction
Recomendado para la homepage:
```json
{
  "@context": "https://schema.org",
  "@type": "WebSite",
  "name": "VFantasy",
  "url": "https://fantasy-vct-ten.vercel.app",
  "description": "Fantasy Valorant VCT – Liga privada de esports"
}
```

### A-2: Falta schema Organization
```json
{
  "@context": "https://schema.org",
  "@type": "Organization",
  "name": "VFantasy",
  "url": "https://fantasy-vct-ten.vercel.app",
  "logo": "https://fantasy-vct-ten.vercel.app/icon-512.png",
  "sameAs": []
}
```

### A-3: Falta schema SoftwareApplication (para la app)
```json
{
  "@context": "https://schema.org",
  "@type": "SoftwareApplication",
  "name": "VFantasy",
  "applicationCategory": "GameApplication",
  "operatingSystem": "Web, Android, iOS",
  "offers": { "@type": "Offer", "price": "0", "priceCurrency": "EUR" },
  "description": "Fantasy league para el Valorant Champions Tour"
}
```

## 🟠 Medio

### M-1: Falta BreadcrumbList en páginas legales
Las páginas /aviso-legal, /privacidad, etc. deberían incluir breadcrumbs estructurados para mejorar la presentación en SERPs.

### M-2: Oportunidad FAQPage
Si se añade una sección FAQ a la landing (muy recomendable), implementar schema FAQPage para aparecer en los "featured snippets" de Google.

## Implementación recomendada
Crear un componente `<JsonLd>` en Next.js que inyecte JSON-LD en el `<head>` usando `<script type="application/ld+json">`.
