const fs = require('fs');
const path = require('path');

const wp = JSON.parse(fs.readFileSync('/shared/wp_creds.json', 'utf8'));
const wpAuthString = 'Basic ' + Buffer.from(wp.user + ':' + wp.password).toString('base64');
console.log('New WP Auth:', wpAuthString);

const dir = '/tmp/workflow_import';
const files = fs.readdirSync(dir).filter(f => f.endsWith('.json'));

for (const f of files) {
    const fp = path.join(dir, f);
    let raw = fs.readFileSync(fp, 'utf8');
    
    // Replace hardcoded wpAuth in Code nodes
    let patched = raw.replace(/const wpAuth = 'Basic [A-Za-z0-9+\/=]+';/g, `const wpAuth = '${wpAuthString}';`);
    
    // Replace inline Authorization header values
    patched = patched.replace(/"value": "Basic [A-Za-z0-9+\/=]+"/, `"value": "${wpAuthString}"`);
    
    if (raw !== patched) {
        console.log('  -> Patched WP Auth in', f);
    }
    
    fs.writeFileSync('/tmp/' + f, patched);
    console.log('  -> Ready:', f);
}

console.log('All workflows patched!');
