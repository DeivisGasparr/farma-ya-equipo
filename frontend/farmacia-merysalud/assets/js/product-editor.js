
'use strict';

const productEditor = (() => {
    const get = id => document.getElementById(id);
    const modal = get('productModal');
    const form = get('productForm');
    const fields = [...form.querySelectorAll('.editor-fields input, .editor-fields select, .editor-fields textarea, #productImage')];
    const category = get('productCategory');
    const photo = get('productImage');
    const upload = get('productPhotoFile');
    const uploadStatus = get('editorUploadStatus');
    const preview = get('editorImagePreview');
    const fallback = get('editorImageFallback');
    const fallbackLabel = fallback.querySelector('span');
    const gallery = get('editorGallery');
    const browse = get('editorBrowseImages');
    const search = get('editorImageSearch');
    const grid = get('editorGalleryGrid');
    const previous = get('editorImagesPrevious');
    const next = get('editorImagesNext');
    const count = get('editorImagesCount');
    const remove = get('editorRemoveImage');
    const price = new Intl.NumberFormat('es-PE', { style: 'currency', currency: 'PEN' });
    const fileNames = Array.from({ length: 120 }, (_, index) => '/img_' + (index + 1) + '.png');
    const perPage = 8;

    let originalValues = [];
    let matches = fileNames;
    let ownersByPhoto = new Map();
    let galleryPage = 0;
    let opener;
    let imageTimer;
    let previewUrl = '';

    const normalize = value => value.toLocaleLowerCase('es').normalize('NFD').replace(/\p{Diacritic}/gu, '');
    const readValues = () => fields.map(field => field.value);

    function setCategories(products, selected = '', savedCategories = []) {
        const choices = new Set([...savedCategories, ...products.map(product => product.categoria), selected].filter(Boolean));
        const options = [...choices].sort((a, b) => a.localeCompare(b, 'es')).map(label => new Option(label, label));
        category.replaceChildren(new Option('Seleccionar categoría', ''), ...options);
        category.value = selected ?? '';
    }

    function showPhotoFallback(message) {
        preview.hidden = true;
        fallback.hidden = false;
        fallbackLabel.textContent = message;
    }

    function renderPhoto() {
        const source = previewUrl || getStoreProductImage(photo.value.trim(), '../');
        remove.disabled = !photo.value.trim() && !upload.files.length;
        if (!source) {
            preview.removeAttribute('src');
            showPhotoFallback(photo.value.trim() ? 'Foto no disponible' : 'Sin foto');
            return;
        }

        if (preview.getAttribute('src') !== source) {
            showPhotoFallback('Cargando foto…');
            preview.src = source;
        }
    }

    function showUploadStatus(message, error = false) {
        uploadStatus.textContent = message;
        uploadStatus.hidden = !message;
        uploadStatus.dataset.error = String(error);
        upload.setCustomValidity(error ? message : '');
    }

    function releasePreview() {
        if (previewUrl) URL.revokeObjectURL(previewUrl);
        previewUrl = '';
    }

    function clearUpload() {
        releasePreview();
        upload.value = '';
        showUploadStatus('');
    }

    function buildPayload(product) {
        const file = upload.files[0];
        if (!file) return product;
        const payload = new FormData();
        payload.append('product', new Blob([JSON.stringify(product)], { type: 'application/json' }));
        payload.append('photo', file);
        return payload;
    }

    function renderDetails() {
        const name = get('productName').value.trim();
        const presentation = get('productPresentation').value.trim();
        const amount = get('productPrice').valueAsNumber;
        const stock = get('productStock').valueAsNumber;
        const active = get('productStatus').value === 'true';

        get('editorPreviewName').textContent = name || 'Nombre del producto';
        get('editorPreviewCategory').textContent = category.value;
        get('editorPreviewCategory').hidden = !category.value;
        get('editorPreviewPresentation').textContent = presentation;
        get('editorPreviewPresentation').hidden = !presentation;
        get('editorPreviewPrice').textContent = amount > 0 ? price.format(amount) : 'Precio por confirmar';
        get('editorPreviewStock').textContent = Number.isNaN(stock) ? 'Stock sin indicar' : stock === 1 ? '1 unidad' : stock + ' unidades';
        const state = get('editorPreviewState');
        state.dataset.state = active ? 'active' : 'inactive';
        state.textContent = active ? 'Activo' : 'Inactivo';
        get('editorDirty').hidden = !upload.files.length && readValues().every((value, index) => value === originalValues[index]);
    }

    function renderGallery() {
        const start = galleryPage * perPage;
        const files = matches.slice(start, start + perPage);
        grid.replaceChildren(...files.map(path => {
            const button = document.createElement('button');
            const fileName = path.slice(1);
            const owners = ownersByPhoto.get(path);
            button.type = 'button';
            button.className = 'editor-thumbnail';
            button.dataset.path = path;
            button.setAttribute('aria-pressed', String(!upload.files.length && photo.value.trim() === path));
            if (owners) {
                button.title = owners;
                button.setAttribute('aria-label', fileName + ' · ' + owners);
            }
            const image = document.createElement('img');
            image.src = '../assets/images' + path;
            image.alt = '';
            image.loading = 'lazy';
            button.append(image, fileName);
            return button;
        }));
        count.textContent = matches.length
            ? (start + 1) + '–' + (start + files.length) + ' de ' + matches.length
            : 'Sin coincidencias';
        previous.disabled = galleryPage === 0;
        next.disabled = start + perPage >= matches.length;
    }

    function toggleGallery(open) {
        gallery.hidden = !open;
        browse.setAttribute('aria-expanded', String(open));
        if (open) {
            renderGallery();
            search.focus();
        }
    }

    function choosePhoto(path) {
        clearUpload();
        photo.value = path;
        clearTimeout(imageTimer);
        renderPhoto();
        renderDetails();
    }

    function prepare(products, trigger) {
        opener = trigger;
        clearUpload();
        ownersByPhoto = new Map();
        for (const product of products) {
            if (product.imageUrl && !ownersByPhoto.has(product.imageUrl)) {
                ownersByPhoto.set(product.imageUrl, product.name);
            }
        }
        search.value = '';
        matches = fileNames;
        const selectedIndex = matches.indexOf(photo.value.trim());
        galleryPage = selectedIndex < 0 ? 0 : Math.floor(selectedIndex / perPage);
        originalValues = readValues();
        clearTimeout(imageTimer);
        toggleGallery(false);
        renderPhoto();
        renderDetails();
    }

    preview.addEventListener('load', () => {
        preview.hidden = false;
        fallback.hidden = true;
    });
    preview.addEventListener('error', () => {
        showPhotoFallback('Foto no disponible');
        if (previewUrl) showUploadStatus('No se pudo abrir la foto. Selecciona un JPG o PNG válido.', true);
    });

    upload.addEventListener('change', () => {
        clearTimeout(imageTimer);
        releasePreview();
        const file = upload.files[0];
        if (!file) {
            showUploadStatus('');
        } else if (!/\.(?:jpe?g|png)$/i.test(file.name) || !file.size) {
            showUploadStatus('Selecciona un archivo JPG o PNG válido.', true);
        } else if (file.size > 5 * 1024 * 1024) {
            showUploadStatus('La foto no puede superar 5 MB.', true);
        } else {
            previewUrl = URL.createObjectURL(file);
            showUploadStatus('La foto se subirá al guardar el producto.');
            toggleGallery(false);
        }
        renderPhoto();
        renderDetails();
    });

    form.addEventListener('input', event => {
        if (!fields.includes(event.target)) return;
        if (event.target === photo) {
            clearUpload();
            clearTimeout(imageTimer);
            imageTimer = setTimeout(renderPhoto, 170);
        }
        renderDetails();
    });

    browse.addEventListener('click', () => toggleGallery(gallery.hidden));
    search.addEventListener('input', () => {
        const term = normalize(search.value.trim());
        matches = fileNames.filter(path => normalize(path + ' ' + (ownersByPhoto.get(path) ?? '')).includes(term));
        galleryPage = 0;
        renderGallery();
    });
    search.addEventListener('keydown', event => {
        if (event.key === 'Enter') event.preventDefault();
        if (event.key === 'Escape' && !gallery.hidden) {
            event.stopPropagation();
            toggleGallery(false);
            browse.focus();
        }
    });
    previous.addEventListener('click', () => { galleryPage--; renderGallery(); });
    next.addEventListener('click', () => { galleryPage++; renderGallery(); });
    grid.addEventListener('click', event => {
        const choice = event.target.closest('[data-path]');
        if (!choice) return;
        choosePhoto(choice.dataset.path);
        toggleGallery(false);
        browse.focus();
    });
    remove.addEventListener('click', () => {
        choosePhoto('');
        photo.focus();
        if (!gallery.hidden) renderGallery();
    });

    modal.addEventListener('hide.bs.modal', event => {
        if (form.getAttribute('aria-busy') === 'true') event.preventDefault();
    });
    modal.addEventListener('shown.bs.modal', () => {
        const target = matchMedia('(max-width: 700px)').matches ? get('modalTitle') : get('productName');
        target.focus({ preventScroll: true });
    });
    modal.addEventListener('hidden.bs.modal', () => {
        clearTimeout(imageTimer);
        clearUpload();
        (opener?.isConnected ? opener : get('searchProduct')).focus();
    });

    return { prepare, setCategories, buildPayload };
})();
