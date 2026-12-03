# frozen_string_literal: true

begin
  require "action_controller"
  require "oauth/request_proxy/action_controller_request"

  RSpec.describe OAuth::RequestProxy::ActionControllerRequest do
    it "proxies ActionController::TestRequest with params" do
      # Use a minimal Rack env that ActionController::TestRequest can wrap.
      # In Rails 8, TestRequest parameter parsing relies on the request body for form-encoded POSTs.
      env = {
        "REQUEST_METHOD" => "POST",
        "rack.input" => StringIO.new("foo=bar"),
        "CONTENT_TYPE" => "application/x-www-form-urlencoded",
        "PATH_INFO" => "/widgets"
      }
      req = ActionDispatch::Request.new(env)

      proxy = OAuth::RequestProxy.proxy(req, {uri: "http://example.com/widgets"})
      expect(proxy.method).to eq("POST")
      expect(proxy.normalized_uri).to eq("http://example.com/widgets")
      expect(proxy.parameters).to include("foo" => ["bar"])
    end

    describe "#parameters_for_signature" do
      def signature_params(query: nil, body: nil)
        env = {
          "REQUEST_METHOD" => (body ? "POST" : "GET"),
          "rack.input" => StringIO.new(body.to_s),
          "CONTENT_LENGTH" => body.to_s.bytesize.to_s,
          "CONTENT_TYPE" => "application/x-www-form-urlencoded",
          "PATH_INFO" => "/widgets",
          "QUERY_STRING" => query.to_s
        }
        # Instantiate directly to avoid testing another proxy registered for ActionDispatch::Request.
        described_class.new(ActionDispatch::Request.new(env), {uri: "http://example.com/widgets"}).parameters_for_signature
      end

      it "decodes + as space and %2B as plus in query and form bodies" do
        params = signature_params(query: "a=b+c&d=e%2Bf", body: "g=h+i&j=k%2Bl")
        expect(params).to include(["a", "b c"], ["d", "e+f"], ["g", "h i"], ["j", "k+l"])
      end

      it "leaves malformed escapes intact" do
        expect(signature_params(query: "a=%zz&b=%")).to include(["a", "%zz"], ["b", "%"])
      end

      it "decodes non-ASCII bytes as UTF-8" do
        expect(signature_params(query: "a=%C3%A9")).to include(["a", "\u00e9"])
      end
    end
  end
rescue LoadError
  RSpec.describe "OAuth ActionController Request Proxy" do
    it "is pending because actionpack is not installed" do
      skip("actionpack not installed")
    end
  end
end
