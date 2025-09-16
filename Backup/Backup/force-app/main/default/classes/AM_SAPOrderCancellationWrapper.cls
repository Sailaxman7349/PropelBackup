public class AM_SAPOrderCancellationWrapper {
    public String SALE_ORDER_NUMBER {get;set;}
    public String ORDER_REASON {get;set;}
    public List<ItemWrapper> ITEM {get;set;}
    public AM_SAPOrderCancellationWrapper(Order ord) {
        this.SALE_ORDER_NUMBER = ord.SAP_Sale_Order_No__c;
        this.ORDER_REASON = 'P04';
        fillOrderLineItems(ord);
    }


    public void fillOrderLineItems(Order ord) {
        Integer index = 1;
        this.ITEM = new List<ItemWrapper>();
        for(OrderItem item : ord.OrderItems) {
            ItemWrapper itemWrapper = new ItemWrapper();
            itemWrapper.ITEM_NUMBER = String.valueOf(index * 10);
            itemWrapper.REJECTION_REASON = '04';
            this.ITEM.add(itemWrapper);
            index++;
        }
    }
    public Class ItemWrapper {
        public String ITEM_NUMBER {get;set;}
        public string REJECTION_REASON {get;set;}
    }
    public String getJSONString() {
        return JSON.serializePretty(this);
    }
}