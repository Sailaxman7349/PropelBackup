public with sharing class AM_ProformaExtension {
	public Order currentOrder { get;Set; }
    public List<OrderItem> OrderItems{ get;set;}
    public List<decimal> hsnCodes{ get;set;}
    public Integer serialNo {get;set;}


    public AM_ProformaExtension() {
        Id currentPageId = apexpages.currentpage().getparameters(). get('id');
        List<Order> OrderList = [Select id,Grand_Total__c,CurrencyIsoCode FROM Order WHERE Id =:currentPageId];
        this.CurrentOrder = OrderList[0];
        serialNo = 1;
        OrderItems = [SELECT Id,Product2.Name,Product2.Description,Quantity,Overall_Total__c,TotalPrice,Product2.HSN_Code__c FROM OrderItem WHERE OrderId = :this.CurrentOrder.Id AND Product2.Parent_Product__c = FALSE ];
        hsnCodes = new List<Decimal>();
        for(OrderItem qli : OrderItems ){
            if(qli.Product2.HSN_Code__c != NULL){
                hsnCodes.add(qli.Product2.HSN_Code__c);
            }
        }
    }

    public Integer getNextSerialNumber() {
        return serialNo;
    }
    public string getTotalAmountInWords(){
        String numInWords = NumberToWordConvertion.getValuesInWordsForMultipleCurrencies(this.CurrentOrder.Grand_Total__c,this.CurrentOrder.CurrencyIsoCode);
        return numInWords;
    }
}