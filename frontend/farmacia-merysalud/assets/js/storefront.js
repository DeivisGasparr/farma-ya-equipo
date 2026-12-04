
'use strict';

(() => {
    const page = document.body.dataset.storePage;
    const catalogGrid = document.getElementById('productsContainer');
    const featuredGrid = document.getElementById('featuredProducts');
    const status = document.getElementById('storeStatus');
    const price = new Intl.NumberFormat('es-PE', { style: 'currency', currency: 'PEN' });
    const hasConfirmedPrice = product => product.price > 0;
    const isAvailable = product => hasConfirmedPrice(product) && product.stock > 0;
    const azithromycinPhoto = ['AZITROMICINA 500 MG', 'Caja x 15 tabletas', '/foto-prod-txt-094.jpg'];
    // These photos show the same medicine and dosage form in a different package size.
    const relatedProductPhotos = new Map([
        ['PROD-TXT-004', ['ACICLOVIR 200 MG', 'Caja x 35 tabletas', '/img_13.png']],
        ['PROD-TXT-019', ['ALERLIV 5 MG', 'Caja x 10 tabletas', '/img_42.png']],
        ['PROD-TXT-040', azithromycinPhoto],
        ['PROD-TXT-050', ['AMOXICILINA 500 MG', 'Caja x 500 Cápsulas', '/img_69.png']],
        ['PROD-TXT-052', ['AMPICILINA 1 G', 'Caja x 100 Frascos', '/img_80.png']],
        ['PROD-TXT-068', azithromycinPhoto]
    ]);

    function comparePrice(a, b, direction) {
        const unpricedLast = Number(hasConfirmedPrice(b)) - Number(hasConfirmedPrice(a));
        return unpricedLast || direction * (a.price - b.price);
    }
    const announcements = document.createElement('div');
    announcements.className = 'store-announcement';
    announcements.setAttribute('role', 'status');
    document.body.append(announcements);
    let announcementTimer;

    function icon(name) {
        const svg = document.createElementNS('http://www.w3.org/2000/svg', 'svg');
        const use = document.createElementNS(svg.namespaceURI, 'use');
        svg.classList.add('store-icon');
        svg.setAttribute('aria-hidden', 'true');
        use.setAttribute('href', `assets/images/store-icons.svg#${name}`);
        svg.append(use);
        return svg;
    }

    function addText(parent, tag, className, text) {
        const element = document.createElement(tag);
        element.className = className;
        element.textContent = text;
        parent.append(element);
        return element;
    }

    function announce(message) {
        clearTimeout(announcementTimer);
        announcements.textContent = message;
        announcementTimer = setTimeout(() => { announcements.textContent = ''; }, 3800);
    }

    async function addToCart(product, button, label) {
        if (button.getAttribute('aria-disabled') === 'true') return;

        button.setAttribute('aria-disabled', 'true');
        button.setAttribute('aria-busy', 'true');
        label.textContent = 'Agregando…';

        try {
            const added = await dataStore.addToCarrito(product.id);
            if (!added) {
                announce('No pudimos agregar el producto. Intenta de nuevo.');
                return;
            }
            await App.updateCartBadge();
            announce(`${product.name} se agregó al carrito.`);
        } catch {
            announce('No pudimos actualizar el carrito. Ábrelo para revisar tu compra.');
        } finally {
            button.removeAttribute('aria-disabled');
            button.removeAttribute('aria-busy');
            label.textContent = 'Agregar';
        }
    }


    function productCard(product) {
        const card = document.createElement('article');
        card.className = 'card store-product';
        const imageFrame = document.createElement('figure');
        imageFrame.className = 'frame store-product-image';
        const exactPhoto = getStoreProductImage(product.imageUrl);
        const reference = relatedProductPhotos.get(product.sku);
        const referencePhoto = !exactPhoto && reference &&
            product.name === reference[0] && product.presentacion === reference[1]
                ? getStoreProductImage(reference[2]) : '';
        const image = exactPhoto || referencePhoto;
        const img = document.createElement('img');
        img.alt = '';
        img.loading = 'lazy';
        img.decoding = 'async';
        imageFrame.append(img);
        const caption = referencePhoto
            ? addText(imageFrame, 'figcaption', 'store-related-photo-caption', 'Foto de otra presentación')
            : null;
        function showArtwork() {
            caption?.remove();
            img.alt = 'Imagen de referencia';
            img.src = productArtwork(product);
            imageFrame.classList.add('store-product-reference');
        }
        if (image) {
            img.addEventListener('error', showArtwork, { once: true });
            img.src = image;
        } else showArtwork();
        card.append(imageFrame);

        const info = document.createElement('div');
        info.className = 'store-product-info';
        if (product.categoria) addText(info, 'p', 'store-product-category', product.categoria);
        addText(info, page === 'catalog' ? 'h2' : 'h3', 'store-product-title', product.name);
        if (product.presentacion) addText(info, 'p', 'store-product-description', product.presentacion);
        const priced = hasConfirmedPrice(product);
        const priceLabel = priced ? price.format(product.price) : 'Precio por confirmar';
        addText(info, 'p', priced ? 'store-product-price' : 'store-product-price store-product-price-pending', priceLabel);

        const available = isAvailable(product);
        const button = document.createElement('button');
        button.type = 'button';
        button.className = 'store-button';
        button.disabled = !available;
        if (available) {
            button.append(icon('plus'));
            button.setAttribute('aria-label', `Agregar ${product.name} al carrito`);
        }
        const label = addText(button, 'span', '', available ? 'Agregar' : (priced ? 'Agotado' : 'No disponible para compra'));
        button.addEventListener('click', () => addToCart(product, button, label));
        info.append(button);
        card.append(info);
        return card;
    }

    function renderFeatured(products) {
        const departments = ['Vitaminas', 'Dermatología', 'Primeros Auxilios', 'Suplementos'];
        const available = products.filter(isAvailable);
        const pictured = available.filter(product => getStoreProductImage(product.imageUrl));
        const selections = departments.map(category => pictured.find(product => product.categoria === category)).filter(Boolean);
        const featured = [...new Set([...selections, ...pictured, ...available, ...products])].slice(0, 4);
        if (featured.length === 0) {
            status.textContent = 'Por el momento no hay productos disponibles.';
            return;
        }

        featuredGrid.replaceChildren(...featured.map(productCard));
        status.hidden = true;
    }

    const normalize = (value = '') => value.toLocaleLowerCase('es').normalize('NFD').replace(/\p{Diacritic}/gu, '');

    function categoryLink(name) {
        const link = document.createElement('a');
        link.href = 'productos.html?' + new URLSearchParams({ categoria: name });
        link.textContent = name;
        link.dataset.category = name;
        return link;
    }

    function renderCategoryNavigation(categories, shortcutsToShow) {
        const toggle = document.querySelector('.store-category-toggle');
        const shortcuts = document.getElementById('storeCategoryShortcuts');
        const menu = document.getElementById('storeCategoryMenu');
        const list = document.getElementById('storeCategoryLinks');
        shortcuts.replaceChildren(...shortcutsToShow.map(categoryLink));
        shortcuts.hidden = !shortcutsToShow.length;
        toggle.hidden = !categories.length;
        list.replaceChildren(...categories.map(name => {
            const entry = document.createElement('li');
            entry.append(categoryLink(name));
            return entry;
        }));

        function setOpen(open) {
            toggle.setAttribute('aria-expanded', String(open));
            menu.hidden = !open;
        }

        toggle.addEventListener('click', () => setOpen(menu.hidden));
        toggle.closest('nav').addEventListener('keydown', event => {
            if (event.key === 'Escape' && !menu.hidden) {
                setOpen(false);
                toggle.focus();
            }
        });
    }

    function renderHomeCategories(categories) {
        const list = document.querySelector('.store-categories');
        const templates = new Map([...list.children].map(item => [item.querySelector('a').textContent.trim(), item]));
        const preferred = [...templates.keys()].filter(name => categories.includes(name));
        const names = [...new Set([...preferred, ...categories])].slice(0, templates.size);
        list.replaceChildren(...names.map(name => {
            if (templates.has(name)) return templates.get(name);
            const item = document.createElement('li');
            const link = categoryLink(name);
            const symbol = document.createElement('span');
            symbol.className = 'store-category-icon tone-mint';
            symbol.append(icon('package'));
            link.prepend(symbol);
            item.append(link);
            return item;
        }));
        list.closest('.store-section').hidden = !names.length;
    }

    function setupCatalog(products, categories) {
        const form = document.getElementById('catalogFilters');
        const search = document.getElementById('searchFilter');
        const category = document.getElementById('categoryFilter');
        const minPrice = document.getElementById('minPrice');
        const maxPrice = document.getElementById('maxPrice');
        const stock = document.getElementById('inStockOnly');
        const sort = document.getElementById('sortBy');
        const count = document.getElementById('resultsCount');
        const empty = document.getElementById('noResults');
        category.append(...categories.map(name => new Option(name, name)));

        const params = new URLSearchParams(location.search);
        search.value = params.get('search') ?? '';
        document.getElementById('storeSearch').value = search.value;
        const initialCategory = params.get('categoria');
        if (categories.includes(initialCategory)) category.value = initialCategory;

        const sorting = {
            name: (a, b) => a.name.localeCompare(b.name, 'es'),
            'price-asc': (a, b) => comparePrice(a, b, 1),
            'price-desc': (a, b) => comparePrice(a, b, -1),
            stock: (a, b) => b.stock - a.stock
        };

        function update() {
            document.querySelector('.store-nav-all').setAttribute('aria-current', category.value ? 'false' : 'page');
            for (const link of document.querySelectorAll('.store-nav [data-category]')) {
                if (link.dataset.category === category.value) link.setAttribute('aria-current', 'page');
                else link.removeAttribute('aria-current');
            }
            const term = normalize(search.value.trim());
            const hasPriceRange = minPrice.value !== '' || maxPrice.value !== '';
            const min = minPrice.value === '' ? 0 : minPrice.valueAsNumber;
            const max = maxPrice.value === '' ? Infinity : maxPrice.valueAsNumber;
            const results = products.filter(product => {
                const matchesSearch = !term || [product.name, product.presentacion, product.principioActivo, product.sku]
                    .some(value => normalize(value ?? '').includes(term));
                const matchesPrice = !hasPriceRange ||
                    (hasConfirmedPrice(product) && product.price >= min && product.price <= max);
                return matchesSearch &&
                    (!category.value || product.categoria === category.value) &&
                    matchesPrice &&
                    (!stock.checked || isAvailable(product));
            }).sort(sorting[sort.value]);

            count.textContent = `${results.length} ${results.length === 1 ? 'producto' : 'productos'}`;
            empty.hidden = results.length > 0;
            catalogGrid.replaceChildren(...results.map(productCard));
        }

        form.addEventListener('submit', event => {
            event.preventDefault();
            update();
        });
        form.addEventListener('change', event => {
            if (event.target !== search) update();
        });
        sort.addEventListener('change', update);
        form.addEventListener('reset', () => {
            sort.value = 'name';
            document.getElementById('storeSearch').value = '';
            requestAnimationFrame(update);
        });
        update();
    }

    async function load() {
        if (catalogGrid && matchMedia('(max-width: 48rem)').matches) {
            document.querySelector('.store-filters').open = false;
        }

        let products;
        let shortcuts;
        try {
            const [response, navigation] = await Promise.all([
                ProductAPI.getAllProducts(),
                ProductAPI.getNavigationCategories().catch(() => null)
            ]);
            products = response.filter(product => product?.id && product.name && Number.isFinite(product.price));
            shortcuts = navigation;
        } catch {
            if (catalogGrid) document.getElementById('resultsCount').textContent = 'Catálogo no disponible';
            status.hidden = false;
            status.textContent = 'No pudimos cargar los productos. Recarga la página para volver a intentarlo.';
            return;
        }

        const productCategories = [...new Set(products.map(product => product.categoria).filter(Boolean))];
        const defaults = ['Analgésicos', 'Vitaminas', 'Dermatología', 'Primeros Auxilios'];
        const visibleShortcuts = shortcuts ?? defaults.filter(name => productCategories.includes(name));
        const categories = [...new Set([...productCategories, ...visibleShortcuts])]
            .sort((a, b) => a.localeCompare(b, 'es'));
        renderCategoryNavigation(categories, visibleShortcuts);
        if (catalogGrid) setupCatalog(products, categories);
        else {
            renderHomeCategories(productCategories.sort((a, b) => a.localeCompare(b, 'es')));
            renderFeatured(products);
        }
    }

    if (catalogGrid || featuredGrid) load();
})();
