/**
 * Created by hprxkbrd on 1/31/26.
 */
import { LightningElement, wire, api } from 'lwc';
import USER_ID from '@salesforce/user/Id';
import { getRecord } from 'lightning/uiRecordApi';
const FIELDS = [
    'Account.Name',
    'Account.AccountNumber',
    'Account.Industry'
];

export default class Header extends LightningElement {
    @api accountId;

    @wire(getRecord, { recordId: USER_ID, fields: ['User.IsManager__c'] })
    userRecord;

    @wire(getRecord, { recordId: '$accountId', fields: FIELDS })
    accountRecord;

    get accountName() {
        return this.accountRecord.data?.fields?.Name?.value ?? '';
    }

    get accountNumber() {
        return this.accountRecord.data?.fields?.AccountNumber?.value ?? '';
    }

    get accountIndustry() {
        return this.accountRecord.data?.fields?.Industry?.value ?? '';
    }

    get isManager() {
        return this.userRecord.data?.fields?.IsManager__c?.value ?? false;
    }

    handleCreateClick(){
        this.dispatchEvent(new CustomEvent('create'));
    }

    handleOpenCart(){
        this.dispatchEvent(new CustomEvent('opencart'));
    }
}
