# frozen_string_literal: true

module DiscourseRfd
  module TopicExtension
    def self.prepended(base)
      base.has_one :discourse_rfd, class_name: "DiscourseRfd::Rfd", dependent: :destroy
    end
  end
end
