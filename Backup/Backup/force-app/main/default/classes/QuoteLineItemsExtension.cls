public with sharing class QuoteLineItemsExtension {
    public Quote currentQuote { get;Set; }
    public List<QuoteLineItem> quoteLineItems{ get;set;}
    public List<decimal> hsnCodes{ get;set;}
    public Integer serialNo {get;set;}


    public QuoteLineItemsExtension() {
        Id currentPageId = apexpages.currentpage().getparameters(). get('id');
        List<Quote> quoteList = [Select id,CurrencyIsoCode,Discounted_Total__c FROM Quote WHERE Id =:currentPageId];
        this.CurrentQuote = quoteList[0];
        serialNo = 1;
        //quoteLineItems = [SELECT Id,Product2.Name,Product2.Description,Quantity,TotalPrice,Product2.HSN_Code__c FROM QuoteLineItem WHERE QuoteId = :this.CurrentQuote.Id AND Product2.Parent_Product__c = FALSE ORDER By AM_Sequence_No__c ASC];
        quoteLineItems = [SELECT Id,Product2.Name,Product2.Description,Quantity,TotalPrice,Product2.HSN_Code__c,Product2.QuantityUnitOfMeasure FROM QuoteLineItem WHERE QuoteId = :this.CurrentQuote.Id AND Product2.Parent_Product__c = FALSE ORDER By SortOrder ASC];
        hsnCodes = new List<Decimal>();
        for(QuoteLineItem qli : quoteLineItems ){
            if(qli.Product2.HSN_Code__c != NULL){
                hsnCodes.add(qli.Product2.HSN_Code__c);
            }
        }
    }

    public Integer getNextSerialNumber() {
        return serialNo;
    }
    public string getTotalAmountInWords(){
        String numInWords = NumberToWordConvertion.getValuesInWordsForMultipleCurrencies(this.CurrentQuote.Discounted_Total__c,this.CurrentQuote.CurrencyIsoCode);
        return numInWords;
    }
}