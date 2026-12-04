'use strict';

function getStoreProductImage(image, assetPrefix = '') {
    if (typeof image !== 'string') return '';
    if (/^\/api\/products\/photos\/[a-f0-9-]{36}\.(?:jpg|png)$/.test(image)) {
        return new URL(image, API_CONFIG.BASE_URL).href;
    }
    if (!/^\/[a-zA-Z0-9_-][a-zA-Z0-9_.-]*\.(?:avif|gif|jpg|jpeg|png|webp)$/i.test(image)) return '';
    return assetPrefix + 'assets/images' + image;
}

const productArtwork = (() => {
    const shapes = {
        bottle: '<path d="M-17-34H17V-19L24-10V30Q24 36 18 36H-18Q-24 36-24 30V-10L-17-19Z" fill="#fff"/><path d="M-20-34V-42H20V-34M-23 0H23M-23 20H23"/><path d="M0 4V16M-6 10H6"/>',
        tube: '<path d="M-24-34H24L15 21H-15Z" fill="#fff"/><path d="M-27-34H27M-13 21V35H13V21M-18-9H18"/><path d="M0-4V10M-7 3H7"/>',
        blister: '<rect x="-33" y="-35" width="66" height="70" rx="9" fill="#fff"/><circle cx="-15" cy="-15" r="8"/><circle cx="15" cy="-15" r="8"/><circle cx="-15" cy="15" r="8"/><circle cx="15" cy="15" r="8"/>',
        box: '<path d="M-32-19 0-37 32-19V19L0 37-32 19Z" fill="#fff"/><path d="M-32-19 0 0 32-19M0 0V37M-16-28 16-9"/>'
    };
    const escapeText = value => value.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');

    return function illustration(product, compact = false) {
        const name = String(product?.name ?? product?.nombre ?? 'Producto').trim().replace(/\s+/g, ' ');
        const format = (product?.presentacion || name).toLowerCase().normalize('NFD').replace(/\p{Diacritic}/gu, '');
        const shape = /\b(tubo|crema|unguento)\b/.test(format) ? shapes.tube
            : /\b(frasco|jarabe|gotas|solucion|suspension|spray)\b/.test(format) ? shapes.bottle
                : /\b(comprimidos?|capsulas?|tabletas?|blister)\b/.test(format) ? shapes.blister : shapes.box;
        const background = shape === shapes.bottle ? '#e9f2f7' : shape === shapes.tube ? '#f4ece8' : '#edf4ee';
        const stroke = shape === shapes.bottle ? '#345c70' : shape === shapes.tube ? '#81564c' : '#24574a';
        const width = compact ? 104 : 360;
        const height = compact ? 104 : 230;
        const y = compact ? 52 : 76;
        const displayName = escapeText(name.length > 36 ? name.slice(0, 35).trimEnd() + '…' : name);
        const svg = `<svg xmlns="http://www.w3.org/2000/svg" width="${width}" height="${height}" viewBox="0 0 ${width} ${height}">
            <rect width="${width}" height="${height}" fill="${background}"/>
            <circle cx="${width / 2}" cy="${y}" r="${compact ? 43 : 56}" fill="#fff" opacity=".6"/>
            <g transform="translate(${width / 2} ${y})" fill="none" stroke="${stroke}" stroke-width="3" stroke-linecap="round" stroke-linejoin="round">${shape}</g>
            ${compact ? '' : `<g text-anchor="middle" font-family="system-ui, sans-serif" fill="${stroke}">
            <text x="180" y="167" font-size="16" font-weight="700">${displayName}</text>
            <text x="180" y="191" font-size="13">Imagen de referencia</text>
            </g>`}
        </svg>`;
        return 'data:image/svg+xml,' + encodeURIComponent(svg);
    };
})();
