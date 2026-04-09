/**
 * One-time script to fix URL-encoded product descriptions in the WordPress database.
 * 
 * Connects directly to MariaDB and:
 *  1. URL-decodes post_excerpt (short description)  
 *  2. URL-decodes post_content (full description)
 *  3. Strips inline color/background styles from HTML so dark theme works
 * 
 * Run: node scripts/fix-product-descriptions.js
 */

const { execSync } = require('child_process');

const DB_CONTAINER = 'wp_db';
const DB_USER = 'root';
const DB_PASS = 'Duba!DbRoot_2026**';
const DB_NAME = 'wordpress';

function dbQuery(sql) {
    // Escape the SQL for shell
    const escaped = sql.replace(/"/g, '\\"');
    const cmd = `docker exec ${DB_CONTAINER} mariadb -u ${DB_USER} -p"${DB_PASS}" ${DB_NAME} -N -e "${escaped}"`;
    try {
        return execSync(cmd, { encoding: 'utf8', maxBuffer: 10 * 1024 * 1024 });
    } catch (e) {
        console.error('DB error:', e.stderr || e.message);
        return '';
    }
}

function dbExec(sql) {
    const escaped = sql.replace(/"/g, '\\"').replace(/`/g, '\\`');
    const cmd = `docker exec ${DB_CONTAINER} mariadb -u ${DB_USER} -p"${DB_PASS}" ${DB_NAME} -e "${escaped}"`;
    try {
        execSync(cmd, { encoding: 'utf8', maxBuffer: 10 * 1024 * 1024 });
        return true;
    } catch (e) {
        console.error('DB exec error:', e.stderr || e.message);
        return false;
    }
}

function urlDecode(text) {
    if (!text) return '';
    try {
        // Replace + with space first (form-encoded), then decode URI components
        let clean = text.split('+').join(' ');
        clean = decodeURIComponent(clean);
        return clean;
    } catch (e) {
        // If decodeURIComponent fails, do manual replacements
        let clean = text;
        clean = clean.replace(/%26nbsp;/g, '&nbsp;');
        clean = clean.replace(/%26amp;/g, '&amp;');
        clean = clean.replace(/%26/g, '&');
        clean = clean.replace(/%3C/g, '<');
        clean = clean.replace(/%3E/g, '>');
        clean = clean.replace(/%22/g, '"');
        clean = clean.replace(/%23/g, '#');
        clean = clean.replace(/%28/g, '(');
        clean = clean.replace(/%29/g, ')');
        clean = clean.replace(/%2C/g, ',');
        clean = clean.replace(/%2F/g, '/');
        clean = clean.replace(/%3A/g, ':');
        clean = clean.replace(/%3B/g, ';');
        clean = clean.replace(/%3D/g, '=');
        clean = clean.replace(/%21/g, '!');
        clean = clean.replace(/%2A/g, '*');
        try { clean = decodeURIComponent(clean); } catch (e2) { }
        return clean;
    }
}

function stripInlineColors(html) {
    if (!html) return '';
    // Remove inline color and background-color from style attributes
    let clean = html;
    // Remove color:#000 and similar color declarations within style=""
    clean = clean.replace(/color\s*:\s*[^;}"']+[;]?/gi, '');
    // Remove background-color declarations
    clean = clean.replace(/background-color\s*:\s*[^;}"']+[;]?/gi, '');
    // Remove background (solid) declarations but keep background-image
    clean = clean.replace(/background\s*:\s*(?!.*(?:url|image|gradient))[^;}"']+[;]?/gi, '');
    // Remove font-family overrides (let theme control it)
    clean = clean.replace(/font-family\s*:\s*[^;}"']+[;]?/gi, '');
    // Clean up empty style attributes: style=""  or style=" "
    clean = clean.replace(/\s*style\s*=\s*"[;\s]*"/gi, '');
    return clean;
}

async function main() {
    console.log('=== Fix Product Descriptions ===\n');

    // Get all products with URL-encoded content
    const rows = dbQuery(
        "SELECT ID, post_excerpt, post_content FROM wp_posts WHERE post_type='product' AND post_status='publish' AND (post_excerpt LIKE '%%\\%%' OR post_content LIKE '%%\\%%')"
    );

    if (!rows.trim()) {
        console.log('No products found with URL-encoded content.');
        return;
    }

    // Parse tab-separated output
    const lines = rows.trim().split('\n');
    console.log(`Found ${lines.length} products to fix.\n`);

    let fixed = 0;
    let errors = 0;

    for (const line of lines) {
        // Split by tab - first field is ID
        const tabIdx1 = line.indexOf('\t');
        if (tabIdx1 === -1) continue;
        const tabIdx2 = line.indexOf('\t', tabIdx1 + 1);
        
        const id = line.substring(0, tabIdx1).trim();
        const excerpt = tabIdx2 !== -1 ? line.substring(tabIdx1 + 1, tabIdx2) : line.substring(tabIdx1 + 1);
        const content = tabIdx2 !== -1 ? line.substring(tabIdx2 + 1) : '';

        console.log(`Processing product ID ${id}...`);

        // URL-decode and strip inline colors
        let cleanExcerpt = urlDecode(excerpt);
        cleanExcerpt = stripInlineColors(cleanExcerpt);

        let cleanContent = urlDecode(content);
        cleanContent = stripInlineColors(cleanContent);

        // Escape for SQL
        const sqlExcerpt = cleanExcerpt.replace(/\\/g, '\\\\').replace(/'/g, "\\'");
        const sqlContent = cleanContent.replace(/\\/g, '\\\\').replace(/'/g, "\\'");

        const updateSQL = `UPDATE wp_posts SET post_excerpt='${sqlExcerpt}', post_content='${sqlContent}' WHERE ID=${id}`;

        if (dbExec(updateSQL)) {
            fixed++;
            console.log(`  ✓ Fixed product ${id}`);
        } else {
            errors++;
            console.log(`  ✗ Error fixing product ${id}`);
        }
    }

    console.log(`\n=== Done ===`);
    console.log(`Fixed: ${fixed}, Errors: ${errors}`);
}

main();
