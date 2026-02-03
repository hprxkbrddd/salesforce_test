/**
 * Created by hprxkbrd on 2/2/26.
 */

import LightningModal from 'lightning/modal';
import { api, track } from 'lwc'

export default class ShoppingCart extends LightningModal {
    @api cartItems = [];     // входные
    @track localItems = [];  // локальная копия

    totalItems = 0;
    grandTotal = 0;
    hasItems = false

    connectedCallback(){
        this.localItems = (this.cartItems || []).map(x => ({ ...x }));
        this.recalculateTotals();
    }

    recalculateTotals(){
        let totalItems = 0;
        let grandTotal = 0;

        for (const row of this.localItems) {
            totalItems += row.amount;
            grandTotal += row.amount * row.unitCost;
        }

        this.totalItems = totalItems;
        this.grandTotal = grandTotal;

        this.hasItems = totalItems>0;
    }

    handleDec(event) {
        const itemId = event.currentTarget.dataset.id;

        this.localItems = this.localItems
            .map(row => {
                if (row.itemId !== itemId) {
                    return row;
                }

                const amount = row.amount - 1;

                if (amount <= 0) {
                    return null;
                }

                return {
                    ...row,
                    amount,
                    lineTotal: amount * row.unitCost
                };
            })
            .filter(row => row !== null);

        this.recalculateTotals();
    }

    handleInc(event) {
        const itemId = event.currentTarget.dataset.id;

        this.localItems = this.localItems
            .map(row => {
                if (row.itemId !== itemId) {
                    return row;
                }

                const amount = row.amount + 1;

                return {
                    ...row,
                    amount,
                    lineTotal: amount * row.unitCost
                };
            });

        this.recalculateTotals();
    }

    handleRemove(event){
        const itemId = event.currentTarget.dataset.id;

        this.localItems = this.localItems.filter(
            row => row.itemId !== itemId
        );

        this.recalculateTotals();
    }

    handleApply(){
        return this.close({
            action: 'apply',
            cartItems: this.localItems
        });
    }

     handleCheckout() {
        this.close({
            action: 'checkout',
            cartItems: this.localItems
        });
    }

    handleClose(){
        this.close();
    }
}