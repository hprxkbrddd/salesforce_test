/**
 * Created by hprxkbrd on 2/4/26.
 */

@IsTest
private class PurchaseControllerTest {

    private static String anyPick(Schema.SObjectField f) {
        List<Schema.PicklistEntry> vals = f.getDescribe().getPicklistValues();
        for (Schema.PicklistEntry e : vals) {
            if (e.isActive()) return e.getValue();
        }
        return null;
    }

    private static Account makeAccount() {
        Account a = new Account(Name = 'Test Account');
        insert a;
        return a;
    }

    private static Item__c makeItem(String name) {
        Item__c i = new Item__c(
                Name = name,
                Description__c = 'd',
                Family__c = anyPick(Item__c.Family__c),
                Type__c = anyPick(Item__c.Type__c),
                Price__c = 10
        );
        insert i;
        return i;
    }

    // -------- negative --------

    @IsTest
    static void checkoutCart_nullRequest_throws() {
        Boolean thrown = false;
        try {
            PurchaseController.checkoutCart(null);
        } catch (AuraHandledException e) {
            thrown = true;
        }
        System.assert(thrown);
    }

    @IsTest
    static void checkoutCart_clientIdNull_throws() {
        PurchaseController.CheckoutRequest req = new PurchaseController.CheckoutRequest();
        req.clientId = null;
        req.cart = new List<PurchaseController.CartPosition>{
                new PurchaseController.CartPosition()
        };

        Boolean thrown = false;
        try {
            PurchaseController.checkoutCart(req);
        } catch (AuraHandledException e) {
            thrown = true;
        }
        System.assert(thrown);
    }

    @IsTest
    static void checkoutCart_emptyCart_throws() {
        Account a = makeAccount();

        PurchaseController.CheckoutRequest req = new PurchaseController.CheckoutRequest();
        req.clientId = a.Id;
        req.cart = new List<PurchaseController.CartPosition>();

        Boolean thrown = false;
        try {
            PurchaseController.checkoutCart(req);
        } catch (AuraHandledException e) {
            thrown = true;
        }
        System.assert(thrown);
    }

    @IsTest
    static void checkoutCart_missingItemId_throws() {
        Account a = makeAccount();

        PurchaseController.CheckoutRequest req = new PurchaseController.CheckoutRequest();
        req.clientId = a.Id;

        PurchaseController.CartPosition pos = new PurchaseController.CartPosition();
        pos.itemId = null;
        pos.amount = 1;
        pos.unitCost = 10;
        req.cart = new List<PurchaseController.CartPosition>{ pos };

        Boolean thrown = false;
        try {
            PurchaseController.checkoutCart(req);
        } catch (AuraHandledException e) {
            thrown = true;
        }
        System.assert(thrown);
    }

    @IsTest
    static void checkoutCart_amountNotPositive_throws() {
        Account a = makeAccount();
        Item__c item = makeItem('Item A');

        PurchaseController.CheckoutRequest req = new PurchaseController.CheckoutRequest();
        req.clientId = a.Id;

        PurchaseController.CartPosition pos = new PurchaseController.CartPosition();
        pos.itemId = item.Id;
        pos.amount = 0;
        pos.unitCost = 10;
        req.cart = new List<PurchaseController.CartPosition>{ pos };

        Boolean thrown = false;
        try {
            PurchaseController.checkoutCart(req);
        } catch (AuraHandledException e) {
            thrown = true;
        }
        System.assert(thrown);
    }

    @IsTest
    static void checkoutCart_itemNotFound_throws() {
        Account a = makeAccount();

        Item__c tmp = makeItem('Tmp');
        Id missingItemId = tmp.Id;
        delete tmp;

        PurchaseController.CheckoutRequest req = new PurchaseController.CheckoutRequest();
        req.clientId = a.Id;

        PurchaseController.CartPosition pos = new PurchaseController.CartPosition();
        pos.itemId = missingItemId;
        pos.amount = 1;
        pos.unitCost = 10;
        req.cart = new List<PurchaseController.CartPosition>{ pos };

        Boolean thrown = false;
        try {
            PurchaseController.checkoutCart(req);
        } catch (AuraHandledException e) {
            thrown = true;
        }
        System.assert(thrown);
    }

    // -------- positive --------

    @IsTest
    static void checkoutCart_success_insertsPurchaseAndLines() {
        Account a = makeAccount();
        Item__c item1 = makeItem('Item 1');
        Item__c item2 = makeItem('Item 2');

        PurchaseController.CheckoutRequest req = new PurchaseController.CheckoutRequest();
        req.clientId = a.Id;

        PurchaseController.CartPosition p1 = new PurchaseController.CartPosition();
        p1.itemId = item1.Id;
        p1.amount = 2;
        p1.unitCost = 11;

        PurchaseController.CartPosition p2 = new PurchaseController.CartPosition();
        p2.itemId = item2.Id;
        p2.amount = 1;
        p2.unitCost = 22;

        req.cart = new List<PurchaseController.CartPosition>{ p1, p2 };

        Test.startTest();
        Id purchaseId = PurchaseController.checkoutCart(req);
        Test.stopTest();

        Purchase__c p = [
                SELECT Id, ClientId__c
                FROM Purchase__c
                WHERE Id = :purchaseId
                LIMIT 1
        ];
        System.assertEquals(a.Id, p.ClientId__c);

        List<PurchaseLine__c> lines = [
                SELECT PurchaseId__c, ItemId__c, Amount__c, UnitCost__c
                FROM PurchaseLine__c
                WHERE PurchaseId__c = :purchaseId
        ];
        System.assertEquals(2, lines.size());

        Map<Id, PurchaseLine__c> byItem = new Map<Id, PurchaseLine__c>();
        for (PurchaseLine__c l : lines) byItem.put(l.ItemId__c, l);

        System.assertEquals(2, byItem.get(item1.Id).Amount__c);
        System.assertEquals(11, byItem.get(item1.Id).UnitCost__c);

        System.assertEquals(1, byItem.get(item2.Id).Amount__c);
        System.assertEquals(22, byItem.get(item2.Id).UnitCost__c);
    }
}

