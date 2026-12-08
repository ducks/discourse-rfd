# frozen_string_literal: true

module DiscourseRfd
  class RfdListItemSerializer < ApplicationSerializer
    attributes :number, :label, :state, :state_changed_at, :topic_id, :title, :url

    has_one :author, serializer: BasicUserSerializer, embed: :objects

    def title
      object.topic.title
    end

    def url
      object.topic.relative_url
    end

    def author
      object.topic.user
    end
  end
end
