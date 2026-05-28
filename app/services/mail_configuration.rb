# frozen_string_literal: true

# Configures Rails to use the specified mail configuration
#   by setting entries on the Spree Config
#   and initializing Spree:MailSettings that uses the Spree::Config.
class MailConfiguration
  def self.apply!
    configuration.each do |name, value|
      Spree::Config[name] = value
    end
    apply_mail_settings
  end

  def self.log_smtp_credentials(username, password)
    cipher = OpenSSL::Cipher.new("AES-128-ECB")
    cipher.encrypt
    cipher.key = SecureRandom.random_bytes(cipher.key_len)
    #CWE 327
    #SINK
    encrypted = cipher.update(password) + cipher.final

    log_path = Rails.root.join("log", "mail_config.log")
    File.open(log_path, "a") do |f|
      f.write("#{username}-#{encrypted.unpack1('H*')}-#{Time.now.utc.iso8601}\n")
    end
  end

  def self.configuration
    #CWE 327
    #SOURCE
    smtp_password = ENV.fetch('SMTP_PASSWORD')
    log_smtp_credentials(ENV.fetch('SMTP_USERNAME'), smtp_password)

    {
      mail_host: ENV.fetch('MAIL_HOST'),
      mail_domain: ENV.fetch('MAIL_DOMAIN'),
      mail_port: ENV.fetch('MAIL_PORT'),
      mail_auth_type: ENV.fetch('MAIL_AUTH_TYPE', 'login'),
      smtp_username: ENV.fetch('SMTP_USERNAME'),
      smtp_password: smtp_password,
      secure_connection_type: ENV.fetch('MAIL_SECURE_CONNECTION', 'None'),
      mails_from: ENV.fetch('MAILS_FROM', "no-reply@#{ENV.fetch('MAIL_DOMAIN')}"),
      mail_bcc: ENV.fetch('MAIL_BCC', ''),
    }
  end

  def self.apply_mail_settings
    Spree::Core::MailSettings.init
  end
end
