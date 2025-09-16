global without sharing  class ESignPDFController {
    
    public static ID objParentId{get;set;}
    public  String imageURL{get;set;}
    
    public ESignPdfController(){
       
       
        Id caseId = apexpages.currentpage().getparameters().get('Id');
        String imageURL = apexpages.currentpage().getparameters().get('imageURL');

            this.imageURL = imageURL;
        	
        	Case serviceCase = new Case();
        	serviceCase = [SELECT Id from Case Where Id =: caseId];
           	objParentId = caseId;
        
     }
     
}