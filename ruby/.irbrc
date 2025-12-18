# IRB/Rails console configuration for containers

# Enable autocomplete
require 'irb/completion'

# History
require 'irb/ext/save-history'
IRB.conf[:SAVE_HISTORY] = 10000
IRB.conf[:HISTORY_FILE] = "#{Dir.home}/.irb_history"

# Enable colorization if available
begin
  require 'awesome_print'
  AwesomePrint.irb!
rescue LoadError
  # awesome_print not available, use default
end

# Prompt configuration
IRB.conf[:PROMPT_MODE] = :SIMPLE
IRB.conf[:AUTO_INDENT] = true

# Rails-specific configuration
if defined?(Rails)
  # Show SQL queries in console
  if Rails.logger
    Rails.logger = Logger.new(STDOUT)
    ActiveRecord::Base.logger = Rails.logger
  end

  # Reload! shortcut that's more aggressive
  def rr
    reload!
    "Reloaded!"
  end

  # Helper to clear console
  def clear
    system('clear')
  end

  # Show all routes
  def routes
    Rails.application.routes.routes.map do |route|
      {
        verb: route.verb,
        path: route.path.spec.to_s,
        controller_action: "#{route.defaults[:controller]}##{route.defaults[:action]}"
      }
    end
  end

  # Quick model info
  def model_info(model)
    {
      table: model.table_name,
      columns: model.column_names,
      associations: model.reflect_on_all_associations.map(&:name),
      validations: model.validators.map(&:class)
    }
  end
end

# Pry integration (if available)
begin
  require 'pry'
  Pry.start
  exit
rescue LoadError
  # Pry not available, continue with IRB
end
