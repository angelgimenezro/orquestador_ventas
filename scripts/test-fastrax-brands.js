// Test what Fastrax returns for brands (op 92)
const https = require('https');
const querystring = require('querystring');

const postData = querystring.stringify({
    cod: process.env.FASTRAX_USER || '56137',
    pas: process.env.FASTRAX_PASS || '#,@BZ6*k<qB&GUeH.trWS)zE4=+dzM',
    ope: '92',
    dat: '2000-01-01 00:00:00',
    sku: ''
});

const url = new URL(process.env.FASTRAX_API_URL || 'https://sisfx247.fastrax.com.py:60253/MarketPlace/estatus.php');

const options = {
    hostname: url.hostname,
    port: url.port,
    path: url.pathname,
    method: 'POST',
    headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        'Content-Length': Buffer.byteLength(postData)
    },
    rejectUnauthorized: false
};

const req = https.request(options, (res) => {
    let data = '';
    res.on('data', (chunk) => data += chunk);
    res.on('end', () => {
        try {
            const parsed = JSON.parse(data);
            if (Array.isArray(parsed)) {
                console.log('Total items:', parsed.length);
                console.log('First 3 items:', JSON.stringify(parsed.slice(0, 3), null, 2));
            } else {
                console.log('Response type:', typeof parsed);
                console.log('Response:', JSON.stringify(parsed).substring(0, 500));
            }
        } catch (e) {
            console.log('Raw response (first 500 chars):', data.substring(0, 500));
        }
    });
});

req.on('error', (e) => console.error('Request error:', e.message));
req.write(postData);
req.end();
