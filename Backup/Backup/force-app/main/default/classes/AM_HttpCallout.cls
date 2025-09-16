public without sharing class AM_HttpCallout {
    private static Http http = new Http();

    /**
     * Method performs a GET request with the given request.
     *
     * @param  request  the HTTP request to make
     * @return AM_HttpResponse
     */
    public static AM_HttpResponse doGet(HttpRequest request, Type classType) {
        return doRequest(AM_HttpConstants.METHOD_GET, request, classType);
    }

    /**
     * Method performs a POST request with the given request.
     *
     * @param  request  the HTTP request to make
     * @return AM_HttpResponse
     */
    public static AM_HttpResponse doPost(HttpRequest request, Type classType) {
        return doRequest(AM_HttpConstants.METHOD_POST, request, classType);
    }

    /**
     * Method performs a PUT request with the given request.
     *
     * @param  request  the HTTP request to make
     * @return AM_HttpResponse
     */
    public static AM_HttpResponse doPut(HttpRequest request, Type classType) {
        return doRequest(AM_HttpConstants.METHOD_PUT, request, classType);
    }

    /**
     * Method performs a PATCH request with the given request.
     *
     * @param  request  the HTTP request to make
     * @return AM_HttpResponse
     */
    public static AM_HttpResponse doPatch(HttpRequest request, Type classType) {
        return doRequest(AM_HttpConstants.METHOD_PATCH, request, classType);
    }

    /**
     * Method performs a DELETE request with the given request.
     *
     * @param  request  the HTTP request to make
     * @return AM_HttpResponse
     */
    public static AM_HttpResponse doDelete(HttpRequest request, Type classType) {
        return doRequest(AM_HttpConstants.METHOD_DELETE, request, classType);
    }

    /**
     * Generic method that performs a the given request type upon the given
     * request.
     *
     * @param  httpMethod  the HTTP request type to perform
     * @param  request     the HTTP request to make
     * @param  classType   the class type to deserialise into
     * @return AM_HttpResponse
     */
    private static AM_HttpResponse doRequest(String httpMethod, HttpRequest request, Type classType) {
        // Issue the request
        request.setMethod(httpMethod);
        HttpResponse response = http.send(request);
        // Put the HTTP Response into the required wrapper
        AM_HttpResponse responseType = (AM_HttpResponse) classType.newInstance();
        responseType.setResponse(response);
        return responseType;
    }
}