# Use this file to easily define all of your cron jobs.
#
# It's helpful, but not entirely necessary to understand cron before proceeding.
# http://en.wikipedia.org/wiki/Cron

# Example:
#
# set :output, "/path/to/my/cron_log.log"
#
# every 2.hours do
#   command "/usr/bin/some_great_command"
#   runner "MyModel.some_method"
#   rake "some:great:rake:task"
# end
#
# every 4.days do
#   runner "AnotherModel.prune_old_records"
# end

# Learn more: http://github.com/javan/whenever

require File.expand_path(File.dirname(__FILE__) + "/environment") # Socket.gethostnameを有効化

rails_env = ENV['RAILS_ENV']&.to_sym || :development

set :environment, rails_env
set :output, "#{Rails.root}/log/cron_whenever.log"

if ![:development].include?(rails_env)

  LOG_EXPIRATION_DAYS = 10
  every 1.day, at: '3:00 am' do
    command "test -d #{Rails.root}/log && find #{Rails.root}/log -name 'product.log.*' -type f -mtime +#{LOG_EXPIRATION_DAYS} -exec rm {} +"
    command "test -d /var/log/nginx && find /var/log/nginx -name '*.log-*' -type f -mtime +#{LOG_EXPIRATION_DAYS} -exec rm {} +"
  end

  every :month, at: '0:00 am' do
    command "test -d /home/#{ENV['LINUX_USER']}/.pm2/logs && find /home/#{ENV['LINUX_USER']}/.pm2/logs -type f -name 'app-*.log' -exec rm {} +"
    command "test -f #{Rails.root}/log/cron_whnever.log && rm #{Rails.root}/log/cron_whnever.log"
  end

end