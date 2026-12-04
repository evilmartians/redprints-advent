# Based on:
# https://github.com/basecamp/lexxy/blob/main/.claude/skills/bugs-reproducer/SKILL.md
module EditorHelpers
  class EditorHandler
    attr_reader :page

    def initialize(page)
      @page = page
    end

    def content_element = page.find(".lexxy-editor__content")

    def send_keys(*keys)
      content_element.click
      content_element.send_keys(*keys)
    end

    def append(text)
      content_element.click
      page.execute_script("const selection = getSelection(); selection.selectAllChildren(arguments[0]); selection.collapseToEnd()", content_element)
      content_element.send_keys(text)
    end

    def toggle_command(command)
      page.find("lexxy-toolbar [data-command=\"#{command}\"]").click
    end

    def attach_image(path)
      page.attach_file(path) { toggle_command("uploadImage") }
      page.find("figure.attachment img[src^='http']")
    end
  end

  def wait_for_editor(selector = "lexxy-editor")
    selector = "#{selector} lexxy-editor" unless selector.match?(/\blexxy-editor\b/)
    expect(page).to have_css("#{selector}[connected]")
  end

  def have_editor = have_css("lexxy-editor")

  def have_no_editor = have_no_css("lexxy-editor")

  def with_editor(selector = "lexxy-editor")
    selector = "#{selector} lexxy-editor" unless selector.match?(/\blexxy-editor\b/)
    wait_for_editor(selector)
    within selector do
      yield EditorHandler.new(page)
    end
  end
end

RSpec.configure do |config|
  config.include EditorHelpers, type: :system
end
