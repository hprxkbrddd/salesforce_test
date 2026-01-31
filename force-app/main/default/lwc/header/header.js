/**
 * Created by hprxkbrd on 1/31/26.
 */
import { LightningElement, wire } from 'lwc';
import { CurrentPageReference } from 'lightning/navigation';
import { getRecord } from 'lightning/uiRecordApi';
import USER_ID from '@salesforce/user/Id';

const FIELDS = [
    'Account.Name',
    'Account.AccountNumber',
    'Account.Industry'
];

export default class Header extends LightningElement {
    accountId;

    @wire(CurrentPageReference)
    setPageRef(pageRef) {
        this.accountId = pageRef?.state?.c__accountId;
    }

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
         console.log('IS MANAGERF: '+this.userRecord.data?.fields?.IsManager__c?.value);
        return this.userRecord.data?.fields?.IsManager__c?.value ?? false;
    }
}
