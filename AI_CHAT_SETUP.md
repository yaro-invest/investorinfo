# Dagelijkse Investor Briefing instellen

De website toont één dagelijkse marktsamenvatting met een link naar de officiële bron. De AI-chat is uit de website verwijderd. De briefing draait los daarvan eenmaal per dag via de Cloudflare Worker: de Worker leest publieke RSS-feeds van de Federal Reserve, ECB en SEC, maakt één samenvatting en bewaart die in Workers KV. Bezoekers lezen alleen het opgeslagen item; hun bezoek start geen AI-run.

## Cloudflare instellen

1. Controleer dat je Cloudflare-account op **Workers Free** staat als je geen extra gebruikskosten wilt.
2. Maak onder **Workers & Pages → KV** een namespace aan, bijvoorbeeld `investor-daily-briefing`.
3. Open de Investor Tool Worker en ga naar **Settings → Bindings → Add binding → KV Namespace**. Koppel de namespace met **Variable name** exact `DAILY_BRIEFING`.
4. Controleer dat de Workers AI-binding met variabelenaam exact `AI` aanwezig is.
5. Ga naar **Triggers → Cron Triggers → Add Cron Trigger** en gebruik `0 7 * * *` voor dagelijks 07:00 UTC (08:00 in Nederland in de winter; 09:00 in de zomer).
6. Open **Edit code**, vervang de Worker-code door [`worker.js`](./worker.js) en klik **Deploy**. De websitecode staat in [`index.html`](./index.html) en wordt via GitHub Pages gepubliceerd. De eerste briefing verschijnt na de eerste geslaagde geplande run.

## Kosten en gedrag

Er zijn geen betaalde nieuws-API’s of aparte provider-API-sleutels nodig. Per geplande run doet de code maximaal één Workers AI-aanroep en één KV-write; elke paginaweergave doet één KV-read. Er zijn geen retries. Bij mislukte feeds of AI blijft de vorige briefing staan; als er geen geschikte bronitems zijn, wordt geen nieuwe briefing gemaakt.

Cloudflare publiceert gratis dagquota voor Workers AI, Workers en KV. Workers AI heeft 10.000 Neurons per account per dag; Workers Free weigert verdere AI-aanroepen zodra die gratis allowance is verbruikt. KV en Worker-requests delen eveneens dagquota. Die quota gelden voor het hele Cloudflare-account en kunnen ook door andere projecten worden gebruikt. Op **Workers Paid** kan verbruik boven inbegrepen quota kosten veroorzaken; de code kan Cloudflare-billing niet blokkeren. Bekijk de actuele [Workers-prijzen](https://developers.cloudflare.com/workers/platform/pricing/), [Workers AI-prijzen](https://developers.cloudflare.com/workers-ai/platform/pricing/) en [KV-prijzen](https://developers.cloudflare.com/kv/platform/pricing/).

De samenvatting selecteert uit recente officiële feed-items en toont altijd de bronlink en tijdstempel. De feeds vormen geen volledige nieuws- of economische agenda. Automatische samenvattingen kunnen fouten bevatten; controleer de bron. De briefing is geen beleggingsadvies.

## Probleem oplossen

Als er geen briefing verschijnt, controleer de `DAILY_BRIEFING`-KV-binding, de Workers AI-binding `AI`, de Cron Trigger `0 7 * * *` en de Worker Logs na de eerstvolgende run. Er wordt bewust geen AI-aanroep gestart wanneer iemand de website opent.
