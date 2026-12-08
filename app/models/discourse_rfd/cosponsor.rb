# frozen_string_literal: true

module DiscourseRfd
  class Cosponsor < ActiveRecord::Base
    self.table_name = "discourse_rfd_cosponsors"

    belongs_to :rfd, class_name: "DiscourseRfd::Rfd"
    belongs_to :user

    validates :user_id, uniqueness: { scope: :rfd_id }
  end
end
