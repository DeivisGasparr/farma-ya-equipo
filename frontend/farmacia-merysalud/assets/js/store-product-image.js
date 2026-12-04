'use strict';

function getStoreProductImage(image) {
    if (typeof image !== 'string' || !/^\/[a-zA-Z0-9_-][a-zA-Z0-9_.-]*\.(?:avif|gif|jpg|jpeg|png|webp)$/i.test(image)) return '';
    return 'assets/images' + image;
}
