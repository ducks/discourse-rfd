# frozen_string_literal: true

class DiscourseRfd::AddCosponsor
  include Service::Base

  params do
    attribute :topic_id, :integer

    validates :topic_id, presence: true
  end

  model :rfd
  policy :can_cosponsor
  transaction { model :cosponsor, :create_cosponsor }

  private

  def fetch_rfd(params:)
    DiscourseRfd::Rfd.includes(:topic).find_by(topic_id: params.topic_id)
  end

  def can_cosponsor(guardian:, rfd:)
    guardian.can_cosponsor_rfd?(rfd)
  end

  def create_cosponsor(rfd:, guardian:)
    DiscourseRfd::Cosponsor.find_or_create_by!(rfd:, user: guardian.user)
  end
end
