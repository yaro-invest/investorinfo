# AI-chat instellen voor Investor Tool

De chatbot gebruikt een backend in Cloudflare Worker. OpenAI-, Anthropic- en Manus-sleutels horen uitsluitend als Worker Secrets opgeslagen te worden. Zet ze niet in `index.html`, GitHub, screenshots of chatberichten.

## Eenmalige installatie

1. Open het Supabase-project dat in `index.html` staat. Ga naar **SQL Editor → New query**, plak de volledige inhoud van [`ai-chat-setup.sql`](./ai-chat-setup.sql) en klik **Run**. Dit maakt een afgeschermde teller aan die per ingelogde gebruiker maximaal **20 chatverzoeken per 24 uur** toelaat. Er worden geen vragen of antwoorden in Supabase opgeslagen. De teller wordt atomisch bijgewerkt, zodat parallelle verzoeken de grens niet kunnen omzeilen.

2. Maak bij elke gewenste aanbieder een aparte API-sleutel aan: OpenAI Platform, Anthropic Console en Manus API. Een ChatGPT Plus/Pro-abonnement is geen OpenAI API-sleutel; Claude-abonnementen zijn ook niet hetzelfde als Anthropic API-billing. De API-verzoeken worden afgerekend volgens het afzonderlijke API-account van de eigenaar. Manus-verzoeken verbruiken de credits/limieten van het Manus-account waarvan de API-sleutel is gebruikt. De providers kunnen hun prijzen en modellen aanpassen; bekijk die in de providerconsole voordat je de sleutel activeert.

3. Open in Cloudflare **Workers & Pages → de bestaande Investor Tool Worker → Edit code**. Vervang de Worker-code door [`worker.js`](./worker.js) en deploy. De bestaande SEC/FRED/koersen/crypto-proxy blijft in dat bestand behouden; ook komen er AI-routes bij onder `/ai-chat`.

4. Open de Worker-instellingen **Settings → Variables and Secrets → Add**. Voeg per provider die je wilt gebruiken de volgende variabelen toe als **Secret / Encrypted** (niet als gewone tekstvariable):
   - `OPENAI_API_KEY` — sleutel van OpenAI Platform
   - `ANTHROPIC_API_KEY` — sleutel van Anthropic Console
   - `MANUS_API_KEY` — sleutel van Manus API

   Sla op en deploy de Worker opnieuw. Ontbrekende providersleutels schakelen alleen die provider uit; de andere providers blijven beschikbaar. Alle drie toevoegen maakt alle drie opties bruikbaar.

5. Meld je aan op de website met een bevestigd e-mailadres. Open de AI-chatknop en kies OpenAI, Claude of Manus. De website laat zien welke providerkeys door de Worker zijn ingesteld.

## Wat de chatbot wel en niet kan

OpenAI en Claude kunnen bij passende vragen hun ingebouwde webzoekfunctie gebruiken. Manus start een privé-agenttaak en controleert de voortgang; Manus werkt asynchroon en kan daardoor langer wachten dan een gewone chatrespons. De integratie keurt geen externe acties goed en past niets aan in accounts of de website.

Bij elk verzoek kan de tekst van het **huidige zichtbare dashboardpaneel** naar de gekozen provider worden gestuurd. De paneeltekst is begrensd om onnodig veel gegevens te vermijden. De portefeuille- en accountpanelen worden uitgesloten. De chatgeschiedenis blijft alleen tijdelijk in het geheugen van de geopende pagina; Investor Tool slaat die niet zelf op. OpenAI, Anthropic en Manus ontvangen wel de tekst die nodig is om het verzoek te beantwoorden en hanteren hun eigen voorwaarden en gegevensretentie. Deel daarom geen wachtwoorden, tokens of andere vertrouwelijke gegevens.

Het quotum is maximaal 20 verzoeken per account per voortschrijdende 24 uur. Het is bedoeld als misbruikrem, niet als financiële bestedingsgarantie: meerdere geverifieerde accounts kunnen meerdere quota hebben. Antwoorden kunnen fouten bevatten, data kan vertraagd zijn en de chatbot is geen beleggingsadvies.

## Bronnen voor de API-koppeling

De Worker gebruikt de officiële [OpenAI Responses API](https://platform.openai.com/docs/api-reference/responses/create.md) met het modeloverzicht en de [webzoektool](https://developers.openai.com/api/docs/guides/tools-web-search). Voor Claude gebruikt hij de [Messages API](https://docs.anthropic.com/en/api/messages), [webzoektool](https://docs.anthropic.com/en/docs/agents-and-tools/tool-use/web-search-tool) en [modelcatalogus](https://docs.anthropic.com/en/docs/about-claude/models/overview). Manus gebruikt de officiële [task.create](https://open.manus.ai/docs/v2/task.create)- en [task.listMessages](https://open.manus.ai/docs/v2/task.listMessages)-routes en volgt de [task lifecycle](https://open.manus.ai/docs/v2/task-lifecycle).

## Probleem oplossen

- **"Could not check the chat limit"**: voer `ai-chat-setup.sql` uit in het juiste Supabase-project en controleer of je met een bevestigd account bent ingelogd.
- **Een provider is niet beschikbaar**: controleer de exacte Secret-naam in Cloudflare, sla de sleutel als Secret op en deploy opnieuw.
- **"Session expired"**: meld je op de website af en weer aan.
- **De bestaande openbare data laadt niet**: controleer of de bestaande Worker volledig vervangen is door het meegeleverde gecombineerde bestand en dat de Worker is gedeployed.
