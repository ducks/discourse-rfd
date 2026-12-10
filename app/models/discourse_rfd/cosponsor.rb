# frozen_string_literal: true

module DiscourseRfd
  class Cosponsor < ActiveRecord::Base
    self.table_name = "discourse_rfd_cosponsors"

    belongs_to :rfd, class_name: "DiscourseRfd::Rfd"
    belongs_to :user

    validates :user_id, uniqueness: { scope: :rfd_id }
  end
end

# == Schema Information
#
# Table name: discourse_rfd_cosponsors
#
#  id         :bigint           not null, primary key
#  created_at :datetime         not null
#  updated_at :datetime         not null
#  rfd_id     :bigint           not null
#  user_id    :integer          not null
#
# Indexes
#
#  index_discourse_rfd_cosponsors_on_rfd_id_and_user_id  (rfd_id,user_id) UNIQUE
#  index_discourse_rfd_cosponsors_on_user_id             (user_id)
#
