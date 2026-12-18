const cheerio = require("cheerio");

const aliases = process.argv.slice(2);

if (aliases.length === 0) {
  console.error("Usage: node scripts/audit-vlr-player-search.cjs <alias> [...]");
  process.exit(1);
}

async function searchPlayer(alias) {
  const requestedUrl = `https://www.vlr.gg/search/?q=${encodeURIComponent(alias)}`;
  const response = await fetch(requestedUrl, {
    headers: { "user-agent": "Mozilla/5.0 SpikePick VLR mapping audit" },
    redirect: "follow",
  });

  if (!response.ok) {
    throw new Error(`${alias}: VLR returned HTTP ${response.status}`);
  }

  const $ = cheerio.load(await response.text());
  const results = [];

  $('a[href*="/search/r/player/"]').each((_, element) => {
    const href = $(element).attr("href");
    const match = href?.match(/\/search\/r\/player\/(\d+)/);
    const foundAlias = $(element)
      .find(".search-item-title")
      .text()
      .replace(/\s+/g, " ")
      .trim();
    const description = $(element)
      .find(".search-item-desc")
      .text()
      .replace(/\s+/g, " ")
      .trim();

    if (match) results.push({ id: match[1], alias: foundAlias, description });
  });

  return { query: alias, results };
}

async function main() {
  const results = [];
  for (const alias of aliases) results.push(await searchPlayer(alias));
  console.log(JSON.stringify(results, null, 2));
}

main().catch((error) => {
  console.error(error instanceof Error ? error.message : String(error));
  process.exit(1);
});
