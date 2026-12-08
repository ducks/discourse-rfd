# frozen_string_literal: true

module ::DiscourseRfd
  class RfdsController < ::ApplicationController
    requires_plugin PLUGIN_NAME

    requires_login except: %i[index list]

    # Serves the Ember app on a hard load of /rfd.
    def index
      render "default/empty"
    end

    def list
      render_serialized(visible_rfds, RfdListItemSerializer, root: "rfds")
    end

    def update_state
      ChangeState.call(service_params) do
        on_success { |rfd:| render_rfd(rfd) }
        on_failed_contract { |contract| render_contract_errors(contract) }
        on_model_not_found(:rfd) { raise Discourse::NotFound }
        on_failed_policy(:can_change_state) { raise Discourse::InvalidAccess }
      end
    end

    def add_cosponsor
      AddCosponsor.call(service_params) do
        on_success { |rfd:| render_rfd(rfd) }
        on_failed_contract { |contract| render_contract_errors(contract) }
        on_model_not_found(:rfd) { raise Discourse::NotFound }
        on_failed_policy(:can_cosponsor) { raise Discourse::InvalidAccess }
      end
    end

    def remove_cosponsor
      RemoveCosponsor.call(service_params) do
        on_success { |rfd:| render_rfd(rfd) }
        on_failed_contract { |contract| render_contract_errors(contract) }
        on_model_not_found(:rfd) { raise Discourse::NotFound }
        on_model_not_found(:cosponsor) { raise Discourse::NotFound }
        on_failed_policy(:can_remove) { raise Discourse::InvalidAccess }
      end
    end

    def supersede
      Supersede.call(service_params) do
        on_success { |rfd:| render_rfd(rfd) }
        on_failed_contract { |contract| render_contract_errors(contract) }
        on_model_not_found(:rfd) { raise Discourse::NotFound }
        on_model_not_found(:replacement) do
          render_json_error(I18n.t("discourse_rfd.errors.unknown_rfd"), status: 422)
        end
        on_failed_policy(:can_supersede) { raise Discourse::InvalidAccess }
        on_failed_policy(:can_see_replacement) do
          render_json_error(I18n.t("discourse_rfd.errors.unknown_rfd"), status: 422)
        end
        on_failed_policy(:not_self) do
          render_json_error(I18n.t("discourse_rfd.errors.supersede_self"), status: 422)
        end
      end
    end

    private

    def visible_rfds
      Rfd
        .joins(:topic)
        .merge(Topic.secured(guardian))
        .where(topics: { deleted_at: nil, archetype: Archetype.default })
        .then { |scope| guardian.is_staff? ? scope : scope.where(topics: { visible: true }) }
        .includes(topic: :user)
        .order(number: :desc)
    end

    def render_rfd(rfd)
      rfd =
        Rfd.includes(:topic, :cosponsor_users, superseded_by: :topic, supersedes: :topic).find(
          rfd.id,
        )
      render_serialized(rfd, RfdSerializer, root: "rfd")
    end

    def render_contract_errors(contract)
      render json: failed_json.merge(errors: contract.errors.full_messages), status: :bad_request
    end
  end
end
