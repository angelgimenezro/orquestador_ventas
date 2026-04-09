// Simulate what the n8n Code node does for brands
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

(async () => {
    // 1. Get Fastrax brands
    const postData = querystring.stringify({
        cod: process.env.FASTRAX_USER,
        pas: process.env.FASTRAX_PASS,
        ope: '92',
        dat: '2000-01-01 00:00:00',
        sku: ''
    });

    const fastraxUrl = process.env.FASTRAX_API_URL;
    const fastraxResp = await httpReq({
        method: 'POST',
        url: fastraxUrl,
        headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
        body: postData
    });

    console.log('Fastrax returned', Array.isArray(fastraxResp) ? fastraxResp.length : 'non-array', 'items');

    // Parse brands (skip first metadata item)
    function decodeText(text) {
        if (!text) return '';
        let clean = String(text).split('+').join(' ');
        try { clean = decodeURIComponent(clean); } catch (e) {}
        return clean.replace(/[\u2580-\u259F▀■█]/g, ' ').replace(/\s+/g, ' ').trim();
    }

    const fastraxBrands = {};
    if (Array.isArray(fastraxResp)) {
        for (let i = 1; i < fastraxResp.length; i++) {
            const item = fastraxResp[i];
            if (item.sku) {
                const name = decodeText(item.nom || '');
                if (name) {
                    const slug = name.toLowerCase().normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/[^a-z0-9]+/g, '-').replace(/^-+|-+$/g, '');
                    fastraxBrands[slug] = { name, fastrax_id: item.sku };
                }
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
        const url = `${domain}/wp-json/wp/v2/pwb-brand?per_page=100&page=${page}&_fields=id,slug,description&context=edit`;
        let data;
        try {
            data = await httpReq({ method: 'GET', url, headers: { 'Authorization': wpAuth } });
        } catch(e) { break; }
        if (!Array.isArray(data) || data.length === 0) break;
        for (const b of data) { existingBrands[b.slug] = b; }
        if (data.length < 100) break;
        page++;
    }
    console.log('Existing WooCommerce brands:', Object.keys(existingBrands).length);

    // 3. Compute missing brands
    const toCreate = [];
    for (const [slug, fb] of Object.entries(fastraxBrands)) {
        const targetDesc = `<!-- fx:${fb.fastrax_id} -->`;
        if (!existingBrands[slug]) {
            toCreate.push({ name: fb.name, slug, description: targetDesc });
        }
    }
    console.log('Brands to create:', toCreate.length);

    // 4. Create ALL missing brands
    let created = 0;
    const BATCH = 10;
    for (let i = 0; i < toCreate.length; i += BATCH) {
        const batch = toCreate.slice(i, i + BATCH);
        await Promise.all(batch.map(async (brand) => {
        try {
            const result = await httpReq({
                method: 'POST',
                url: `${domain}/wp-json/wp/v2/pwb-brand`,
                headers: { 'Authorization': wpAuth, 'Content-Type': 'application/json' },
                body: JSON.stringify({ name: brand.name, slug: brand.slug, description: brand.description })
            });
            if (result.id) {
                console.log(`  Created: ${brand.name} (ID: ${result.id})`);
                created++;
            } else {
                console.log(`  Failed ${brand.name}:`, JSON.stringify(result).substring(0, 200));
            }
        } catch (e) {
            console.log(`  Error ${brand.name}: ${e.message}`);
        }
    }
    console.log(`Test: Created ${created}/${testBatch.length} brands`);
})();
