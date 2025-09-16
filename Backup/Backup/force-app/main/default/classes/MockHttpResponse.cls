public class MockHttpResponse implements HttpCalloutMock {
    private HttpResponse mockResponse;

    public MockHttpResponse(HttpResponse response) {
        this.mockResponse = response;
    }

    public HTTPResponse respond(HTTPRequest req) {
        return mockResponse;
    }
}