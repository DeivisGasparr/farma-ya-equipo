'use strict';

function getStoreProductImage(image, assetPrefix = '') {
    if (typeof image !== 'string') return '';
    if (/^\/api\/products\/photos\/[a-f0-9-]{36}\.(?:jpg|png)$/.test(image)) {
        return new URL(image, API_CONFIG.BASE_URL).href;
    }
    if (!/^\/[a-zA-Z0-9_-][a-zA-Z0-9_.-]*\.(?:avif|gif|jpg|jpeg|png|webp)$/i.test(image)) return '';
    return assetPrefix + 'assets/images' + image;
}
