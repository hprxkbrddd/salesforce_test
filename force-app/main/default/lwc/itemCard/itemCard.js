// itemCard.js
import { LightningElement, api } from 'lwc';

export default class ItemCard extends LightningElement {
    /**
     * item expected shape (пример):
     * {
     *   Id: 'a01...',
     *   Name: 'Item name',
     *   Description__c: '...',
     *   ImageUrl__c: 'https://...',
     *   Price__c: 10
     * }
     */
    @api item;
    @api addDisabled = false;

    get itemId() {
        return this.item?.Id;
    }

    get itemName() {
        return this.item?.Name ?? '';
    }

    get itemDescription() {
        return this.item?.Description__c ?? '';
    }

    get itemImageUrl() {
        return this.item?.ImageUrl__c ?? '';
    }

    get hasImage() {
        return Boolean(this.itemImageUrl);
    }

    onDetailsClick() {
        this.dispatchEvent(
            new CustomEvent('details', {
                detail: { itemId: this.itemId, item: this.item },
                bubbles: true,
                composed: true
            })
        );
    }

    onAddClick() {
        this.dispatchEvent(
            new CustomEvent('add', {
                detail: { itemId: this.itemId, item: this.item },
                bubbles: true,
                composed: true
            })
        );
    }
}
