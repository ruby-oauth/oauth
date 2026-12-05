# frozen_string_literal: true

# kettle-jem:freeze
# To retain chunks of comments & code during kettle-jem templating:
# Wrap custom sections with freeze markers (e.g., as above and below this comment chunk).
# kettle-jem will then preserve content between those markers across template runs.
# kettle-jem:unfreeze

gem_version =
  if Gem.ruby_version >= Gem::Version.new("3.1")
    # Loading Version into an anonymous module allows version.rb to get code coverage from SimpleCov!
    # See: https://github.com/simplecov-ruby/simplecov/issues/557#issuecomment-2630782358
    # See: https://github.com/panorama-ed/memo_wise/pull/397
    Module.new.tap { |mod| Kernel.load("#{__dir__}/lib/oauth/version.rb", mod) }::OAuth::Version::VERSION
  else
    # Ruby < 3.1: Kernel.load(path, module) is unavailable, but Module#module_eval with file
    # metadata works on Ruby 2.2+. Anonymous loading matters beyond coverage: evaluating this
    # gemspec (e.g. by bundler/setup in a subprocess) must not define top-level constants,
    # which isolated-loading specs assert on.
    version_path = "#{__dir__}/lib/oauth/version.rb"
    Module.new.tap { |mod| mod.module_eval(File.read(version_path), version_path, 1) }::OAuth::Version::VERSION
  end

