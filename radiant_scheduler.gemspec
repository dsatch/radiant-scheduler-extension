require_relative "lib/radiant_scheduler/version"

Gem::Specification.new do |spec|
  spec.name        = "radiant_scheduler"
  spec.version     = RadiantScheduler::VERSION
  spec.authors     = [ "Sean Cribbs", "Dean Satchell" ]
  spec.homepage    = "https://github.com/dsatch/radiant-scheduler-extension"
  spec.summary     = "Publish and expiry dates for Rails models."
  spec.description = "A Rails engine, descended from the Radiant CMS Scheduler extension, " \
                     "that lets content editors set appearance and expiration dates on pages " \
                     "(or any model) so they only show on the live site inside that window."

  spec.required_ruby_version = ">= 3.3"

  spec.metadata["homepage_uri"]    = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage
  spec.metadata["changelog_uri"]   = "#{spec.homepage}/blob/master/CHANGELOG.md"

  spec.files = Dir.chdir(File.expand_path(__dir__)) do
    Dir["{app,lib}/**/*", "CHANGELOG.md", "README.md"]
  end

  spec.add_dependency "rails", ">= 8.0", "< 9"
end
