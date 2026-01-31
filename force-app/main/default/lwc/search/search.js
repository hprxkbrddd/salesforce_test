/**
 * Created by hprxkbrd on 1/31/26.
 */

import { LightningElement, api } from 'lwc';

export default class Search extends LightningElement {
    @api search = '';

    handleChange(event) {
        this.search = event.target.value;

        this.dispatchEvent(
            new CustomEvent('searchchange', {
                detail: { value: this.search }
            })
        );
    }
}