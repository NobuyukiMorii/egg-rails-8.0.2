class FlexMailer < ApplicationMailer

  def index(to:, subject:, body:, **options)
    @body = body
    mail(
      to: to,
      subject: subject,
      template_path: options.dig(:template_path) || "mailers/flex_mailer",
      **options
    )
  end

end