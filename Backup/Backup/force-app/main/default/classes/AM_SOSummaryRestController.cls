@RestResource(urlMapping='/SOSummary/*')
global class AM_SOSummaryRestController {

    private static ResponseHandler handleRequest(){
        AM_SOSummaryRestService soSummaryObj = new AM_SOSummaryRestService();
      return soSummaryObj.execute();
    }

    @HttpPost
    global static ResponseHandler handlePost(){
        return handleRequest();
    }
    /*@HttpPatch
    global static ResponseHandler handlePatch(){
        return handleRequest();
    }*/
    
}