// itemCard.js
import { LightningElement, api } from 'lwc';
import ItemDetailsModal from 'c/itemDetailsModal';

export default class ItemCard extends LightningElement {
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

    get itemImage() {
        return this.item?.Image__c ?? '';
    }

    get hasImage() {
        return Boolean(this.itemImage);
    }

    async onDetailsClick() {
        await ItemDetailsModal.open({
            size: 'small',
            name: this.itemName,
            description: this.itemDescription,
            image: this.itemImage,
            family: this.item?.Family__c,
            type: this.item?.Type__c,
            price: this.item?.Price__c
        });
    }

    onAddClick() {
        console.log(
            '[ItemCard] add click',
            'itemId=', this.item?.Id,
            'name=', this.itemName,
            'description=', this.itemDescription,
            'price=', this.item?.Price__c
        );
        this.dispatchEvent(
            new CustomEvent('add', {
                detail: {
                    itemId: this.item?.Id,
                    name: this.itemName,
                    description: this.itemDescription,
                    price: this.item?.Price__c
                }
            })
        );
    }
}
