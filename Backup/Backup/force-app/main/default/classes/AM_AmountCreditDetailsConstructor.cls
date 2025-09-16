@RestResource(urlMapping='/AmountCredits/*')
global class AM_AmountCreditDetailsConstructor{
    private static ResponseHandler handleRequest(){
        AM_AmountCreditDetailsRestService acdObj = new AM_AmountCreditDetailsRestService();
        return acdObj.execute();
      }
  
      @HttpPost
      global static ResponseHandler handlePost() {
          return handleRequest();
      }
}