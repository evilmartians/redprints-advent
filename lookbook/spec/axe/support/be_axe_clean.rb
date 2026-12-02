AXE_PATH = Rails.root.join("node_modules/axe-core/axe.min.js")
AXE_APCA_PATH = Pathname.new(__dir__).join("axe_apca.js")
AXE_TAGS = %w[wcag2a wcag2aa wcag21a wcag21aa best-practice apca]

RSpec::Matchers.define :be_axe_clean do
  chain(:within) { |selector| @within = selector }
  chain(:excluding) { |*selectors| @excluding = selectors }

  match do |page|
    unless page.evaluate_script("typeof window.axe === 'object'")
      page.execute_script(AXE_PATH.read)
      page.execute_script(AXE_APCA_PATH.read)
    end

    context = {include: [[@within || "html"]], exclude: (@excluding || []).zip}
    options = {runOnly: {type: "tag", values: AXE_TAGS}, rules: {"color-contrast" => {enabled: ENV["AXE_WCAG"].present?}}}
    violations = page.evaluate_async_script(<<~JS, context, options)
      const [context, options, done] = arguments
      axe.run(context, options)
        .then((result) => done(result.violations.map((v) => ({
          id: v.id, impact: v.impact, help: v.help,
          nodes: v.nodes.map((n) => ({target: n.target.join(" "), summary: n.failureSummary}))
        }))))
        .catch((error) => done([{id: "axe-error", impact: "critical", help: String(error), nodes: []}]))
    JS

    wcag, @violations = violations.partition { it["id"] == "color-contrast" }
    RSpec.configuration.reporter.message("WCAG 2 contrast (a report, not a failure) on #{page.current_path}:\n#{AxeReport.format(wcag)}") if wcag.any?
    @violations.empty?
  end

  failure_message do
    "expected no axe violations, got #{@violations.size}:\n#{AxeReport.format(@violations)}"
  end
end

module AxeReport
  def self.format(violations)
    violations.flat_map do |violation|
      ["#{violation["id"]} (#{violation["impact"]}): #{violation["help"]}"] +
        violation["nodes"].group_by { it["summary"] }.flat_map do |summary, nodes|
          ["  #{summary.to_s.lines.map(&:strip).reject(&:empty?).join("\n  ")}"] +
            nodes.first(3).map { "    #{it["target"]}" } +
            ((nodes.size > 3) ? ["    (#{nodes.size - 3} more)"] : [])
        end
    end.join("\n")
  end
end
