import type { MetadataRoute } from "next";

const publicPaths = ["/", "/aviso-legal", "/privacidad", "/terminos", "/cookies"];

export default function sitemap(): MetadataRoute.Sitemap {
  const siteUrl =
    process.env.NEXT_PUBLIC_SITE_URL?.replace(/\/$/, "") ||
    "https://fantasy-vct-ten.vercel.app";

  return publicPaths.map((path) => ({
    url: `${siteUrl}${path}`,
    lastModified: new Date(),
    changeFrequency: path === "/" ? "weekly" : "yearly",
    priority: path === "/" ? 1 : 0.3,
  }));
}
