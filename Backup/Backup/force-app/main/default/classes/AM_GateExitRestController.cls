@RestResource(urlMapping='/gateExit/*')
global class AM_GateExitRestController {

    private static ResponseHandler handleRequest(){
      AM_GateExitRestService gateExitObj = new AM_GateExitRestService();
      return gateExitObj.execute();
    }

    @HttpPost
    global static ResponseHandler handlePost(){
        return handleRequest();
    }
    
}