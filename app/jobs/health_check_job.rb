class HealthCheckJob < ApplicationJob

  queue_as :default

  def perform
    Rails.logger.info "[HealthCheckJob] worker OK"
  end

end