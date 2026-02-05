/**
 * Created by hprxkbrd on 1/31/26.
 */

import { LightningElement, api } from 'lwc';

export default class Filters extends LightningElement {
    family = null;
    type = null;
    @api itemsFound;

    familyOptions = [
        { label: 'All', value: '' },
        { label: 'Family 1', value: 'Family 1' },
        { label: 'Family 2', value: 'Family 2' },
        { label: 'Family 3', value: 'Family 3' },
        { label: 'Family 4', value: 'Family 4' }
    ];

    typeOptions = [
        { label: 'All', value: '' },
        { label: 'Type 1', value: 'Type 1' },
        { label: 'Type 2', value: 'Type 2' },
        { label: 'Type 3', value: 'Type 3' },
        { label: 'Type 4', value: 'Type 4' }
    ];

    handleFamilyChange(e) {
        this.family = e.detail.value || null;
    }

    handleTypeChange(e) {
        this.type = e.detail.value || null;
    }

    onFilterApplyClick() {
        this.dispatchEvent(
            new CustomEvent('apply', {
                detail: {
                    family: this.family,
                    type: this.type
                }
            })
        );
    }

    onFilterResetClick() {
        this.dispatchEvent(
            new CustomEvent('reset', {
                detail: {
                    family: null,
                    type: null
                }
            })
        );
    }
}