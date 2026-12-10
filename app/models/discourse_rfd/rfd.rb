# frozen_string_literal: true

module DiscourseRfd
  class Rfd < ActiveRecord::Base
    self.table_name = "discourse_rfd_rfds"

    # Arbitrary advisory lock key ("RFD0" in ASCII). Each site has its own
    # database, so the lock is per site.
    NUMBERING_LOCK_KEY = 0x52464430

    # Prefixed: a bare `committed!` would clash with ActiveRecord's transaction callback.
    enum :state,
         { ideation: 0, discussion: 1, published: 2, committed: 3, abandoned: 4 },
         prefix: true

    belongs_to :topic
    belongs_to :superseded_by, class_name: "DiscourseRfd::Rfd", optional: true
    has_many :supersedes,
             class_name: "DiscourseRfd::Rfd",
             foreign_key: :superseded_by_id,
             inverse_of: :superseded_by
    has_many :cosponsors, class_name: "DiscourseRfd::Cosponsor", dependent: :delete_all
    has_many :cosponsor_users, through: :cosponsors, source: :user

    validates :number, presence: true, uniqueness: true
    validates :topic_id, uniqueness: true

    # Caller must hold a transaction: the lock is released at commit.
    def self.next_number
      DB.exec("SELECT pg_advisory_xact_lock(?)", NUMBERING_LOCK_KEY)
      (maximum(:number) || 0) + 1
    end

    def label
      format("RFD %03d", number)
    end

    def cosponsor?(user)
      return false if !user
      if cosponsors.loaded?
        cosponsors.any? { |c| c.user_id == user.id }
      else
        cosponsors.exists?(user_id: user.id)
      end
    end
  end
end

# == Schema Information
#
# Table name: discourse_rfd_rfds
#
#  id               :bigint           not null, primary key
#  number           :integer          not null
#  state            :integer          default("ideation"), not null
#  state_changed_at :datetime
#  created_at       :datetime         not null
#  updated_at       :datetime         not null
#  superseded_by_id :bigint
#  topic_id         :integer          not null
#
# Indexes
#
#  index_discourse_rfd_rfds_on_number            (number) UNIQUE
#  index_discourse_rfd_rfds_on_superseded_by_id  (superseded_by_id)
#  index_discourse_rfd_rfds_on_topic_id          (topic_id) UNIQUE
#
