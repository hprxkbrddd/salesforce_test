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
    itemsFound;

    itemsShown = [];
    error;
    isLoading = true;

    connectedCallback() {
        this.loadItems(); // первичная загрузка (без фильтров)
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
                imageUrl: res.imageUrl,
                price: priceNum
            }
        });

        this.loadItems()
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

    handleSearchChange(e){
        this.search = e.detail.value ?? '';
    }
}