# frozen_string_literal: true

module ::DiscourseRfd
  class Engine < ::Rails::Engine
    engine_name PLUGIN_NAME
    isolate_namespace DiscourseRfd
    config.autoload_paths << File.join(config.root, "lib")
  end
end
