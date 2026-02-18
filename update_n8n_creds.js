const fs = require('fs');
const pathToRead = '/tmp/creds_raw.json';
const pathToWrite = '/tmp/updated_creds.json';

try {
    const creds = JSON.parse(fs.readFileSync(pathToRead, 'utf8'));
    let found = false;

    // Keys will be injected via environment variables or direct replacement
    const newKey = process.env.NEW_KEY;
    const newSecret = process.env.NEW_SECRET;

    if (!newKey || !newSecret) {
        console.error('NEW_KEY and NEW_SECRET env vars must be set');
        process.exit(1);
    }

    // Find credential. ID matching or Type matching.
    const targetId = 'BSuKNsSfw2uCTXIK'; // ID observed in previous export

    creds.forEach(c => {
        if (c.id === targetId) {
            console.log(`Found credential ${c.name} (${c.id}). Updating.`);
            c.data.consumerKey = newKey;
            c.data.consumerSecret = newSecret;
            found = true;
        }
    });

    if (!found) {
        console.log('Credential not found by ID. Searching by type wooCommerceApi...');
        creds.forEach(c => {
            if (c.type === 'wooCommerceApi') {
                console.log(`Found credential ${c.name} (${c.id}) by type. Updating.`);
                c.data.consumerKey = newKey;
                c.data.consumerSecret = newSecret;
                found = true;
            }
        });
    }

    if (found) {
        fs.writeFileSync(pathToWrite, JSON.stringify(creds));
        console.log('Successfully wrote updated credentials.');
    } else {
        console.error('No WooCommerce credential found to update.');
        process.exit(1);
    }
} catch (e) {
    console.error(e);
    process.exit(1);
}
