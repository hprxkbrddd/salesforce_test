/**
 * Created by hprxkbrd on 1/31/26.
 */

import { LightningElement, api } from 'lwc';

export default class Search extends LightningElement {

    handleChange(event) {
        this.dispatchEvent(new CustomEvent('change', {
            detail: {value: event.target.value}
        }));
    }

    handleSearchClick() {
        this.dispatchEvent(new CustomEvent('search'));
    }

    handleKeyDown(e) {
        if (e.key === 'Enter') {
            this.handleSearchClick();
        }
    }
}