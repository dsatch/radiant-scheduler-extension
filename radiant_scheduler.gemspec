require_relative "lib/radiant_scheduler/version"

Gem::Specification.new do |spec|
  spec.name        = "radiant_scheduler"
  spec.version     = RadiantScheduler::VERSION
  spec.authors     = [ "Sean Cribbs", "Dean Satchell" ]
  spec.homepage    = "https://github.com/dsatch/radiant-scheduler-extension"
  spec.summary     = "Dates for Radiant CMS pages to appear and expire."
  spec.description = "Shows a Radiant page on the site from one date until another, on Rails 8."

  spec.required_ruby_version = ">= 3.3"

  spec.metadata["homepage_uri"]    = spec.homepage
  spec.metadata["source_code_uri"] = spec.homepage

  spec.add_dependency "radiant"

  spec.files = Dir.chdir(File.expand_path(__dir__)) do
    Dir["{app,config,db}/**/*", "lib/**/*", "README.md"]
  end
end
