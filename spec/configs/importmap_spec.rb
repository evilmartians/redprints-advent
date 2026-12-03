require "rails_helper"

describe Importmap::Map do
  describe "#preloaded_module_paths" do
    it "does not preload Avo assets on public pages" do
      paths = Rails.application.importmap.preloaded_module_paths(resolver: ApplicationController.helpers)

      expect(paths).not_to include(a_string_matching(%r{avo/application}))
    end
  end
end
