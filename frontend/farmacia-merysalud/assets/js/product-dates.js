'use strict';

const productDates = (() => {
    const limaDate = new Intl.DateTimeFormat('sv-SE', { timeZone: 'America/Lima' });
    const expiryWarningDays = 30;

    function dateValue(value) {
        if (Array.isArray(value)) {
            return value.slice(0, 3).map(part => String(part).padStart(2, '0')).join('-');
        }
        return typeof value === 'string' ? value.match(/^\d{4}-\d{2}-\d{2}/)?.[0] || '' : '';
    }

    function today() {
        return limaDate.format(new Date());
    }

    function expiryRange() {
        const start = today();
        const limit = new Date(start + 'T00:00:00Z');
        limit.setUTCDate(limit.getUTCDate() + expiryWarningDays);
        return { start, cutoff: limit.toISOString().slice(0, 10) };
    }

    function expiryStatus(value, { start, cutoff }) {
        const date = dateValue(value);
        if (!date) return '';
        if (date < start) return 'expired';
        return date <= cutoff ? 'soon' : '';
    }

    return {dateValue, today, expiryRange, expiryStatus};
})();
