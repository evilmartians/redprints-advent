begin
  require "rspec/core/rake_task"

  namespace :lookbook do
    desc "Run the Lookbook specs (lookbook/spec), without the axe checks"
    RSpec::Core::RakeTask.new(:spec) do |t|
      t.pattern = "lookbook/spec/**/*_spec.rb"
      t.exclude_pattern = "lookbook/spec/axe/**/*_spec.rb"
    end

    namespace :spec do
      desc "Check the accessibility of the Lookbook previews with axe (APCA contrast; AXE_WCAG=1 adds a WCAG 2 contrast report)"
      RSpec::Core::RakeTask.new(:axe) do |t|
        t.pattern = "lookbook/spec/axe/**/*_spec.rb"
        t.rspec_opts = "--tag type:system"
      end
    end
  end
rescue LoadError
end
