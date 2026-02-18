# Fastrax API Quick Reference

## API Endpoint
- **Production**: `https://sisfxapi.fastrax.com.py:60253/MarketPlace/production.php`
- **Method**: POST
- **Format**: JSON response, URL-encoded parameters
- **SSL**: Required (status 61 if not used)

## Authentication
All requests require:
- `cod`: 56137 (your client code)
- `pas`: #,@BZ6*k<qB&GUeH.trWS)zE4=+dzM (your password)
- `ope`: Operation number (see below)

## Available Operations

| Operation | Name | Description | Key Parameters |
|-----------|------|-------------|----------------|
| **1** | Product Query | List available products | `sku`, `blo`, `mar`, `cat`, `gru` |
| **2** | Product Details | Detailed product info | `sku` (comma-separated) |
| **3** | Product Image | Get product image | `sku`, `img` (image number) |
| **4** | Paginated Products | Products by page | `tam` (page size), `pag` (page number) |
| **10** | API Version | Get API version | None |
| **11** | Stock & Price Query | Get stock and prices for sale | `sku`, `mar`, `cat`, `gru` |
| **12** | Create Order | Send order to Fastrax | `ped`, `sku`, `gra`, `qtd`, `pgt` |
| **13** | Query Order | Get order status | `ped` or `pdc` |
| **15** | Invoice Order | Confirm/invoice order | `ped` or `pdc` |
| **16** | Cancel Order | Delete unfulfilled order | `ped` or `pdc` |
| **22** | Change Detection | Detect data/stock changes | `ord`, `odi` |
| **31** | Pending Orders | List unfulfilled orders | None |
| **91** | Categories | Get product categories | `dat`, `sku` |
| **92** | Brands | Get product brands | `dat`, `sku` |
| **93** | Groups | Get product groups | `dat`, `sku` |
| **94** | Images Base64 | Get images in base64 | `dat`, `sku` |
| **98** | Stock/Price/Active | Get stock, prices, active status | `nom` (include name) |
| **99** | Modified Products | Products changed since date | `dat`, `mod` |

## Common Response Fields

### Status Header (all operations)
```json
{
  "data_sol": "2016-12-15 08:00:00",  // Request timestamp
  "data_ret": "2016-12-15 08:00:01",  // Response timestamp
  "estatus": 0,                        // Status code (0 = OK)
  "cestatus": "Ok",                    // Status description
  "element": 10                        // Number of elements returned
}
```

### Status Codes
| Code | Meaning | Action |
|------|---------|--------|
| **0** | OK | Success |
| **1** | Wrong user code | Check `cod` parameter |
| **2** | Wrong password | Check `pas` parameter |
| **3** | Operation not recognized | Check `ope` parameter |
| **4** | Communication error | Retry request |
| **5** | IP not whitelisted | Contact vendor to whitelist IP |
| **6** | Excess repeated requests | Implement rate limiting |
| **7** | User unavailable | Wait and retry |
| **8** | User blocked | Contact vendor |
| **9** | Operation blocked | Contact vendor |
| **40** | Invalid parameters | Check request parameters |
| **50** | System maintenance | Wait and retry later |
| **51** | SQL server error | Report to vendor |
| **61** | SSL required | Use HTTPS |
| **70** | Order already exists | Use different order ID |
| **71** | Order creation error | Check stock availability |
| **72** | Order not found | Verify order ID |
| **73** | Insufficient stock | Product unavailable |
| **80** | Order already invoiced | Cannot modify |
| **99** | Undetermined error | Check logs, contact vendor |

## Product Data Structure

### Operation 2 (Product Details) Response
```json
{
  "sku": "12345",           // Product SKU
  "sta": 0,                 // Status (0=OK, 1=No stock, 2=Blocked, 9=Not found)
  "sal": 150,               // Stock quantity
  "blo": 0,                 // Blocked (0=No, 1=Yes)
  "nom": "Product Name",    // Product name (URL-encoded)
  "img": 3,                 // Number of images
  "pre": 125000.00,         // Regular price (Guaraníes)
  "prm": 99900.00,          // Promotional price (Guaraníes)
  "des": "Description...",  // Detailed description (URL-encoded)
  "bre": "Brief desc...",   // Brief description (URL-encoded)
  "ufa": "http://...",      // Manufacturer URL
  "uvi": "http://...",      // Video URL
  "car": "Color: Red; Size: M;", // Characteristics
  "alt": 10.5,              // Height (cm)
  "lgr": 20.3,              // Length (cm)
  "pfd": 15.2,              // Depth (cm)
  "pes": 0.5,               // Weight (kg)
  "cat": 123,               // Category ID
  "caw": "123,456",         // Web category IDs (comma-separated)
  "mar": 45,                // Brand ID
  "grd": [                  // Product variations
    ["Size", "M", "Color", "Red", 50],
    ["Size", "L", "Color", "Blue", 100]
  ],
  "slj": [                  // Stock by location
    {"1": 100},             // Location 1 (Ciudad del Este): 100 units
    {"3": 50}               // Location 3 (Asunción): 50 units
  ]
}
```

### Product Variations (`grd` field)
Format: `[[name1, value1, name2, value2, stock], ...]`

