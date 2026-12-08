# frozen_string_literal: true

class DiscourseRfd::RemoveCosponsor
  include Service::Base

  # Without user_id the acting user withdraws themselves.

  params do
    attribute :topic_id, :integer
    attribute :user_id, :integer

    validates :topic_id, presence: true
  end

  model :rfd
  model :cosponsor
  policy :can_remove
  transaction { step :destroy_cosponsor }

  private

  def fetch_rfd(params:)
    DiscourseRfd::Rfd.includes(:topic).find_by(topic_id: params.topic_id)
  end

  def fetch_cosponsor(rfd:, params:, guardian:)
    rfd.cosponsors.includes(:user).find_by(user_id: params.user_id || guardian.user&.id)
  end

  def can_remove(guardian:, rfd:, cosponsor:)
    guardian.can_remove_rfd_cosponsor?(rfd, cosponsor.user)
  end

  def destroy_cosponsor(cosponsor:)
    cosponsor.destroy!
  end
end
