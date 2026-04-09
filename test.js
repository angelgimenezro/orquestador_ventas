const https = require('https');
const qs = require('querystring');
const url = new URL(process.env.FASTRAX_API_URL || 'https://sisfx247.fastrax.com.py:60253/MarketPlace/estatus.php');
const data = qs.stringify({
    cod: process.env.FASTRAX_USER || 'ANGEL',
    pas: process.env.FASTRAX_PASS || 'dudua8882',
    ope: '91',
    dat: '2000-01-01 00:00:00'
});

const options = {
    hostname: url.hostname,
    port: url.port,
    path: url.pathname,
    method: 'POST',
    rejectUnauthorized: false, // matches allowUnauthorizedCerts
    headers: {
        'Content-Type': 'application/x-www-form-urlencoded',
        'Content-Length': data.length
    }
};

const req = https.request(options, res => {
    let raw = '';
    res.on('data', chunk => raw += chunk);
    res.on('end', () => {
        console.log('Status:', res.statusCode);
        console.log('Response excerpt:', raw.substring(0, 500));
    });
});
req.write(data);
req.end();