Example:
```json
[
  ["Talla", "39", "Color", "Negro", 25],
  ["Talla", "40", "Color", "Blanco", 30],
  ["Talla", "41", "Color", "Rojo", 15]
]
```

## Order Management

### Creating an Order (Operation 12)
```javascript
{
  "cod": "56137",
  "pas": "your_password",
  "ope": "12",
  "ped": "WC-12345",           // Your order ID (optional)
  "sku": "111,222,333",        // SKUs (comma-separated)
  "gra": "39|,M|Red,",         // Variations (pipe-separated, comma for items)
  "qtd": "1,2,3",              // Quantities (comma-separated)
  "pgt": "1"                   // Payment type (1=Card, 2=Boleta, 3=Other)
}
```

Response:
```json
{
  "ped": 12345,                // Fastrax order ID
  "emi": "2016-12-15 08:00:00", // Order timestamp
  "ite": 3,                    // Total items
  "val": 450000.00             // Order value
}
```

### Order Status Values (Operation 13)
| Status | Description |
|--------|-------------|
| 0 | Emitido (Issued) |
| 1 | Borrado (Deleted) |
| 2 | Pagado (Paid) |
| 3 | Separando (Picking) |
| 4 | Separado (Picked) |
| 5 | Expedido (Shipped) |
| 6 | Entregado (Delivered) |
| 7 | En RMA (In RMA) |
| 8 | Devuelto (Returned) |

## Stock & Price Monitoring

### Operation 98 (Stock/Price/Active)
Returns current stock, price, and active status for all products:
```json
{
  "sku": "12345",
  "sal": 150,              // Current stock
  "pre": 125000.00,        // Current price
  "atv": 1,                // Active (0=Inactive, 1=Active)
  "slj": [{"1":100}, {"3":50}], // Stock by location
  "promo": 1,              // Promotion active (0=No, 1=Yes)
  "precopromo": 99900.00   // Promotional price
}
```

### Operation 99 (Modified Products)
Detect products changed since a specific date:
```javascript
{
  "cod": "56137",
  "pas": "your_password",
  "ope": "99",
  "dat": "2024-01-01 00:00:00",  // Check changes after this date
  "mod": "A"                      // P=Products, I=Images, A=Both
}
```

Response:
```json
{
  "sku": "12345",
  "sta": 1,                // 1=Data changed, 2=Images changed, 3=Both
  "dpd": "2024-01-10 15:30:00",  // Data modification timestamp
  "dig": "2024-01-09 10:20:00"   // Image modification timestamp
}
```

## Image Handling

### Operation 3 (Direct Image URL)
- Can use HTTP (no SSL) for faster loading
- Returns raw image data
- Use: `https://sisfxapi.fastrax.com.py:60253/MarketPlace/production.php?cod=56137&pas=xxx&ope=3&sku=12345&img=1`

### Operation 94 (Base64 Images)
- Returns images as base64-encoded strings
- Ready for direct HTML embedding
- Useful for batch processing

## Best Practices

### 1. Error Handling
```javascript
if (response.estatus !== 0) {
  switch(response.estatus) {
    case 5:
      console.error("IP not whitelisted - contact vendor");
      break;
    case 6:
      console.warn("Rate limited - slow down requests");
      await sleep(5000);
      break;
    case 73:
      console.error("Insufficient stock for SKU");
      break;
    default:
      console.error(`API Error ${response.estatus}: ${response.cestatus}`);
  }
}
```

### 2. Rate Limiting
- Implement delays between requests (500ms minimum)
- Use operation 22 or 99 for incremental syncs instead of full catalog queries
- Cache product data locally

### 3. Stock Validation
- Always check stock with operation 11 before creating orders
- Handle `sta=1` (no stock) gracefully
- Monitor stock levels regularly (operation 98)

### 4. URL Encoding
- All text fields (`nom`, `des`, `bre`, etc.) are URL-encoded
- Decode before displaying: `decodeURIComponent(product.nom)`

### 5. Multi-location Stock
- Sum stock from all locations: `total = slj[0]["1"] + slj[1]["3"]`
- Or use specific location based on customer address

## Integration Workflow

### Initial Setup
1. **Test connectivity**: Operation 10 (version check)
2. **Sync categories**: Operation 91
3. **Sync brands**: Operation 92
4. **Sync groups**: Operation 93
5. **Import products**: Operation 4 (paginated)
6. **Get details**: Operation 2 for each product
7. **Download images**: Operation 3 or 94

### Regular Sync (Every 30 minutes)
1. **Check changes**: Operation 99 with last sync timestamp
2. **Update stock/prices**: Operation 98 for changed products
3. **Update WooCommerce**: Push changes to store

### Order Flow
1. **Customer places order** in WooCommerce
2. **Validate stock**: Operation 11
3. **Create order**: Operation 12
4. **Store Fastrax order ID** in WooCommerce meta
5. **Payment confirmed**: Operation 15 (invoice order)
6. **Monitor status**: Operation 13 (hourly)
7. **Update WooCommerce** when shipped/delivered

## Security Notes

- **Never expose credentials** in client-side code
- **IP whitelisting**: Only one IP allowed per account
- **SSL required**: All production requests must use HTTPS
- **Password security**: Contains special characters, ensure proper escaping
