/**
 * Created by hprxkbrd on 1/31/26.
 */

import { LightningElement, api } from 'lwc';

export default class Items extends LightningElement {
    @api items;
    @api error;
    @api isLoading;

    get hasItems() {
        return Array.isArray(this.items) && this.items.length > 0;
    }

    get isEmpty() {
        return !this.isLoading && !this.hasError && !this.hasItems;
    }

    get hasError() {
        return !!this.error;
    }

    get errorMessage() {
        const e = this.error;
        if (!e) return '';
        if (Array.isArray(e.body)) return e.body.map(x => x.message).join('; ');
        return e.body?.message || e.message || 'Unknown error';
    }

    // проброс событий вверх (родителю списка)
    handleAdd(event) {
        this.dispatchEvent(
            new CustomEvent('add', {
                detail: event.detail,
                bubbles: true,
                composed: true
            })
        );
    }

    handleDetails(event) {
        this.dispatchEvent(
            new CustomEvent('details', {
                detail: event.detail,
                bubbles: true,
                composed: true
            })
        );
    }
}
