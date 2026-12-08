import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { action } from "@ember/object";
import { service } from "@ember/service";
import { ajax } from "discourse/lib/ajax";
import { popupAjaxError } from "discourse/lib/ajax-error";
import ComboBox from "discourse/select-kit/components/combo-box";
import DButton from "discourse/ui-kit/d-button";
import DUserLink from "discourse/ui-kit/d-user-link";
import dAvatar from "discourse/ui-kit/helpers/d-avatar";
import { i18n } from "discourse-i18n";
import { rfdStateOptions } from "../lib/rfd-states.js";
import RfdSupersedeModal from "./modal/rfd-supersede.gjs";
import RfdStateBadge from "./rfd-state-badge.gjs";

export default class RfdHeader extends Component {
  @service modal;

  @tracked saving = false;

  get topic() {
    return this.args.outletArgs.model;
  }

  get rfd() {
    return this.topic.rfd;
  }

  get stateOptions() {
    return rfdStateOptions();
  }

  get showCosponsorButton() {
    return this.rfd.can_cosponsor && !this.rfd.is_cosponsor;
  }

  @action
  changeState(state) {
    return this.#request("state", "PUT", { state });
  }

  @action
  cosponsor() {
    return this.#request("cosponsor", "POST");
  }

  @action
  withdraw() {
    return this.#request("cosponsor", "DELETE");
  }

  @action
  removeCosponsor(user) {
    return this.#request("cosponsor", "DELETE", { user_id: user.id });
  }

  @action
  supersede() {
    this.modal.show(RfdSupersedeModal, {
      model: { topic: this.topic },
    });
  }

  async #request(path, type, data = {}) {
    this.saving = true;
    try {
      const result = await ajax(`/rfd/${this.topic.id}/${path}.json`, {
        type,
        data,
      });
      this.topic.rfd = result.rfd;
    } catch (e) {
      popupAjaxError(e);
    } finally {
      this.saving = false;
    }
  }

  <template>
    {{#if this.rfd}}
      <section class="discourse-rfd-header">
        <div class="discourse-rfd-header__main">
          <RfdStateBadge @label={{this.rfd.label}} @state={{this.rfd.state}} />

          {{#if this.rfd.can_change_state}}
            <ComboBox
              aria-label={{i18n "discourse_rfd.change_state"}}
              class="discourse-rfd-header__state-select"
              @content={{this.stateOptions}}
              @onChange={{this.changeState}}
              @options={{hash disabled=this.saving}}
              @value={{this.rfd.state}}
            />
          {{/if}}

          {{#if this.rfd.can_manage}}
            <DButton
              class="btn-default btn-small discourse-rfd-header__supersede"
              @action={{this.supersede}}
              @disabled={{this.saving}}
              @icon="right-left"
              @label="discourse_rfd.supersede"
            />
          {{/if}}
        </div>

        {{#if this.rfd.superseded_by}}
          <p
            class="discourse-rfd-header__link discourse-rfd-header__link--superseded"
          >
            {{i18n "discourse_rfd.superseded_by"}}
            <a href={{this.rfd.superseded_by.url}}>
              {{this.rfd.superseded_by.label}}:
              {{this.rfd.superseded_by.title}}
            </a>
          </p>
        {{/if}}

        {{#each this.rfd.supersedes as |older|}}
          <p class="discourse-rfd-header__link">
            {{i18n "discourse_rfd.supersedes"}}
            <a href={{older.url}}>{{older.label}}: {{older.title}}</a>
          </p>
        {{/each}}

        <div class="discourse-rfd-header__cosponsors">
          <span class="discourse-rfd-header__cosponsors-title">
            {{i18n "discourse_rfd.cosponsors"}}
          </span>

          {{#each this.rfd.cosponsors as |user|}}
            <span class="discourse-rfd-header__cosponsor">
              <DUserLink @user={{user}}>
                {{dAvatar user imageSize="tiny"}}
                {{user.username}}
              </DUserLink>
              {{#if this.rfd.can_manage}}
                <DButton
                  class="btn-transparent btn-small discourse-rfd-header__remove-cosponsor"
                  @action={{fn this.removeCosponsor user}}
                  @disabled={{this.saving}}
                  @icon="xmark"
                  @translatedTitle={{i18n
                    "discourse_rfd.remove_cosponsor"
                    username=user.username
                  }}
                />
              {{/if}}
            </span>
          {{else}}
            <span class="discourse-rfd-header__no-cosponsors">
              {{i18n "discourse_rfd.no_cosponsors"}}
            </span>
          {{/each}}

          {{#if this.showCosponsorButton}}
            <DButton
              class="btn-default btn-small discourse-rfd-header__cosponsor-button"
              @action={{this.cosponsor}}
              @disabled={{this.saving}}
              @icon="user-plus"
              @label="discourse_rfd.cosponsor"
            />
          {{else if this.rfd.is_cosponsor}}
            <DButton
              class="btn-default btn-small discourse-rfd-header__withdraw-button"
              @action={{this.withdraw}}
              @disabled={{this.saving}}
              @icon="user-minus"
              @label="discourse_rfd.withdraw"
            />
          {{/if}}
        </div>
      </section>
    {{/if}}
  </template>
}
