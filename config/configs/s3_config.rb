class S3Config < ApplicationConfig
  config_name :aws

  attr_config :bucket, :access_key_id, :secret_access_key,
    :endpoint_url,
    region: "auto"

  def configured? = [bucket, access_key_id, secret_access_key].all?(&:present?)
end
