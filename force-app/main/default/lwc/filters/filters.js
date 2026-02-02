/**
 * Created by hprxkbrd on 1/31/26.
 */

import { LightningElement, api } from 'lwc';

export default class Filters extends LightningElement {
    @api family = null;
    @api type = null;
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

    draftFamily = null;
    draftType = null;

    connectedCallback() {
        this.syncDraftFromApi();
    }

    // если родитель обновит @api после рендера — синхронизируем черновик
    renderedCallback() {
        // дешёвый guard, чтобы не гонять присваивания бесконечно
        if (this._draftSyncedOnce !== true) {
            this.syncDraftFromApi();
            this._draftSyncedOnce = true;
        }
    }

    syncDraftFromApi() {
        this.draftFamily = this.family ?? null;
        this.draftType = this.type ?? null;
    }

    // биндинги в HTML должны ссылаться на family/type, поэтому прокидываем draft через getters
    get familyValue() {
        return this.draftFamily;
    }

    get typeValue() {
        return this.draftType;
    }

    handleFamilyChange(e) {
        this.draftFamily = e.detail.value || null;
    }

    handleTypeChange(e) {
        this.draftType = e.detail.value || null;
    }

    onFilterApplyClick() {
        this.dispatchEvent(
            new CustomEvent('apply', {
                detail: {
                    family: this.draftFamily,
                    type: this.draftType
                }
            })
        );
    }

    onFilterResetClick() {
        this.draftFamily = null;
        this.draftType = null;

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
