Module.new do
  extend Rake::DSL
  extend self

  @l = Logger.new(STDOUT)

  namespace :flex_mail do

    # Run the task without arguments to use default values:
    #   rake "flex_mail:index"
    #
    # Run the task with custom arguments:
    #   rake "flex_mail:index[test@example.com,New Subject,This is a new body.]"
    #
    # Run the task with custom arguments and delay_flg option:
    #   rake "flex_mail:index[test@example.com,New Subject,This is a new body.,true]"
    #   rake "flex_mail:index[test@example.com,New Subject,This is a new body.,false]"
    #
    task :index, [:to, :subject, :body, :delay_flg] => :environment do |t, args|
      delivery_method = args[:delay_flg] == 'true' ? :deliver_later : :deliver_now
      FlexMailer.index(
        to:  args[:to] || 'recipient@example.com', 
        subject: args[:subject] || 'Test Email', 
        body: args[:body] || "This is a test email sent from Rails.\n\nHere is the second line of the email."
      ).send(delivery_method)
      @l.info 'Test email sent successfully.'
    end

  end
end