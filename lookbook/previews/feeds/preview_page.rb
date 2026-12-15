module Feeds
  PreviewPage = Data.define(:records, :remaining) do
    def next_param = "preview"
    def recordset = self
    def page(_cursor) = self.class.new(remaining, [])
  end
end
