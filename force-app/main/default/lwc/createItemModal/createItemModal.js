/**
 * Created by hprxkbrd on 1/31/26.
 */

import LightningModal from 'lightning/modal';

export default class CreateItemModal extends LightningModal {
    name = '';
    description = '';
    family = '';
    type = '';
    imageUrl = '';
    price = null;

    familyOptions = [
        { label: 'Family 1', value: 'Family 1' },
        { label: 'Family 2', value: 'Family 2' },
        { label: 'Family 3', value: 'Family 3' },
        { label: 'Family 4', value: 'Family 4' }
    ];

    typeOptions = [
        { label: 'Type 1', value: 'Type 1' },
        { label: 'Type 2', value: 'Type 2' },
        { label: 'Type 3', value: 'Type 3' },
        { label: 'Type 4', value: 'Type 4' }
    ];

    handleNameChange(e) {
        const value = e.target.value;
        if (!value || value.trim() === '') return;
        this.name = value;
        this.name = e.target.value;
    }

    handleDescriptionChange(e) {
        this.description = e.target.value;
    }

    handleFamilyChange(e) {
        this.family = e.target.value;
    }

    handleTypeChange(e) {
        this.type = e.target.value;
    }

    handlePriceChange(e) {
        this.price = e.target.value;
    }

    handleCancel() {
        this.close();
    }

    validate() {
        const inputs = [
            ...this.template.querySelectorAll('lightning-input'),
            ...this.template.querySelectorAll('lightning-combobox')
        ];

        inputs.forEach((c) => c.reportValidity());

        const ok = inputs.every((c) => c.checkValidity());

        if (ok && (this.price === null || Number.isNaN(this.price) || this.price < 0)) {
            const priceCmp = this.template.querySelector('[data-id="price"]');
            if (priceCmp) {
                priceCmp.setCustomValidity('Price must be a number >= 0');
                priceCmp.reportValidity();
                priceCmp.setCustomValidity('');
            }
            return false;
        }

        return ok;
    }

    handleSave() {
        if (!this.validate()) return;
        this.close({
            name: this.name,
            description: this.description,
            family: this.family,
            type: this.type,
            imageUrl: this.imageUrl,
            price: this.price
        });
    }
}