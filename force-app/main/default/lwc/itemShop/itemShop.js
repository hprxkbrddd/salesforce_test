/**
 * Created by hprxkbrd on 2/1/26.
 */

import { LightningElement, wire } from 'lwc';
import CreateItemModal from 'c/createItemModal';
import createItem from '@salesforce/apex/ItemController.createItem';
import searchItems from '@salesforce/apex/ItemController.searchItems';
import checkoutCart from '@salesforce/apex/PurchaseController.checkoutCart'
import ShoppingCart from 'c/shoppingCart'
import { CurrentPageReference } from 'lightning/navigation';
import { ShowToastEvent } from 'lightning/platformShowToastEvent';
import { NavigationMixin } from 'lightning/navigation';

export default class ItemShop extends NavigationMixin(LightningElement) {
    search = '';
    familyFilter;
    typeFilter;

    accountId;
    itemsFound;
    itemsShown = [];

    cartItems = [];

    error;
    isLoading = true;

    // PREPARING
    connectedCallback() {
        this.loadItems(); // первичная загрузка (без фильтров)
    }

    @wire(CurrentPageReference)
    setPageRef(pageRef) {
        this.accountId = pageRef?.state?.c__accountId;
    }

    async loadItems() {
        this.isLoading = true;
        this.error = undefined;

        try {
            this.itemsShown = await searchItems({
                req: {
                    searchValue: this.search,
                    family: this.familyFilter,
                    type: this.typeFilter
                }
            });
            this.itemsFound = this.itemsShown.length;
            console.log("items: "+this.itemsFound);
            console.log("search: "+this.search);
            console.log("fam: "+ this.familyFilter);
        } catch (err) {
            this.itemsShown = [];
            this.itemsFound = 0;
            this.error = err;
        } finally {
            this.isLoading = false;
        }
    }

    // ITEM CREATION
    async handleCreateItem(){
        const res = await CreateItemModal.open({
            size: 'small',
            cartItems: this.cartItems
        });

        if (!res) {
            return; // cancel
        }

        const priceNum = res.price === '' || res.price == null ? null : Number(res.price);

        const itemId = await createItem({
            req: {
                name: res.name,
                description: res.description,
                type: res.type,
                family: res.family,
                imageUrl: res.imageUrl,
                price: priceNum
            }
        });

        this.loadItems()
        console.log(itemId);
    }

    // SEARCH AND FILTERING
    handleFilterApply(e){
            this.familyFilter = e.detail.family;
            this.typeFilter = e.detail.type;
            this.loadItems();
    }

    handleFilterReset(){
                this.familyFilter = null;
                this.typeFilter = null;
                this.loadItems();
        }

    handleSearchChange(e){
        this.search = e.detail.value ?? '';
    }

    // SHOPPING CART
    async handleOpenCart(){
        const res = await ShoppingCart.open({
            size: 'small',
            cartItems: this.cartItems
        })
        if (res == undefined){
            return;
        }
        if (res.action === 'apply'){
            this.cartItems = res.cartItems;
        }

        if (res.action === 'checkout'){
            const cartPositions = res.cartItems.map(row => {
                return {
                    itemId: row.itemId,
                    amount: row.amount,
                    unitCost: row.unitCost
                };
            });

            const purchaseId = await checkoutCart({
                req: {
                    clientId: this.accountId,
                    cart: cartPositions
                }
            })

            this.cartItems = [];
            this[NavigationMixin.Navigate]({
                type: 'standard__recordPage',
                attributes: {
                    recordId: purchaseId,
                    objectApiName: 'Purchase__c',
                    actionName: 'view'
                }
            });
        }
    }

    handleAdd(e){
        const { itemId, name, description, price } = e.detail;

        console.log(
            '[ItemShop] catch add event',
            'itemId=', itemId,
            'name=', name,
            'description=', description,
            'price=', price
        );

        let found = false;

        this.cartItems = this.cartItems.map(row => {
            if (row.itemId !== itemId) return row;

            found = true;
            const amount = row.amount + 1;

            return {
                ...row,
                amount,
                lineTotal: amount * row.unitCost
            };
        });

        if (!found) {
            this.cartItems = [
                ...this.cartItems,
                {
                    itemId,
                    name,
                    description,
                    accountId: this.accountId,
                    amount: 1,
                    unitCost: Number(price),
                    lineTotal: Number(price)
                }
            ];
        }
        const d = new Date();
        const time =
            String(d.getHours()).padStart(2, '0') + ':' +
            String(d.getMinutes()).padStart(2, '0') + ':' +
            String(d.getSeconds()).padStart(2, '0');

        this.dispatchEvent(
            new ShowToastEvent({
                title: 'Added to cart',
                message: `Item ${name} has been added to the cart (${time})`,
                variant: 'success'
            })
        );
    }
}