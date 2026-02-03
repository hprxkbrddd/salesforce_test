/**
 * Created by hprxkbrd on 2/3/26.
 */

@IsTest
private class PurchaseLineTriggerTest {

    private static Account mkAccount() {
        Account a = new Account(Name = 'A-' + System.now().getTime());
        insert a;
        return a;
    }

    private static Item__c mkItem(Decimal price) {
        Item__c i = new Item__c(
                Name = 'Item-' + System.now().getTime(),
                Price__c = price
        );
        insert i;
        return i;
    }

    private static Purchase__c mkPurchase(Id accountId) {
        Purchase__c p = new Purchase__c(
                Name = 'P-' + System.now().getTime(),
                ClientId__c = accountId
        );
        insert p;
        return p;
    }

    @IsTest
    static void afterInsert_recalculatesTotals() {
        Account a = mkAccount();
        Purchase__c p = mkPurchase(a.Id);

        Item__c i1 = mkItem(10);
        Item__c i2 = mkItem(5);

        Test.startTest();
        insert new List<PurchaseLine__c>{
                new PurchaseLine__c(PurchaseId__c = p.Id, ItemId__c = i1.Id, Amount__c = 2, UnitCost__c = 10), // 20
                new PurchaseLine__c(PurchaseId__c = p.Id, ItemId__c = i2.Id, Amount__c = 3, UnitCost__c = 5)   // 15
        };
        Test.stopTest();

        Purchase__c actual = [
                SELECT TotalItems__c, GrandTotal__c
                FROM Purchase__c
                WHERE Id = :p.Id
        ];

        System.assertEquals(5, actual.TotalItems__c, 'TotalItems must be sum of Amount__c');
        System.assertEquals(35, actual.GrandTotal__c, 'GrandTotal must be sum(Amount__c * UnitCost__c)');
    }

    @IsTest
    static void afterUpdate_recalculatesTotals() {
        Account a = mkAccount();
        Purchase__c p = mkPurchase(a.Id);

        Item__c i = mkItem(7);

        PurchaseLine__c pl = new PurchaseLine__c(
                PurchaseId__c = p.Id,
                ItemId__c = i.Id,
                Amount__c = 1,
                UnitCost__c = 7
        );
        insert pl;

        // sanity
        Purchase__c beforeUpd = [SELECT TotalItems__c, GrandTotal__c FROM Purchase__c WHERE Id = :p.Id];
        System.assertEquals(1, beforeUpd.TotalItems__c);
        System.assertEquals(7, beforeUpd.GrandTotal__c);

        Test.startTest();
        pl.Amount__c = 4; // total = 28
        update pl;
        Test.stopTest();

        Purchase__c afterUpd = [SELECT TotalItems__c, GrandTotal__c FROM Purchase__c WHERE Id = :p.Id];
        System.assertEquals(4, afterUpd.TotalItems__c);
        System.assertEquals(28, afterUpd.GrandTotal__c);
    }

    @IsTest
    static void afterDelete_recalculatesTotalsToZero() {
        Account a = mkAccount();
        Purchase__c p = mkPurchase(a.Id);

        Item__c i = mkItem(11);

        PurchaseLine__c pl = new PurchaseLine__c(
                PurchaseId__c = p.Id,
                ItemId__c = i.Id,
                Amount__c = 2,
                UnitCost__c = 11
        );
        insert pl;

        Purchase__c beforeDel = [SELECT TotalItems__c, GrandTotal__c FROM Purchase__c WHERE Id = :p.Id];
        System.assertEquals(2, beforeDel.TotalItems__c);
        System.assertEquals(22, beforeDel.GrandTotal__c);

        Test.startTest();
        delete pl;
        Test.stopTest();

        Purchase__c afterDel = [SELECT TotalItems__c, GrandTotal__c FROM Purchase__c WHERE Id = :p.Id];
        System.assertEquals(0, afterDel.TotalItems__c);
        System.assertEquals(0, afterDel.GrandTotal__c);
    }

    @IsTest
    static void bulk_multiplePurchases_supported() {
        Account a = mkAccount();

        Purchase__c p1 = mkPurchase(a.Id);
        Purchase__c p2 = mkPurchase(a.Id);

        Item__c i1 = mkItem(3);
        Item__c i2 = mkItem(4);

        Test.startTest();
        insert new List<PurchaseLine__c>{
                // p1: items=1+2=3, total=1*3 + 2*4 = 11
                new PurchaseLine__c(PurchaseId__c = p1.Id, ItemId__c = i1.Id, Amount__c = 1, UnitCost__c = 3),
                new PurchaseLine__c(PurchaseId__c = p1.Id, ItemId__c = i2.Id, Amount__c = 2, UnitCost__c = 4),

                // p2: items=5, total=5*4 = 20
                new PurchaseLine__c(PurchaseId__c = p2.Id, ItemId__c = i2.Id, Amount__c = 5, UnitCost__c = 4)
        };
        Test.stopTest();

        Map<Id, Purchase__c> got = new Map<Id, Purchase__c>([
                SELECT Id, TotalItems__c, GrandTotal__c
                FROM Purchase__c
                WHERE Id IN :new Set<Id>{ p1.Id, p2.Id }
        ]);

        System.assertEquals(3, got.get(p1.Id).TotalItems__c);
        System.assertEquals(11, got.get(p1.Id).GrandTotal__c);

        System.assertEquals(5, got.get(p2.Id).TotalItems__c);
        System.assertEquals(20, got.get(p2.Id).GrandTotal__c);
    }
}