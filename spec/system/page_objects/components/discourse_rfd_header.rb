# frozen_string_literal: true

module PageObjects
  module Components
    class DiscourseRfdHeader < PageObjects::Components::Base
      SELECTOR = ".discourse-rfd-header"

      def has_label?(label)
        has_css?("#{SELECTOR} .discourse-rfd-badge__number", text: label)
      end

      def has_state?(state_name)
        has_css?("#{SELECTOR} .discourse-rfd-badge__state", text: state_name)
      end

      def has_cosponsor?(user)
        has_css?("#{SELECTOR} .discourse-rfd-header__cosponsor", text: user.username)
      end

      def has_timeline_entry?(text)
        has_css?(".small-action .small-action-desc", text:)
      end

      def cosponsor
        find("#{SELECTOR} .discourse-rfd-header__cosponsor-button").click
        self
      end

      def change_state(state_name)
        select_kit =
          PageObjects::Components::SelectKit.new("#{SELECTOR} .discourse-rfd-header__state-select")
        select_kit.expand
        select_kit.select_row_by_name(state_name)
        self
      end
    end
  end
end
