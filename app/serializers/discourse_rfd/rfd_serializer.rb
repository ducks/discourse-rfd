# frozen_string_literal: true

module DiscourseRfd
  class RfdSerializer < ApplicationSerializer
    attributes :number,
               :label,
               :state,
               :state_changed_at,
               :superseded_by,
               :supersedes,
               :is_cosponsor,
               :can_change_state,
               :can_cosponsor,
               :can_manage

    has_many :cosponsor_users, serializer: BasicUserSerializer, embed: :objects, key: :cosponsors

    def superseded_by
      link(object.superseded_by) if object.superseded_by
    end

    def supersedes
      object.supersedes.filter_map { |rfd| link(rfd) }
    end

    def is_cosponsor
      object.cosponsor_users.any? { |u| u.id == scope.user&.id }
    end

    def can_change_state
      scope.can_change_rfd_state?(object)
    end

    def can_cosponsor
      scope.can_cosponsor_rfd?(object)
    end

    def can_manage
      scope.can_manage_rfd?(object)
    end

    private

    def link(rfd)
      return if !scope.can_see_topic?(rfd.topic)
      { number: rfd.number, label: rfd.label, title: rfd.topic.title, url: rfd.topic.relative_url }
    end
  end
end
