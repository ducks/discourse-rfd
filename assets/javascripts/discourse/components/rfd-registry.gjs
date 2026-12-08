import Component from "@glimmer/component";
import { tracked } from "@glimmer/tracking";
import { action } from "@ember/object";
import ComboBox from "discourse/select-kit/components/combo-box";
import DPageHeader from "discourse/ui-kit/d-page-header";
import DUserLink from "discourse/ui-kit/d-user-link";
import dAgeWithTooltip from "discourse/ui-kit/helpers/d-age-with-tooltip";
import { i18n } from "discourse-i18n";
import { rfdStateOptions } from "../lib/rfd-states.js";
import RfdStateBadge from "./rfd-state-badge.gjs";

export default class RfdRegistry extends Component {
  @tracked state = null;

  get stateOptions() {
    return rfdStateOptions();
  }

  get rfds() {
    const rfds = this.args.rfds ?? [];
    return this.state ? rfds.filter((rfd) => rfd.state === this.state) : rfds;
  }

  @action
  filterState(state) {
    this.state = state;
  }

  <template>
    <div class="discourse-rfd-registry">
      <DPageHeader
        @descriptionLabel={{i18n "discourse_rfd.registry_description"}}
        @titleLabel={{i18n "discourse_rfd.title"}}
      />

      <ComboBox
        class="discourse-rfd-registry__filter"
        @content={{this.stateOptions}}
        @onChange={{this.filterState}}
        @options={{hash none="discourse_rfd.all_states" clearable=true}}
        @value={{this.state}}
      />

      {{#if this.rfds.length}}
        <table class="d-table discourse-rfd-registry__table">
          <thead class="d-table__header">
            <tr class="d-table__row">
              <th class="d-table__header-cell">{{i18n
                  "discourse_rfd.columns.number"
                }}</th>
              <th class="d-table__header-cell">{{i18n
                  "discourse_rfd.columns.title"
                }}</th>
              <th class="d-table__header-cell">{{i18n
                  "discourse_rfd.columns.author"
                }}</th>
              <th class="d-table__header-cell">{{i18n
                  "discourse_rfd.columns.updated"
                }}</th>
            </tr>
          </thead>
          <tbody class="d-table__body">
            {{#each this.rfds as |rfd|}}
              <tr class="d-table__row discourse-rfd-registry__row">
                <td class="d-table__cell">
                  <RfdStateBadge @label={{rfd.label}} @state={{rfd.state}} />
                </td>
                <td class="d-table__cell --overview">
                  <a href={{rfd.url}}>{{rfd.title}}</a>
                </td>
                <td class="d-table__cell">
                  <DUserLink @user={{rfd.author}}>
                    {{rfd.author.username}}
                  </DUserLink>
                </td>
                <td class="d-table__cell">
                  {{dAgeWithTooltip rfd.state_changed_at}}
                </td>
              </tr>
            {{/each}}
          </tbody>
        </table>
      {{else}}
        <p class="discourse-rfd-registry__empty">{{i18n
            "discourse_rfd.empty"
          }}</p>
      {{/if}}
    </div>
  </template>
}
