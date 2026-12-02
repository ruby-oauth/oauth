# frozen_string_literal: true

require "net/http"
require "net/https"
require "oauth/oauth"
require "oauth/client/net_http"
require "oauth/errors"
require "oauth/helper"

module OAuth
  # Consumer credentials and request configuration for OAuth 1.0 / 1.0a flows.
  #
  # Includes {OAuth::AUTH_SANITIZER::FilteredAttributes} so inspect output redacts the
  # consumer secret while leaving non-sensitive configuration visible.
  class Consumer
    include OAuth::AUTH_SANITIZER::FilteredAttributes

    # Instance attributes exposed by the consumer.
    #
    # @!attribute [rw] options
    #   @return [Hash] Consumer configuration options
    # @!attribute [rw] key
    #   @return [String] OAuth consumer key
    # @!attribute [rw] secret
    #   @return [String] OAuth consumer secret (redacted in `#inspect`)

    # determine the certificate authority path to verify SSL certs
    if ENV["SSL_CERT_FILE"]
      if File.exist?(ENV["SSL_CERT_FILE"])
        CA_FILE = ENV["SSL_CERT_FILE"]
      else
        raise "The SSL CERT provided does not exist."
      end
    end

    unless defined?(CA_FILE)
      CA_FILES = %w[
        /etc/ssl/certs/ca-certificates.crt
        /etc/pki/tls/certs/ca-bundle.crt
        /usr/share/curl/curl-ca-bundle.crt
      ].freeze
      CA_FILES.each do |ca_file|
        if File.exist?(ca_file)
          CA_FILE = ca_file
          break
        end
      end
    end
    CA_FILE = nil unless defined?(CA_FILE)

    @@default_options = SnakyHash::SymbolKeyed.new(
      {
        # Signature method used by server. Defaults to HMAC-SHA1
        signature_method: "HMAC-SHA1",

        # default paths on site. These are the same as the defaults set up by the generators
        request_token_path: "/oauth/request_token",
        authenticate_path: "/oauth/authenticate",
        authorize_path: "/oauth/authorize",
        access_token_path: "/oauth/access_token",

        proxy: nil,
        # How do we send the oauth values to the server see
        # https://oauth.net/core/1.0/#consumer_req_param for more info
        #
        # Possible values:
        #
        #   :header - via the Authorize header (Default) ( option 1. in spec)
        #   :body - url form encoded in body of POST request ( option 2. in spec)
        #   :query_string - via the query part of the url ( option 3. in spec)
        scheme: :header,

        # Default http method used for OAuth Token Requests (defaults to :post)
        http_method: :post,

        # Add a custom ca_file for consumer
        # :ca_file       => '/etc/certs.pem'

        # Possible values:
        #
        # nil, false - no debug output
        # true - uses $stdout
        # some_value - uses some_value
        debug_output: nil,

        # Defaults to producing a body_hash as part of the signature but
        # can be disabled since it's not officially part of the OAuth 1.0
        # spec. Possible values are true and false
        body_hash_enabled: true,

        oauth_version: "1.0",

        # Token endpoint redirects are followed only within the same origin by
        # default. Cross-origin redirects can re-sign token requests for an
        # attacker-controlled endpoint, so they require explicit opt-in.
        token_request_max_redirects: 10,
        token_request_cross_origin_redirects: false,

        # AccessToken service calls (AccessToken#get/#post/...) may target an
        # absolute URI. By default such a call is permitted only when it shares
        # the configured site's origin (scheme, host, and port); a cross-origin
        # absolute URI raises OAuth::Error, since it would send the signed OAuth
        # Authorization header to a different host (credential leak / SSRF). Set
        # this to true to allow calling service endpoints on other origins.
        access_token_cross_origin_requests: false
      }
    )

    attr_accessor :options, :key, :secret
    filtered_attributes :secret
    attr_writer :site, :http

    # Create a new consumer instance by passing it a configuration hash:
    #
    #   @consumer = OAuth::Consumer.new(key, secret, {
    #     :site               => "http://term.ie",
    #     :scheme             => :header,
    #     :http_method        => :post,
    #     :request_token_path => "/oauth/example/request_token.php",
    #     :access_token_path  => "/oauth/example/access_token.php",
    #     :authorize_path     => "/oauth/example/authorize.php",
    #     :body_hash_enabled  => false
    #    })
    #
    # Start the process by requesting a token
    #
    #   @request_token = @consumer.get_request_token
    #   session[:request_token] = @request_token
    #   redirect_to @request_token.authorize_url
    #
    # When user returns create an access_token
    #
    #   @access_token = @request_token.get_access_token
    #   @photos=@access_token.get('/photos.xml')
    #
    def initialize(consumer_key, consumer_secret, options = {})
      @key = consumer_key
      @secret = consumer_secret

      # ensure that keys are symbols
      snaky_options = SnakyHash::SymbolKeyed.new(options)
      @options = @@default_options.merge(snaky_options)
    end

    # The default http method
    def http_method
      @http_method ||= @options[:http_method] || :post
    end

    def debug_output
      @debug_output ||= case @options[:debug_output]
      when nil, false
        nil
      when true
        $stdout
      else
        @options[:debug_output]
      end
    end

    # The HTTP object for the site. The HTTP Object is what you get when you do Net::HTTP.new
    def http
      @http ||= create_http
    end

    # Contains the root URI for this site
    def uri(custom_uri = nil)
      if custom_uri
        @uri = custom_uri
        @http = create_http # yike, oh well. less intrusive this way
      else # if no custom passed, we use existing, which, if unset, is set to site uri
        @uri ||= URI.parse(site)
      end
    end

    # Exchanges a verified Request Token for an Access Token.
    #
    # OAuth 1.0 vs 1.0a:
    # - 1.0a requires including oauth_verifier (as returned by the Provider after
    #   user authorization) when performing this exchange in a 3‑legged flow.
    # - 1.0 flows did not include oauth_verifier.
    #
    # Usage (3‑legged):
    #   access_token = request_token.get_access_token(oauth_verifier: params[:oauth_verifier])
    #
    # @param request_token [OAuth::RequestToken] The authorized request token
    # @param request_options [Hash] OAuth or request options (include :oauth_verifier for 1.0a)
    # @param arguments [Array] Optional POST body and headers
    # @yield [response_body] If a block is given, yields the raw response body.
    # @return [OAuth::AccessToken]
    def get_access_token(request_token, request_options = {}, *arguments, &block)
      response = token_request(
        http_method,
        (access_token_url? ? access_token_url : access_token_path),
        request_token,
        request_options,
        *arguments,
        &block
      )
      OAuth::AccessToken.from_hash(self, response)
    end

    # Makes a request to the service for a new OAuth::RequestToken
    #
    # Example:
    #   @request_token = @consumer.get_request_token
    #
    # To include OAuth parameters:
    #   @request_token = @consumer.get_request_token(
    #     oauth_callback: "http://example.com/cb"
    #   )
    #
    # To include application-specific parameters:
    #   @request_token = @consumer.get_request_token({}, foo: "bar")
    #
    # OAuth 1.0 vs 1.0a:
    # - In 1.0a, the Consumer SHOULD send oauth_callback when obtaining a request token
    #   (or explicitly use OUT_OF_BAND) and the Provider MUST include
    #   oauth_callback_confirmed=true in the response.
    # - This library defaults oauth_callback to OUT_OF_BAND ("oob") when not provided,
    #   which works for both 1.0 and 1.0a, and mirrors common provider behavior.
    # - The oauth_callback_confirmed response is parsed by the token classes; it is not
    #   part of the signature base string and thus is not signed.
    #
    # TODO: In a future major release, oauth_callback may be made mandatory unless
    #       request_options[:exclude_callback] is set, to reflect 1.0a guidance.
    #
    # @param request_options [Hash] OAuth options for the request. Notably
    #   :oauth_callback can be set to a URL, or OAuth::OUT_OF_BAND ("oob").
    # @param arguments [Array] Optional POST body and headers
    # @yield [response_body] If a block is given, yields the raw response body.
    # @return [OAuth::RequestToken]
    def get_request_token(request_options = {}, *arguments, &block)
      # if oauth_callback wasn't provided, it is assumed that oauth_verifiers
      # will be exchanged out of band
      request_options[:oauth_callback] ||= OAuth::OUT_OF_BAND unless request_options[:exclude_callback]

      response = if block
        token_request(
          http_method,
          (request_token_url? ? request_token_url : request_token_path),
          nil,
          request_options,
          *arguments,
          &block
        )
      else
        token_request(
          http_method,
          (request_token_url? ? request_token_url : request_token_path),
          nil,
          request_options,
          *arguments
        )
      end
      OAuth::RequestToken.from_hash(self, response)
    end

    # Creates, signs and performs an http request.
    # It's recommended to use the OAuth::Token classes to set this up correctly.
    # request_options take precedence over consumer-wide options when signing
    #   a request.
    # arguments are POST and PUT bodies (a Hash, string-encoded parameters, or
    #   absent), followed by additional HTTP headers.
    #
    #   @consumer.request(:get,  '/people', @token, { :scheme => :query_string })
    #   @consumer.request(:post, '/people', @token, {}, @person.to_xml, { 'Content-Type' => 'application/xml' })
    #
    def request(http_method, path, token = nil, request_options = {}, *arguments)
      unless %r{^/} =~ path
        @http = create_http(path)
        uri = URI.parse(path)
        path = "#{uri.path}#{"?#{uri.query}" if uri.query}"
      end

      # override the request with your own, this is useful for file uploads which Net::HTTP does not do
      req = create_signed_request(http_method, path, token, request_options, *arguments)
      return if block_given? && (yield(req) == :done)

      rsp = http.request(req)
      # check for an error reported by the Problem Reporting extension
      # (https://wiki.oauth.net/ProblemReporting)
      # note: a 200 may actually be an error; check for an oauth_problem key to be sure
      if !(headers = rsp.to_hash["www-authenticate"]).nil? &&
          (h = headers.grep(/^OAuth /)).any? &&
          h.first.include?("oauth_problem")

        # puts "Header: #{h.first}"

        # TODO: doesn't handle broken responses from api.login.yahoo.com
        # remove debug code when done
        params = OAuth::Helper.parse_header(h.first)

        # puts "Params: #{params.inspect}"
        # puts "Body: #{rsp.body}"

        raise OAuth::Problem.new(params.delete("oauth_problem"), rsp, params)
      end

      rsp
    end

    # Creates and signs an http request.
    # It's recommended to use the Token classes to set this up correctly
    def create_signed_request(http_method, path, token = nil, request_options = {}, *arguments)
      request = create_http_request(http_method, path, *arguments)
      sign!(request, token, request_options)
      request
    end

    # Creates a request and parses the result as url_encoded. This is used internally for the RequestToken and AccessToken requests.
    def token_request(http_method, path, token = nil, request_options = {}, *arguments, &block)
      response = request(http_method, path, token, token_request_options(request_options), *arguments)
      case response.code.to_i

      when (200..299)
        if block
          block.call(response.body)
        else
          # symbolize keys
          # TODO this could be considered unexpected behavior; symbols or not?
          # TODO this also drops subsequent values from multi-valued keys
          OAuth::Helper.parse_query(response.body).each_with_object({}) do |(k, v), h|
            h[k.strip.to_sym] = v.first
            h[k.strip] = v.first
          end
        end
      when (300..399)
        current_uri = token_request_uri(path)
        redirected_uri = token_request_redirect_uri(current_uri, response)
        response.error! unless redirected_uri

        redirect_count = request_options[:token_request_redirect_count].to_i + 1
        response.error! if redirect_count > token_request_max_redirects(request_options)
        response.error! if token_request_cross_origin?(current_uri, redirected_uri) &&
          !token_request_cross_origin_redirects?(request_options)

        redirect_options = request_options.merge(token_request_redirect_count: redirect_count)
        token_request(http_method, token_request_redirect_path(current_uri, redirected_uri), token, redirect_options, *arguments, &block)
      when (400..499)
        raise OAuth::Unauthorized, response
      else
        response.error!
      end
    end

    def token_request_options(request_options)
      request_options.merge(token_request: true).tap do |options|
        options.delete(:token_request_redirect_count)
        options.delete(:token_request_max_redirects)
        options.delete(:token_request_cross_origin_redirects)
      end
    end

    def token_request_uri(path)
      uri = URI.parse(path)
      return uri if uri.absolute?

      URI.parse(site).merge(path)
    end

    def token_request_redirect_uri(current_uri, response)
      location = response["location"]
      return if location.nil? || location.to_s.empty?

      current_uri.merge(location)
    end

    def token_request_redirect_path(current_uri, redirected_uri)
      return redirected_uri.to_s if token_request_cross_origin?(current_uri, redirected_uri)

      redirected_uri.request_uri
    end

    def token_request_max_redirects(request_options)
      request_options[:token_request_max_redirects] || options[:token_request_max_redirects]
    end

    def token_request_cross_origin_redirects?(request_options)
      request_options.fetch(:token_request_cross_origin_redirects, options[:token_request_cross_origin_redirects])
    end

    def token_request_cross_origin?(current_uri, redirected_uri)
      cross_origin?(current_uri, redirected_uri)
    end

    # Whether the consumer permits AccessToken service calls to an absolute URI
    # whose origin differs from the configured site. Off by default.
    def access_token_cross_origin_requests?
      !!options[:access_token_cross_origin_requests]
    end

    # True when the two URIs differ in scheme, host, or effective port. Used
    # both for token-request redirect safety and for AccessToken service-call
    # origin checks.
    def cross_origin?(uri_a, uri_b)
      uri_a.scheme.to_s.downcase != uri_b.scheme.to_s.downcase ||
        uri_a.host.to_s.downcase != uri_b.host.to_s.downcase ||
        effective_port(uri_a) != effective_port(uri_b)
    end

    def effective_port(uri)
      return uri.port if uri.port
      return 443 if uri.scheme == "https"

      80 if uri.scheme == "http"
    end

    # Sign the Request object. Use this if you have an externally generated http request object you want to sign.
    def sign!(request, token = nil, request_options = {})
      request.oauth!(http, self, token, options.merge(request_options))
    end

    # Return the signature_base_string
    def signature_base_string(request, token = nil, request_options = {})
      request.signature_base_string(http, self, token, options.merge(request_options))
    end

    def site
      @options[:site].to_s
    end

    def request_endpoint
      return if @options[:request_endpoint].nil?

      @options[:request_endpoint].to_s
    end

    def scheme
      @options[:scheme]
    end

    def request_token_path
      @options[:request_token_path]
    end

    def authenticate_path
      @options[:authenticate_path]
    end

    def authorize_path
      @options[:authorize_path]
    end

    def access_token_path
      @options[:access_token_path]
    end

    # TODO: this is ugly, rewrite
    def request_token_url
      @options[:request_token_url] || (site + request_token_path)
    end

    def request_token_url?
      @options.key?(:request_token_url)
    end

    def authenticate_url
      @options[:authenticate_url] || (site + authenticate_path)
    end

    def authenticate_url?
      @options.key?(:authenticate_url)
    end

    def authorize_url
      @options[:authorize_url] || (site + authorize_path)
    end

    def authorize_url?
      @options.key?(:authorize_url)
    end

    def access_token_url
      @options[:access_token_url] || (site + access_token_path)
    end

    def access_token_url?
      @options.key?(:access_token_url)
    end

    def proxy
      @options[:proxy]
    end

    protected

    # Instantiates the http object
    def create_http(url = nil)
      url = request_endpoint unless request_endpoint.nil?

      our_uri = if url.nil? || url[0] =~ %r{^/}
        URI.parse(site)
      else
        your_uri = URI.parse(url)
        if your_uri.host.nil?
          # If the _url is a path, missing the leading slash, then it won't have a host,
          # and our_uri *must* have a host, so we parse site instead.
          URI.parse(site)
        else
          your_uri
        end
      end

      if proxy.nil?
        http_object = Net::HTTP.new(our_uri.host, our_uri.port)
      else
        proxy_uri = proxy.is_a?(URI) ? proxy : URI.parse(proxy)
        http_object = Net::HTTP.new(
          our_uri.host,
          our_uri.port,
          proxy_uri.host,
          proxy_uri.port,
          proxy_uri.user,
          proxy_uri.password
        )
      end

      http_object.use_ssl = (our_uri.scheme == "https")

      if @options[:no_verify]
        http_object.verify_mode = OpenSSL::SSL::VERIFY_NONE
      else
        ca_file = @options[:ca_file] || CA_FILE
        http_object.ca_file = ca_file if ca_file
        http_object.verify_mode = OpenSSL::SSL::VERIFY_PEER
        http_object.verify_depth = 5
      end

      http_object.read_timeout = http_object.open_timeout = @options[:timeout] || 60
      http_object.open_timeout = @options[:open_timeout] if @options[:open_timeout]
      http_object.ssl_version = @options[:ssl_version] if @options[:ssl_version]
      http_object.cert = @options[:ssl_client_cert] if @options[:ssl_client_cert]
      http_object.key = @options[:ssl_client_key] if @options[:ssl_client_key]
      http_object.set_debug_output(debug_output) if debug_output

      http_object
    end

    # create the http request object for a given http_method and path
    def create_http_request(http_method, path, *arguments)
      http_method = http_method.to_sym

      data = arguments.shift if %i[post put patch].include?(http_method)

      # if the base site contains a path, add it now
      # only add if the site host matches the current http object's host
      # (in case we've specified a full url for token requests)
      uri = URI.parse(site)
      path = uri.path + path if uri.path && uri.path != "/" && uri.host == http.address

      headers = arguments.first.is_a?(Hash) ? arguments.shift : {}

      case http_method
      when :post
        request = Net::HTTP::Post.new(path, headers)
        request["Content-Length"] = "0" # Default to 0
      when :put
        request = Net::HTTP::Put.new(path, headers)
        request["Content-Length"] = "0" # Default to 0
      when :patch
        request = Net::HTTP::Patch.new(path, headers)
        request["Content-Length"] = "0" # Default to 0
      when :get
        request = Net::HTTP::Get.new(path, headers)
      when :delete
        request = Net::HTTP::Delete.new(path, headers)
      when :head
        request = Net::HTTP::Head.new(path, headers)
      else
        raise ArgumentError, "Don't know how to handle http_method: :#{http_method}"
      end

      if data.is_a?(Hash)
        request.body = OAuth::Helper.normalize(data)
        request.content_type = "application/x-www-form-urlencoded"
      elsif data
        if data.respond_to?(:read)
          request.body_stream = data
          if data.respond_to?(:length)
            request["Content-Length"] = data.length.to_s
          elsif data.respond_to?(:stat) && data.stat.respond_to?(:size)
            request["Content-Length"] = data.stat.size.to_s
          else
            raise ArgumentError, "Don't know how to send a body_stream that doesn't respond to .length or .stat.size"
          end
        else
          request.body = data.to_s
          request["Content-Length"] = request.body.length.to_s
        end
      end

      request
    end

    def marshal_dump(*_args)
      {key: @key, secret: @secret, options: @options}
    end

    def marshal_load(data)
      initialize(data[:key], data[:secret], data[:options])
    end
  end
end
