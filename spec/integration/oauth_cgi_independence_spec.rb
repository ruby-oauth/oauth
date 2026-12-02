# frozen_string_literal: true

# The dev bundle includes the cgi gem, which hides CGI.parse being gone in Ruby 4.0.
RSpec.describe OAuth, "without the cgi library" do
  it "does not use CGI.parse in lib/" do
    files = Dir[File.expand_path("../../lib/**/*.rb", __dir__)]
    expect(files.select { |file| File.read(file).match?(/^[^#]*\bCGI\.parse\b/) }).to be_empty
  end
end
