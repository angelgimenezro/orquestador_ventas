// Full brands sync - runs directly from n8n container
const https = require('https');
const http = require('http');
const querystring = require('querystring');

async function httpReq(opts) {
    return new Promise((resolve, reject) => {
        const isHttps = opts.url.startsWith('https');
        const mod = isHttps ? https : http;
        const url = new URL(opts.url);
        const reqOpts = {
            hostname: url.hostname,
            port: url.port || (isHttps ? 443 : 80),
            path: url.pathname + url.search,
            method: opts.method || 'GET',
            headers: opts.headers || {},
            rejectUnauthorized: false
        };
        const req = mod.request(reqOpts, (res) => {
            let data = '';
            res.on('data', chunk => data += chunk);
            res.on('end', () => {
                try { resolve(JSON.parse(data)); } catch(e) { resolve(data); }
            });
        });
        req.on('error', reject);
        if (opts.body) req.write(typeof opts.body === 'string' ? opts.body : JSON.stringify(opts.body));
        req.end();
    });
}

function decodeText(text) {
    if (!text) return '';
    let clean = String(text).split('+').join(' ');
    try { clean = decodeURIComponent(clean); } catch (e) {}
    return clean.replace(/[\u2580-\u259F▀■█]/g, ' ').replace(/\s+/g, ' ').trim();
}

(async () => {
    // 1. Get Fastrax brands
    const postData = querystring.stringify({
        cod: process.env.FASTRAX_USER,
        pas: process.env.FASTRAX_PASS,
        ope: '92',
        dat: '2000-01-01 00:00:00',
        sku: ''
    });
    const fastraxResp = await httpReq({
        method: 'POST',
        url: process.env.FASTRAX_API_URL,
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
        body: postData
    });

    // Parse brands
    const fastraxBrands = {};
    const items = Array.isArray(fastraxResp) ? fastraxResp : [fastraxResp];
    console.log('Fastrax raw items:', items.length);

    for (let i = 0; i < items.length; i++) {
        const item = items[i];
        if (item.sku && item.nom) {
            const name = decodeText(item.nom);
            if (name) {
                const slug = name.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/[^a-z0-9]+/g, '-').replace(/^-+|-+$/g, '');
                fastraxBrands[slug] = { name, fastrax_id: item.sku };
            }
        }
    }
    console.log('Parsed brands:', Object.keys(fastraxBrands).length);

    // 2. Get existing WooCommerce brands
    const wpCreds = require('/shared/wp_creds.json');
    const wpAuth = 'Basic ' + Buffer.from(wpCreds.user + ':' + wpCreds.password).toString('base64');
    const domain = 'http://wp_webserver';

    const existingBrands = {};
    let page = 1;
    while (true) {
        let data;
        try {
            data = await httpReq({ method: 'GET', url: `${domain}/wp-json/wp/v2/pwb-brand?per_page=100&page=${page}&context=edit`, headers: { 'Authorization': wpAuth } });
        } catch(e) { break; }
        if (!Array.isArray(data) || data.length === 0) break;
        for (const b of data) { existingBrands[b.slug] = b; }
        if (data.length < 100) break;
        page++;
    }
    console.log('Existing WooCommerce brands:', Object.keys(existingBrands).length);

    // 3. Compute brands to create
    const toCreate = [];
    for (const [slug, fb] of Object.entries(fastraxBrands)) {
        if (!existingBrands[slug]) {
            toCreate.push({ name: fb.name, slug, description: `<!-- fx:${fb.fastrax_id} -->` });
        }
    }
    console.log('Brands to create:', toCreate.length);

    if (toCreate.length === 0) {
        console.log('All brands up to date!');
        return;
    }

    // 4. Create missing brands in parallel batches of 10
    let created = 0;
    let failed = 0;
    const BATCH = 10;
    for (let i = 0; i < toCreate.length; i += BATCH) {
        const batch = toCreate.slice(i, i + BATCH);
        const results = await Promise.allSettled(batch.map(async (brand) => {
            const result = await httpReq({
                method: 'POST',
                url: `${domain}/wp-json/wp/v2/pwb-brand`,
                headers: { 'Authorization': wpAuth, 'Content-Type': 'application/json' },
                body: JSON.stringify({ name: brand.name, slug: brand.slug, description: brand.description })
            });
            if (result.id) {
                created++;
                return brand.name;
            } else {
                failed++;
                return null;
            }
        }));
        const batchNames = results.filter(r => r.status === 'fulfilled' && r.value).map(r => r.value);
        if (batchNames.length > 0) console.log(`  Batch ${Math.floor(i/BATCH)+1}: Created ${batchNames.join(', ')}`);
    }

    console.log(`\nDone! Created: ${created}, Failed: ${failed}, Total: ${Object.keys(fastraxBrands).length}`);
})();
