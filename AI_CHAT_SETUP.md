# AI-chat instellen voor Investor Tool

De AI-chat kan Cloudflare Workers AI gebruiken via een Cloudflare-binding, zonder aparte AI-provider-API-sleutel. OpenAI, Claude en Manus blijven optioneel beschikbaar via hun eigen Worker Secrets. Deel sleutels niet in chat, HTML of GitHub.

## Cloudflare Workers AI instellen

1. Open Cloudflare **Workers & Pages → de Investor Tool Worker → Settings → Bindings → Add binding → Workers AI**. Stel de variabelenaam exact in op **`AI`** en sla op. Deze binding maakt `env.AI` beschikbaar in de Worker. Zie [Cloudflare Workers AI-bindings](https://developers.cloudflare.com/workers-ai/configuration/bindings/).
2. Open **Edit code**, vervang de Worker-code door [`worker.js`](./worker.js) en klik **Deploy**. De bestaande SEC/FRED/koersen/crypto-proxy, Supabase-login, 20-verzoekenlimiet en OpenAI/Claude/Manus-routes blijven behouden.
3. Vernieuw de Investor Tool-site, meld je aan met een bevestigd e-mailadres en open **AI-chat**. Kies **Cloudflare AI · GPT-OSS 20B**. De provider wordt pas actief zodra de `AI`-binding werkt.

Cloudflare Workers AI biedt een dagelijkse gratis allowance van **10.000 Neurons per Cloudflare-account**. Neurons zijn rekeneenheden, geen vast aantal berichten; verbruik hangt af van model en verzoeklengte. De allowance wordt dagelijks om 00:00 UTC vernieuwd. Op Workers Free mislukken verdere AI-verzoeken nadat de allowance op is; op Workers Paid kost gebruik boven de allowance volgens Cloudflare **$0,011 per 1.000 Neurons**. Houd het Cloudflare-account op het gratis Workers-plan als je geen extra Workers AI-kosten wilt. Zie [Cloudflare-prijzen](https://developers.cloudflare.com/workers-ai/platform/pricing/).

De Cloudflare-keuze gebruikt model `@cf/openai/gpt-oss-20b`. Deze variant kan de vraag en eventueel de zichtbare dashboardsectie beantwoorden, maar heeft in deze integratie **geen live webzoekfunctie en geen broncitaten**. Voor actuele feiten moet het antwoord dus extern worden gecontroleerd. De Worker stuurt geen portefeuille- of accountpaneel mee.

## Optionele betaalde providers

OpenAI, Anthropic/Claude en Manus vereisen elk hun eigen API-sleutel en kunnen apart worden afgerekend. ChatGPT Plus/Pro of een Claude-abonnement is geen API-sleutel. Als je die providers wilt gebruiken, voeg ze toe in Cloudflare **Settings → Variables and Secrets** als **Secret / Encrypted**:

- `OPENAI_API_KEY`
- `ANTHROPIC_API_KEY`
- `MANUS_API_KEY`

Deploy de Worker opnieuw nadat Secrets zijn toegevoegd. Sleutels ontbreken? Alleen de bijbehorende provider blijft uitgeschakeld; Cloudflare AI kan zelfstandig werken zodra de binding bestaat.

## Wat de chat verstuurt en opslaat

De AI-chat gebruikt de bestaande Supabase-login en quota-RPC. Maximaal **20 verzoeken per account per voortschrijdende 24 uur** is een aparte applicatielimiet; de Cloudflare Neurons-allowance is een tweede, gedeelde accountlimiet. Chatgeschiedenis blijft in het browsergeheugen en wordt niet door Investor Tool in Supabase opgeslagen. Bij een verzoek kan de tekst van het huidige zichtbare dashboardpaneel worden meegestuurd; portefeuille- en accountpanelen worden uitgesloten. Deel geen wachtwoorden of vertrouwelijke informatie.

OpenAI en Claude kunnen in deze Worker hun webzoekfunctie gebruiken; Manus kan een agentonderzoek uitvoeren. Cloudflare Workers AI gebruikt voor deze implementatie alleen de meegestuurde vraag en dashboardcontext. Geen van de providers geeft beleggingsadvies.

## Supabase-quota instellen

Als dit nog niet is gedaan: open het Supabase-project dat in `index.html` staat, ga naar **SQL Editor → New query**, plak [`ai-chat-setup.sql`](./ai-chat-setup.sql) en klik **Run**. Dit maakt een afgeschermde, atomisch bijgewerkte teller aan. Er worden geen vragen of antwoorden opgeslagen.

## Probleem oplossen

- **Cloudflare AI is niet beschikbaar in de keuzelijst**: controleer dat de Worker een Workers AI-binding met de variabelenaam exact `AI` heeft en na het opslaan opnieuw is gedeployed.
- **Dagquotum bereikt**: wacht tot de dagelijkse reset om 00:00 UTC. Op een gratis Workers-plan worden verdere AI-verzoeken geweigerd in plaats van extra gebruik te factureren.
- **“Could not check the chat limit”**: controleer of `ai-chat-setup.sql` in het juiste Supabase-project is uitgevoerd en meld je aan met een bevestigd account.
- **Een andere provider is niet beschikbaar**: controleer de Secret-naam en deploy de Worker opnieuw.
- **De bestaande openbare data laadt niet**: controleer of de gecombineerde `worker.js` volledig is vervangen en gedeployed.

## API-bronnen

Cloudflare [Workers AI-bindings](https://developers.cloudflare.com/workers-ai/configuration/bindings/) en het [GPT-OSS 20B-model](https://developers.cloudflare.com/workers-ai/models/gpt-oss-20b/). Voor de optionele providers: OpenAI [Responses API](https://platform.openai.com/docs/api-reference/responses/create.md) en [webzoektool](https://developers.openai.com/api/docs/guides/tools-web-search), Anthropic [Messages API](https://docs.anthropic.com/en/api/messages) en [webzoektool](https://docs.anthropic.com/en/docs/agents-and-tools/tool-use/web-search-tool), Manus [task.create](https://open.manus.ai/docs/v2/task.create) en [task.listMessages](https://open.manus.ai/docs/v2/task.listMessages).
