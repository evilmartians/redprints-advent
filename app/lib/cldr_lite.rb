# A tiny subset of Unicode CLDR (Common Locale Data Repository, https://cldr.unicode.org):
# regional data such as the first day of the week. The data is in config/cldr.yml.
module CLDRLite
  class << self
    def week_start_for(tag)
      language, region = parse(tag)

      day = (region && week_start_by_region[region]) ||
        (!region && language && week_start_by_language[language]) ||
        data.dig("week_start", "default")

      Date::DAYNAMES.index(day.capitalize)
    end

    def language_name(code) = data.dig("language_names", code.to_s) || code.to_s

    private

    def parse(tag)
      parts = tag.to_s.split(/[-_]/)
      language = parts.shift&.downcase.presence
      region = parts.find { it.match?(/\A([a-z]{2}|\d{3})\z/i) }&.upcase

      [language, region]
    end

    def week_start_by_region = @week_start_by_region ||= index(data.dig("week_start", "regions"))

    def week_start_by_language = @week_start_by_language ||= index(data.dig("week_start", "languages"))

    def index(days) = days.flat_map { |day, codes| codes.map { [it, day] } }.to_h.freeze

    def data = @data ||= YAML.load_file(Rails.root.join("config/cldr.yml")).freeze
  end
end
