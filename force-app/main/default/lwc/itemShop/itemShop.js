/**
 * Created by hprxkbrd on 2/1/26.
 */

import { LightningElement } from 'lwc';
import CreateItemModal from 'c/createItemModal';
import createItem from '@salesforce/apex/ItemPurchaseController.createItem';
import searchItems from '@salesforce/apex/ItemPurchaseController.searchItems';

export default class ItemShop extends LightningElement {
    search = '';
    familyFilter;
    typeFilter;

    itemsShown = [];
    error;
    isLoading = true;

    connectedCallback() {
        this.loadItems(); // первичная загрузка (без фильтров)
    }

    async handleCreateItem(){
        const res = await CreateItemModal.open({
            size: 'small'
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
                price: priceNum
            }
        });

        window.location.reload();
        console.log(itemId);
    }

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
            console.log("items: "+this.itemsShown.length);
            console.log("search: "+this.search);
            console.log("fam: "+ this.familyFilter);
        } catch (err) {
            this.itemsShown = [];
            this.error = err;
        } finally {
            this.isLoading = false;
        }
    }

    handleSearchChange(e){
        this.search = e.detail.value ?? '';
    }

}