Gem::Specification.new do |spec|
  spec.name = "oauth"
  spec.version = gem_version
  spec.authors = ["Pelle Braendgaard", "Chris Mear", "Jon Crosby", "Seth Fitzsimmons", "Tilmann Singer", "Tom Insam", "tsailipu", "Aaron Quint", "Anders Conbere", "Bill Kocik", "Darcy Laycock", "Eric Hartmann", "Greg Weber", "Laszlo Bacsi", "Marshall Huss", "Matt Sanford", "Neill Pearman", "Seth Cousins", "Yoan Blanc", "andrehjr", "Brian Finney", "ecavazos", "Joshua Hull", "Marsh Gardiner", "Michael Reinsch", "Sean Cribbs", "Steven Parkes", "成田 一生", "Shaliko Usubov", "Ernie Miller", "Jonathon M. Abbott", "Richard Huang", "rick", "Steven Hammond", "Craig Walker", "Khem Veasna", "Brian John", "Michal Papis", "raeno", "jremmen", "Kevin Hughes", "Eric True", "James Pinto", "jianben", "Nik Wakelin", "Ondrej Prazak", "Nicholas Souphandavong", "Yvonne", "Agora@Ubuntu-dev", "Shohei Maeda", "Khem", "Chuck Remes", "iamibi", "Jeremy Sioui", "Nick Morgan", "Peter H. Boling", "Richard Vowles", "Shalvah", "Annibelle Boling", "David Varga", "Mubelotix", "Richard Desmarais", "Tonguechaude", "choonkeat", "Rob Ares", "Scott Hill", "Thiago Arrais", "Brett Gibson", "chadisfaction", "Hannes Tydén", "Jeff Siegel", "Jimmy Zimmerman", "kellan@pobox.com", "Marcos Wright Kuhns", "Matt Wood", "Philip (flip) Kromer", "Tristan Groléat", "Winston Tsang", "Xavier Shay", "Yu-Shan Fung", "Hans de Graaff", "Howard Yeh", "ichverstehe", "Jakub Suder", "Juris Galang", "will bailey", "Aidan Feldman", "Anton Panasenko", "Ian Taylor", "Jakub Kuźma", "Kim Ahlström", "Mattias Petter Johansson", "niedhui", "Roger Smith", "Ankur Sethi", "Chad Feller", "Evan Arnold", "Josh J.", "Khaja Minhajuddin", "r-stu31", "Clif Reeder", "Jonathan Camenisch", "Danil Vlasov", "Felix Bünemann", "Akira Matsuda", "Arthur Nogueira Neves", "Confiks", "Harald Sitter", "midchildan", "Robert Reiz", "Sergio Gil", "Charlie Somerville", "Sam Jewell", "goutham", "Justin Workman", "Pavel Lobashov", "shalvah", "Michael Scrivo", "Lars Kanis"]
  spec.email = ["floss@galtzo.com"]

  spec.summary = "🔑 OAuth 1.0 / 1.0a Core Ruby implementation"
  spec.description = "🔑 A Ruby wrapper for the original OAuth 1.0 / 1.0a spec."
  spec.homepage = "https://github.com/ruby-oauth/oauth"
  spec.licenses = ["MIT"]
  spec.required_ruby_version = ">= 2.3"

  # Linux distros often package gems and securely certify them independent
  #   of the official RubyGem certification process. Allowed via ENV["SKIP_GEM_SIGNING"]
  # Ref: https://gitlab.com/ruby-oauth/version_gem/-/issues/3
  # Hence, only enable signing if `SKIP_GEM_SIGNING` is not set in ENV.
  # See CONTRIBUTING.md
  unless ENV.include?("SKIP_GEM_SIGNING")
    user_cert = "certs/#{ENV.fetch("GEM_CERT_USER", ENV["USER"])}.pem"
    cert_file_path = File.join(__dir__, user_cert)
    cert_chain = cert_file_path.split(",")
    cert_chain.select! { |fp| File.exist?(fp) }
    if cert_file_path && cert_chain.any?
      spec.cert_chain = cert_chain
      if $PROGRAM_NAME.end_with?("gem") && ARGV[0] == "build"
        spec.signing_key = File.join(Gem.user_home, ".ssh", "gem-private_key.pem")
      end
    end
  end

  spec.metadata["homepage_uri"] = "https://oauth.galtzo.com"
  spec.metadata["source_code_uri"] = "#{spec.homepage}/tree/v#{spec.version}"
  spec.metadata["changelog_uri"] = "#{spec.homepage}/blob/v#{spec.version}/CHANGELOG.md"
  spec.metadata["bug_tracker_uri"] = "#{spec.homepage}/issues"
  spec.metadata["documentation_uri"] = "https://www.rubydoc.info/gems/#{spec.name}/#{spec.version}"
  spec.metadata["funding_uri"] = "https://github.com/sponsors/pboling"
  spec.metadata["wiki_uri"] = "#{spec.homepage}/wiki"
  spec.metadata["news_uri"] = "https://www.railsbling.com/tags/#{spec.name}"
  spec.metadata["discord_uri"] = "https://discord.gg/3qme4XHNKN"
  spec.metadata["mailing_list_uri"] = "https://www.rubyforum.org/tag/oauth"
  spec.metadata["rubygems_mfa_required"] = "true"

  gemspec_root = __dir__
  relative_package_path = lambda do |path|
    prefix = "#{gemspec_root}/"
    (path[0, prefix.length] == prefix) ? path[prefix.length..-1] : path
  end
  enumerate_package_glob = lambda do |glob|
    files = []
    Dir.glob(glob, File::FNM_DOTMATCH).each do |path|
      next unless File.file?(path) && ![".", ".."].include?(File.basename(path))

      files << relative_package_path.call(path)
    end
    files
  end
  enumerate_package_files = lambda do |root|
    enumerate_package_glob.call(File.join(gemspec_root, root, "**", "*"))
  end
  package_metadata_files = %w[
    CHANGELOG.md
    LICENSE.md
    README.md
    sig/oauth.rbs
  ].select { |path| File.exist?(File.join(gemspec_root, path)) }

  # Specify which files are part of the released package.
  spec.files = [
    # Root package metadata
    *package_metadata_files,
    # Code / tasks / data (NOTE: exe/ is specified via spec.bindir and spec.executables below)
    *enumerate_package_files.call("lib"),
    # Executables and executable support scripts
    *enumerate_package_files.call("exe")
  ]
  # kettle-jem:freeze
  # Keep locally built native binaries out of release packages.
  spec.files.reject! { |path| path.end_with?(".bundle", ".so", ".dylib", ".dll", ".o", ".a") }
  # kettle-jem:unfreeze
  spec.rdoc_options += [
    "--title",
    "#{spec.name} - #{spec.summary}",
    "--main",
    "README.md",
    "--exclude",
    "^sig/",
    "--line-numbers",
    "--inline-source",
    "--quiet"
  ]
  spec.bindir = "exe"
  # Listed files are the relative paths from bindir above.
  spec.executables = []
  spec.require_paths = ["lib"]

  # Utilities
  spec.add_dependency("anonymous_loader", "~> 0.1", ">= 0.1.5")          # ruby >= 2.2.0
  spec.add_dependency("auth-sanitizer", "~> 0.2", ">= 0.2.5")           # ruby >= 2.2.0
  spec.add_dependency("base64", "~> 0.1") # became a bundled gem in ruby 3.4 (was default from 3.0 to 3.3)
  spec.add_dependency("oauth-tty", "~> 1.0", ">= 1.0.13")               # ruby >= 2.3.0
  spec.add_dependency("snaky_hash", "~> 2.0", ">= 2.0.9")               # ruby >= 2.2.0
  spec.add_dependency("version_gem", "~> 1.1", ">= 1.1.17")              # ruby >= 2.2.0

  # NOTE: It is preferable to list development dependencies in the gemspec due to increased
  #       visibility and discoverability.
  #       However, development dependencies in gemspec will install on
  #       all versions of Ruby that will run in CI.
  #       This gem, and its gemspec runtime dependencies, will install on Ruby down to 2.3.
  #       This gem, and its gemspec development dependencies, will install on Ruby down to 2.4.
  #       Thus, dev dependencies in gemspec must have
  #
  #       required_ruby_version ">= 2.4" (or lower)
  #
  #       Development dependencies that require strictly newer Ruby versions should be in a "gemfile",
  #       and preferably a modular one (see gemfiles/modular/*.gemfile).

  # Dev, Test, & Release Tasks
  spec.add_development_dependency("kettle-dev", "~> 3.1", ">= 3.1.43")             # ruby >= 2.4

  # Security
  spec.add_development_dependency("bundler-audit", "~> 0.9.3")                      # ruby >= 2.0.0

  # Tasks
  spec.add_development_dependency("rake", "~> 13.0")                                # ruby >= 2.2.0

  # Debugging
  spec.add_development_dependency("require_bench", "~> 1.0", ">= 1.0.5")            # ruby >= 2.2.0

  # Testing
  # Loads version files in anonymous namespaces for coverage without constant redefinition warnings.
  spec.add_development_dependency("appraisal2", "~> 3.2", ">= 3.2.8")               # ruby >= 1.8.7, for testing against multiple versions of dependencies
  spec.add_development_dependency("kettle-test", "~> 2.0", ">= 2.0.33")            # ruby >= 2.4
  spec.add_development_dependency("turbo_tests2", "~> 4.0", ">= 4.0.3")           # ruby >= 2.4.0, default kettle-test runner

  # Releasing
  spec.add_development_dependency("ruby-progressbar", "~> 1.13")                    # ruby >= 0
  spec.add_development_dependency("stone_checksums", "~> 1.0", ">= 1.0.11")          # ruby >= 2.2.0

  # Development tasks
  # The cake is a lie. erb v2.2, the oldest release, was never compatible with Ruby 2.3.
  # This means we have no choice but to use the erb that shipped with Ruby 2.3
  # /opt/hostedtoolcache/Ruby/2.3.8/x64/lib/ruby/gems/2.3.0/gems/erb-2.2.2/lib/erb.rb:670:in `prepare_trim_mode': undefined method `match?' for "-":String (NoMethodError)
  # spec.add_development_dependency("erb", ">= 2.2")                                  # ruby >= 2.3.0, not SemVer, old rubies get dropped in a patch.
  spec.add_development_dependency("gitmoji-regex", "~> 2.0", ">= 2.0.17")            # ruby >= 2.4

  # HTTP recording for deterministic specs
  # In Ruby 3.5 (HEAD) the CGI library has been pared down, so we also need to depend on gem "cgi" for ruby@head
  # This is done in the "head" appraisal.
  # See: https://github.com/vcr/vcr/issues/1057
  # spec.add_development_dependency("vcr", ">= 4")                        # 6.0 claims to support ruby >= 2.3, but fails on ruby 2.4
  # spec.add_development_dependency("webmock", ">= 3")                    # Last version to support ruby >= 2.3
  spec.add_development_dependency("backports", "~> 3.25", ">= 3.25.1")  # ruby >= 0
  spec.add_development_dependency("mocha", ">= 0")
  spec.add_development_dependency("rack", ">= 2.0.0")
  spec.add_development_dependency("rack-test", ">= 0")
  spec.add_development_dependency("rest-client", ">= 0")
  spec.add_development_dependency("typhoeus", ">= 0.1.13")
  spec.add_development_dependency("vcr", ">= 4")                        # 6.0 claims to support ruby >= 2.3, but fails on ruby 2.4
  spec.add_development_dependency("webmock", ">= 3")                    # Last version to support ruby >= 2.3
end
