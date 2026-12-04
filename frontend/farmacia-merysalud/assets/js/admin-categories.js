'use strict';

(() => {
    const get = id => document.getElementById(id);
    let user;
    try {
        user = JSON.parse(localStorage.getItem('usuarioActual'));
    } catch {
        user = null;
    }
    if (!localStorage.getItem('accessToken') || user?.rol !== 'ADMIN') {
        location.replace('./index.html');
        return;
    }
    get('adminName').textContent = user.nombre || user.username || 'Mi perfil';
    get('logoutBtn').addEventListener('click', () => App.confirmAction('¿Deseas cerrar sesión?', () => {
        dataStore.logout();
        sessionStorage.removeItem('adminUser');
        location.href = './index.html';
    }));

    const table = get('categoriesTable');
    const search = get('categorySearch');
    const feedback = get('categoryFeedback');
    const retry = get('retryCategories');
    const form = get('categoryForm');
    const dialog = get('categoryModal');
    const modal = new bootstrap.Modal(dialog);
    const nameInput = get('categoryName');
    const replacement = get('categoryReplacement');
    const save = get('saveCategory');
    const formError = get('categoryError');
    const actions = {
        create: { title: 'Nueva categoría', label: 'Crear categoría', success: 'Categoría creada.' },
        rename: { title: 'Editar categoría', label: 'Guardar nombre', success: 'Categoría actualizada.' },
        delete: { title: 'Eliminar categoría', label: 'Confirmar eliminación', success: 'Categoría eliminada.' }
    };

    let categories = [];
    let productCounts = new Map();
    let activeAction;
    let opener;

    const categoryKey = name => name.toLocaleLowerCase('es').normalize('NFD').replace(/\p{Diacritic}/gu, '');
    const countFor = name => productCounts.get(categoryKey(name)) ?? 0;

    function element(tag, text, className) {
        const node = document.createElement(tag);
        node.textContent = text;
        if (className) node.className = className;
        return node;
    }

    function messageRow(message) {
        const row = document.createElement('tr');
        const cell = element('td', message, 'text-muted');
        cell.colSpan = 3;
        row.append(cell);
        table.replaceChildren(row);
    }

    function renderCategories() {
        const term = categoryKey(search.value.trim());
        const visible = categories.filter(name => categoryKey(name).includes(term));
        get('categoryResultCount').textContent = visible.length === 1 ? '1 categoría' : visible.length + ' categorías';
        if (!visible.length) {
            messageRow(term ? 'No hay categorías que coincidan con la búsqueda.' : 'Todavía no hay categorías.');
            return;
        }
        table.replaceChildren(...visible.map(name => {
            const row = document.createElement('tr');
            const buttons = element('div', '', 'admin-category-actions');
            const edit = element('button', 'Editar', 'dash-button');
            const remove = element('button', 'Eliminar', 'dash-button admin-delete-category');
            edit.type = remove.type = 'button';
            edit.setAttribute('aria-label', 'Editar ' + name);
            remove.setAttribute('aria-label', 'Eliminar ' + name);
            edit.addEventListener('click', () => openCategory('rename', name, edit));
            remove.addEventListener('click', () => openCategory('delete', name, remove));
            buttons.append(edit, remove);
            const actionsCell = document.createElement('td');
            actionsCell.append(buttons);
            row.append(element('td', name), element('td', countFor(name)), actionsCell);
            return row;
        }));
    }

    async function loadCategories(success = '') {
        retry.hidden = true;
        try {
            const [names, products] = await Promise.all([ProductAPI.getCategories(), ProductAPI.getAllProducts()]);
            categories = names.sort((a, b) => a.localeCompare(b, 'es'));
            productCounts = new Map();
            for (const product of products) {
                if (!product.categoria) continue;
                const key = categoryKey(product.categoria);
                productCounts.set(key, (productCounts.get(key) ?? 0) + 1);
            }
            renderCategories();
            feedback.textContent = success;
            feedback.hidden = !success;
        } catch {
            if (!categories.length) messageRow('Categorías no disponibles.');
            feedback.textContent = [success, 'No se pudo cargar la lista de categorías.'].filter(Boolean).join(' ');
            feedback.hidden = retry.hidden = false;
        }
    }

    function openCategory(mode, name, trigger) {
        activeAction = { mode, name };
        opener = trigger;
        const deleting = mode === 'delete';
        const assigned = deleting ? countFor(name) : 0;
        const nameFields = get('categoryNameFields');
        const deleteFields = get('categoryDeleteFields');
        get('categoryModalTitle').textContent = actions[mode].title;
        save.textContent = actions[mode].label;
        save.classList.toggle('dash-button-primary', !deleting);
        save.classList.toggle('admin-delete-category', deleting);
        nameFields.hidden = nameFields.disabled = deleting;
        deleteFields.hidden = deleteFields.disabled = !deleting;
        nameInput.value = name;
        formError.hidden = true;

        get('categoryReplacementField').hidden = !assigned;
        replacement.required = Boolean(assigned);
        replacement.replaceChildren(new Option('Seleccionar otra categoría', ''),
            ...categories.filter(candidate => categoryKey(candidate) !== categoryKey(name))
                .map(candidate => new Option(candidate, candidate)));
        get('categoryDeleteDetails').textContent = assigned
            ? `«${name}» tiene ${assigned === 1 ? '1 producto' : assigned + ' productos'}. Elige la categoría de destino.`
            : `¿Eliminar la categoría «${name}»?`;
        modal.show();
    }

    dialog.addEventListener('shown.bs.modal', () => {
        if (activeAction.mode !== 'delete') {
            nameInput.focus();
            if (activeAction.mode === 'rename') nameInput.select();
        } else {
            (replacement.required ? replacement : form.querySelector('[data-bs-dismiss="modal"]')).focus();
        }
    });
    dialog.addEventListener('hide.bs.modal', event => {
        if (form.getAttribute('aria-busy') === 'true') event.preventDefault();
    });
    dialog.addEventListener('hidden.bs.modal', () => (opener?.isConnected ? opener : search).focus());
    form.addEventListener('submit', async event => {
        event.preventDefault();
        if (form.getAttribute('aria-busy') === 'true') return;
        const { mode, name } = activeAction;
        const newName = nameInput.value.trim();
        formError.hidden = true;
        if (mode !== 'delete' && !newName) {
            formError.textContent = 'Ingresa el nombre de la categoría.';
            formError.hidden = false;
            nameInput.focus();
            return;
        }
        form.setAttribute('aria-busy', 'true');
        save.disabled = true;
        try {
            if (mode === 'create') await ProductAPI.createCategory(newName);
            else if (mode === 'rename') await ProductAPI.renameCategory(name, newName);
            else await ProductAPI.deleteCategory(name, replacement.value);
            await loadCategories(actions[mode].success);
            form.removeAttribute('aria-busy');
            modal.hide();
        } catch (error) {
            formError.textContent = error.message;
            formError.hidden = false;
        } finally {
            form.removeAttribute('aria-busy');
            save.disabled = false;
        }
    });

    get('newCategory').addEventListener('click', event => openCategory('create', '', event.currentTarget));
    search.addEventListener('input', renderCategories);
    retry.addEventListener('click', () => loadCategories());

    const navigationTrigger = get('configureStoreNav');
    const navigationDialog = get('storeNavModal');
    const navigationModal = new bootstrap.Modal(navigationDialog);
    const navigationForm = get('storeNavForm');
    const options = get('storeNavOptions');
    const choices = get('storeNavChoices');
    const orderFields = get('storeNavOrderFields');
    const orderList = get('storeNavOrder');
    const orderEmpty = get('storeNavOrderEmpty');
    const orderFeedback = get('storeNavOrderFeedback');
    const navigationStatus = get('storeNavStatus');
    const saveNavigation = get('saveStoreNav');
    const navigationBody = navigationDialog.querySelector('.modal-body');
    let selection = [];
    let drag = null;
    let scrollFrame = 0;

    function renderNavigationOrder(movedName = '', moveBy = 0) {
        let focus;
        orderEmpty.hidden = Boolean(selection.length);
        orderList.replaceChildren(...selection.map((name, index) => {
            const item = document.createElement('li');
            const row = element('div', '', 'admin-nav-order-row');
            const actions = element('div', '', 'admin-nav-order-actions');
            const grip = element('span', '', 'admin-nav-order-grip');
            grip.setAttribute('aria-hidden', 'true');
            grip.title = 'Arrastrar ' + name;
            const up = orderButton('Subir', name, index, -1);
            const down = orderButton('Bajar', name, index, 1);
            actions.append(up, down);
            row.append(grip, element('span', name, 'admin-nav-order-name'), actions);
            item.append(row);
            if (name === movedName) {
                const preferred = moveBy < 0 ? up : down;
                focus = preferred.disabled ? (moveBy < 0 ? down : up) : preferred;
            }
            return item;
        }));
        focus?.focus();
    }

    function orderButton(label, name, index, moveBy) {
        const button = element('button', label, 'dash-button dash-button-small');
        const target = index + moveBy;
        button.type = 'button';
        button.setAttribute('aria-label', label + ' ' + name);
        button.disabled = target < 0 || target >= selection.length;
        button.addEventListener('click', () => {
            if (drag) return;
            [selection[index], selection[target]] = [selection[target], selection[index]];
            renderNavigationOrder(name, moveBy);
            orderFeedback.textContent = `${name}, posición ${target + 1} de ${selection.length}.`;
        });
        return button;
    }

    function moveDraggedRow(pointerY) {
        const next = [...orderList.children].find(item => {
            if (item === drag.item) return false;
            const bounds = item.getBoundingClientRect();
            return pointerY < bounds.top + bounds.height / 2;
        }) ?? null;
        if (drag.item.nextElementSibling !== next) orderList.insertBefore(drag.item, next);
    }

    function scrollWhileDragging() {
        const bounds = navigationBody.getBoundingClientRect();
        const edge = 34;
        const distanceTop = drag.pointerY - bounds.top;
        const distanceBottom = bounds.bottom - drag.pointerY;
        const step = distanceTop < edge ? -Math.min(14, (edge - distanceTop) / 3)
            : distanceBottom < edge ? Math.min(14, (edge - distanceBottom) / 3) : 0;
        const previous = navigationBody.scrollTop;
        navigationBody.scrollTop += step;
        if (navigationBody.scrollTop !== previous) moveDraggedRow(drag.pointerY);
        scrollFrame = requestAnimationFrame(scrollWhileDragging);
    }

    function finishDrag(commit) {
        if (!drag) return;
        const { item, from, pointerId, moved } = drag;
        drag = null;
        cancelAnimationFrame(scrollFrame);
        if (orderList.hasPointerCapture(pointerId)) orderList.releasePointerCapture(pointerId);
        if (!moved) return;
        const to = [...orderList.children].indexOf(item);
        if (commit && to !== from) {
            const [name] = selection.splice(from, 1);
            selection.splice(to, 0, name);
            orderFeedback.textContent = `${name}, posición ${to + 1} de ${selection.length}.`;
        }
        renderNavigationOrder();
    }

    orderList.addEventListener('pointerdown', event => {
        const grip = event.target.closest('.admin-nav-order-grip');
        if (!grip || !event.isPrimary || event.button !== 0 || drag || selection.length < 2 || orderFields.disabled) return;
        const item = grip.closest('li');
        drag = {
            item, from: [...orderList.children].indexOf(item), pointerId: event.pointerId,
            startY: event.clientY, pointerY: event.clientY, moved: false
        };
        event.preventDefault();
        orderList.setPointerCapture(event.pointerId);
    });
    orderList.addEventListener('pointermove', event => {
        if (event.pointerId !== drag?.pointerId) return;
        drag.pointerY = event.clientY;
        if (!drag.moved) {
            if (Math.abs(drag.pointerY - drag.startY) < 5) return;
            drag.moved = true;
            drag.item.classList.add('admin-nav-dragging');
            scrollFrame = requestAnimationFrame(scrollWhileDragging);
        }
        moveDraggedRow(drag.pointerY);
    });
    orderList.addEventListener('pointerup', event => {
        if (event.pointerId === drag?.pointerId) finishDrag(true);
    });
    for (const type of ['pointercancel', 'lostpointercapture']) {
        orderList.addEventListener(type, event => {
            if (event.pointerId === drag?.pointerId) finishDrag(false);
        });
    }
    document.addEventListener('keydown', event => {
        if (event.key === 'Escape' && drag) {
            event.stopImmediatePropagation();
            finishDrag(false);
        }
    }, { capture: true });

    navigationTrigger.addEventListener('click', async () => {
        navigationTrigger.disabled = true;
        try {
            const [names, visible] = await Promise.all([
                ProductAPI.getCategories(),
                ProductAPI.getNavigationCategories()
            ]);
            selection = [...visible];
            orderFeedback.textContent = '';
            choices.replaceChildren(...names.sort((a, b) => a.localeCompare(b, 'es')).map(name => {
                const label = element('label', '', 'admin-nav-choice');
                const checkbox = document.createElement('input');
                checkbox.type = 'checkbox';
                checkbox.value = name;
                checkbox.checked = selection.includes(name);
                label.append(checkbox, document.createTextNode(name));
                return label;
            }));
            renderNavigationOrder();
            navigationStatus.textContent = names.length ? '' : 'Todavía no hay categorías para mostrar.';
            saveNavigation.disabled = !names.length;
            navigationModal.show();
        } catch (error) {
            feedback.textContent = 'No se pudo cargar la barra de la tienda. Intenta de nuevo.';
            feedback.hidden = false;
        } finally {
            navigationTrigger.disabled = false;
        }
    });
    options.addEventListener('change', event => {
        finishDrag(false);
        const checkbox = event.target;
        if (checkbox.checked) selection.push(checkbox.value);
        else selection = selection.filter(name => name !== checkbox.value);
        renderNavigationOrder();
    });
    navigationDialog.addEventListener('shown.bs.modal', () => {
        (orderList.querySelector('button:enabled') || options.querySelector('input')
            || navigationDialog.querySelector('[data-bs-dismiss]')).focus();
    });
    navigationDialog.addEventListener('hide.bs.modal', event => {
        finishDrag(false);
        if (navigationForm.getAttribute('aria-busy') === 'true') event.preventDefault();
    });
    navigationDialog.addEventListener('hidden.bs.modal', () => navigationTrigger.focus());
    navigationForm.addEventListener('submit', async event => {
        event.preventDefault();
        if (saveNavigation.disabled || drag) return;
        navigationForm.setAttribute('aria-busy', 'true');
        saveNavigation.disabled = options.disabled = orderFields.disabled = true;
        navigationStatus.textContent = '';
        try {
            await ProductAPI.saveNavigationCategories(selection);
            feedback.textContent = 'Selección guardada en la barra de la tienda.';
            feedback.hidden = false;
            navigationForm.removeAttribute('aria-busy');
            navigationModal.hide();
        } catch (error) {
            navigationStatus.textContent = error.message;
        } finally {
            navigationForm.removeAttribute('aria-busy');
            saveNavigation.disabled = options.disabled = orderFields.disabled = false;
        }
    });

    loadCategories();
})();
