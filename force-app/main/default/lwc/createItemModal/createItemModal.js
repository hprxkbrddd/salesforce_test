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

    handleImageChange(e) {
        this.imageUrl = e.target.value;
    }

    handlePriceChange(e) {
        this.price = e.target.value;
    }

    handleCancel() {
        this.close(); // без результата
    }

    handleSave() {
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
