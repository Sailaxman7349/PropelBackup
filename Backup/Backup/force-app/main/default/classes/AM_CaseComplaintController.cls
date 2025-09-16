@RestResource(urlMapping='/CaseComplaint/*')
global class AM_CaseComplaintController {
    private static ResponseHandler handleRequest(){
        AM_CaseComplaintHandler cchObj = new AM_CaseComplaintHandler();
        return cchObj.execute();
      }
  
      @HttpPost
      global static ResponseHandler handlePost() {
          return handleRequest();
      }

}