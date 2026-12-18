# Legibilidad para IA / AI Search Readiness – Hallazgos

## Puntuación: 20/100

## Contexto
La búsqueda con IA (ChatGPT, Perplexity, Google AI Overviews, Bing Copilot) indexa y cita sitios web. Para una app de gaming dirigida a jóvenes que usan herramientas de IA constantemente, la visibilidad en AI Search es especialmente relevante.

## 🔴 Crítico

### C-1: Sin /llms.txt
- No existe el archivo `/llms.txt` para indicar a agentes de IA cómo acceder al contenido
- Este archivo (propuesto estándar emergente) describe el sitio a modelos de lenguaje
- **Corrección:** Crear `/public/llms.txt`:
```
# VFantasy
> Fantasy league para el Valorant Champions Tour (VCT)

## Descripción
VFantasy es un juego de fantasy esports gratuito basado en el VCT de Riot Games.
Los jugadores crean plantillas con pros del VCT, compiten en ligas privadas y
acumulan puntos según el rendimiento real de los jugadores en los torneos.

## Páginas públicas
- /: Landing page y acceso
- /aviso-legal: Información legal
- /privacidad: Política de privacidad
- /terminos: Términos de uso
- /cookies: Política de cookies

## Contacto
[pendiente]
```

### C-2: Contenido citeable prácticamente nulo
- Solo 112 caracteres de texto público
- Ningún artículo, guía, ni página de contenido
- Los LLMs no tienen nada que citar de VFantasy
- **Corrección:** Publicar contenido educativo sobre VCT fantasy (aunque sea una sola página bien escrita)

## 🟡 Alto

### A-1: Sin robots.txt para AI crawlers
- Crawlers de IA (GPTBot, Claude-Web, PerplexityBot, Amazonbot) siguen robots.txt
- Actualmente solo bloqueados /api/ y las rutas de app autenticadas
- Las páginas públicas SÍ son accesibles (correcto)
- **Verificar:** Que no se quiera bloquear explícitamente algunos bots de IA añadiendo reglas específicas

### A-2: Acceso agentico limitado
- El sitio es completamente app-gated: sin login no hay contenido
- No hay API pública ni endpoints de datos accesibles para agentes
- Citabilidad AI: muy baja

## 🟠 Medio

### M-1: Sin señales de marca en la web
- VFantasy no aparece citado en ninguna fuente externa conocida
- No hay redes sociales vinculadas
- No hay menciones de marca rastreables
- **Corrección:** Crear perfil en Twitter/X, Instagram, o TikTok con contenido del VCT. Los LLMs aprenden del contenido social también.

### M-2: Sin contenido estructurado citable
- Para que Google AI Overviews cite VFantasy como respuesta a "cómo jugar fantasy VCT", el sitio necesita contenido textual claro y estructurado con H2/H3 y listas
- Actualmente imposible con solo la landing page
