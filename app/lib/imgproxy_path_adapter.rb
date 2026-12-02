class ImgproxyPathAdapter < Imgproxy::UrlAdapters::ActiveStorage
  def url(image)
    return s3_url(image) if use_s3_url(image)
    return gcs_url(image) if use_gcs_url(image)

    blob = image.try(:blob) || image

    Rails.application.routes.url_helpers.rails_service_blob_proxy_path(blob.signed_id, blob.filename).delete_prefix("/")
  end
end
