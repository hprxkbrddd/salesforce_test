/**
 * Created by hprxkbrd on 1/31/26.
 */

import { LightningElement, api } from 'lwc';

export default class Filters extends LightningElement {
    @api family = '';
    @api type = '';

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

    handleFamilyChange(event) {
        this.family = event.detail.value;
    }

    handleTypeChange(event) {
        this.type = event.detail.value;
    }

    onFilterApplyClick() {
        this.dispatchEvent(
            new CustomEvent('filtersapply', {
                            detail: {
                                family: this.family,
                                type: this.type
                            },
                            bubbles: true,
                            composed: true
                        })

        )
    }

    onFilterResetClick() {
            this.family = '';
            this.type = '';

            this.dispatchEvent(
                new CustomEvent('filtersreset', {
                    detail: { family: this.family, type: this.type },
                    bubbles: true,
                    composed: true
                })
            );
        }
}
