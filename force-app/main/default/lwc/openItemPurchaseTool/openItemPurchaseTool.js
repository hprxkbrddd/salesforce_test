/**
 * Created by hprxkbrd on 1/31/26.
 */

import { LightningElement, api } from 'lwc';
import { NavigationMixin } from 'lightning/navigation';

export default class OpenItemPurchaseTool extends NavigationMixin(LightningElement) {
    @api recordId; // Account Id

    @api invoke() {
        this[NavigationMixin.Navigate]({
            type: 'standard__navItemPage',
            attributes: {
                apiName: 'Item_Shop_Tool'
            },
            state: {
                c__accountId: this.recordId
            }
        });
    }
}
