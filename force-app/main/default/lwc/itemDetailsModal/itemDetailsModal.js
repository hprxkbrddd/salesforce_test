/**
 * Created by hprxkbrd on 2/2/26.
 */

import { LightningModal } from 'lightning/modal';
import { api } from 'lwc'

export default class ItemDetailsModal extends LightningModal {
    @api name;
    @api description;
    @api image;
    @api family;
    @api type;
    @api price;

    get hasImage() {
        return Boolean(this.image);
    }
}