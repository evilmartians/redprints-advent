require "rails_helper"

describe AppConfig do
  describe "#advent_year" do
    around { |ex| AppConfig.with(time_zone: "UTC", &ex) }

    it "follows the app time zone, not the zone of the request" do
      travel_to Time.utc(2026, 12, 31, 20) do
        Time.use_zone("Asia/Tokyo") do
          expect(Time.zone.today.year).to eq(2027)
          expect(AppConfig.advent_year).to eq(2026)
        end
      end
    end
  end
end
