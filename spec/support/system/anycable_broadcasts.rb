module AnyCableBroadcasts
  def broadcast(channel, payload, **)
    super
    options = (AnyCable::Rails.current_broadcast_options || {}).dup
    to_others = options.delete(:to_others)
    options[:exclude_socket] ||= AnyCable::Rails.current_socket_id if to_others
    AnyCable.broadcast(channel, payload, **options.compact)
  end
end
